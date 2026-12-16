package com.commerce.api.service;

import com.commerce.api.service.EvenementCalendrier.Evenement;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Date;
import java.text.Normalizer;
import java.time.Duration;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Random;
import java.util.concurrent.ConcurrentHashMap;

import static com.commerce.api.service.EvenementCalendrier.*;

@Service
public class PrevisionService {

    private static final Logger log = LoggerFactory.getLogger(PrevisionService.class);
    private static final int HORIZON = 14;   // days forecast
    private static final int FENETRE = 730;  // days of history sent to the model
    private static final int NB_EVT = 4;     // ramadan, pre-ramadan, eid al-fitr, eid al-adha

    public record ProduitPrevision(
            long produitId, String nom, int stockActuel, int seuilAlerte,
            double demandeHabituelle, double demandePrevue, String tendance,
            boolean risque, int quantiteSuggeree,
            String evenement, Integer joursAvantEvenement,
            String source, double demandeLocale, double demandeNaive, Integer ventesReelles) {}

    private record Article(long id, String nom, int stock, int seuil) {}
    private record ApiCache(Map<Long, double[]> mean, long at, boolean ok) {}

    private final JdbcTemplate jdbc;
    private final ObjectMapper mapper;
    private final String apiKey;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();
    private final Map<LocalDate, ApiCache> cacheApi = new ConcurrentHashMap<>();

    public PrevisionService(JdbcTemplate jdbc, ObjectMapper mapper,
                            @Value("${nixtla.api-key:}") String apiKey) {
        this.jdbc = jdbc;
        this.mapper = mapper;
        this.apiKey = apiKey;
    }

    // ------------------------------------------------------------------ forecast

    /** date = the day we pretend to be today (past dates only, for demos and evaluation). */
    public synchronized List<ProduitPrevision> previsions(LocalDate date, boolean refresh) {
        LocalDate today = LocalDate.now();
        LocalDate asOf = (date == null || date.isAfter(today)) ? today : date;
        LocalDate debut = asOf.minusDays(FENETRE);

        List<Article> articles = articles();
        if (articles.isEmpty()) return List.of();

        Map<Long, Map<LocalDate, Integer>> ventes = new HashMap<>();
        jdbc.query(
                "SELECT produit_id, \"date\" AS jour, SUM(quantite_vendue) AS q FROM vente "
                        + "WHERE \"date\" >= ? AND \"date\" < ? GROUP BY produit_id, \"date\"",
                (RowCallbackHandler) rs -> ventes
                        .computeIfAbsent(rs.getLong("produit_id"), k -> new HashMap<>())
                        .put(rs.getDate("jour").toLocalDate(), rs.getInt("q")),
                Date.valueOf(debut), Date.valueOf(asOf));

        int n = articles.size();
        int[][] y = new int[n][FENETRE];
        for (int p = 0; p < n; p++) {
            Map<LocalDate, Integer> m = ventes.getOrDefault(articles.get(p).id(), Map.of());
            for (int i = 0; i < FENETRE; i++) y[p][i] = m.getOrDefault(debut.plusDays(i), 0);
        }
        int[][] fh = new int[FENETRE][];
        for (int i = 0; i < FENETRE; i++) fh[i] = flags(debut.plusDays(i));
        int[][] ff = new int[HORIZON][];
        for (int h = 0; h < HORIZON; h++) ff[h] = flags(asOf.plusDays(h));

        Map<Long, double[]> api = obtenirApi(asOf, articles, y, fh, ff, refresh);
        Map<Long, Integer> reelles = ventesReelles(asOf, today);
        Evenement evt = prochain(asOf, 90).orElse(null);

        List<ProduitPrevision> out = new ArrayList<>();
        for (int p = 0; p < n; p++) {
            Article a = articles.get(p);
            double[] local = modeleLocal(y[p], fh, ff);
            double[] apiP = api == null ? null : api.get(a.id());
            double[] retenu = apiP != null ? apiP : local;

            double prevue = somme(retenu);
            double habituelle = Arrays.stream(y[p]).average().orElse(0) * HORIZON;
            double naive = Arrays.stream(y[p], FENETRE - 28, FENETRE).average().orElse(0) * HORIZON;

            String tendance = "stable";
            if (habituelle > 0) {
                double ratio = prevue / habituelle;
                if (ratio > 1.25) tendance = "hausse";
                else if (ratio < 0.8) tendance = "baisse";
            }
            boolean risque = prevue > a.stock();
            int suggere = Math.max(0, (int) Math.ceil(prevue * 1.1 - a.stock()));

            out.add(new ProduitPrevision(
                    a.id(), a.nom(), a.stock(), a.seuil(),
                    r1(habituelle), r1(prevue), tendance, risque, suggere,
                    evt == null ? null : evt.nom(), evt == null ? null : evt.jours(),
                    apiP != null ? "timegpt" : "local",
                    r1(somme(local)), r1(naive), reelles.get(a.id())));
        }
        return out;
    }

    // ------------------------------------------------------------------ TimeGPT

    private Map<Long, double[]> obtenirApi(LocalDate asOf, List<Article> articles,
                                           int[][] y, int[][] fh, int[][] ff, boolean refresh) {
        if (apiKey == null || apiKey.isBlank()) return null;
        boolean aDesVentes = Arrays.stream(y).anyMatch(r -> Arrays.stream(r).sum() > 0);
        if (!aDesVentes) return null;

        long now = System.currentTimeMillis();
        ApiCache c = cacheApi.get(asOf);
        if (!refresh && c != null) {
            long ttl = c.ok() ? 12L * 3_600_000 : 10L * 60_000;
            if (now - c.at() < ttl) return c.ok() ? c.mean() : null;
        }
        try {
            double[][] res = appelerTimeGpt(y, fh, ff);
            Map<Long, double[]> m = new HashMap<>();
            for (int p = 0; p < articles.size(); p++) m.put(articles.get(p).id(), res[p]);
            cacheApi.put(asOf, new ApiCache(m, now, true));
            return m;
        } catch (Exception e) {
            log.warn("TimeGPT indisponible, modele local utilise : {}", e.getMessage());
            cacheApi.put(asOf, new ApiCache(Map.of(), now, false));
            return null;
        }
    }

    private double[][] appelerTimeGpt(int[][] y, int[][] fh, int[][] ff) throws Exception {
        int n = y.length;
        ObjectNode body = mapper.createObjectNode();
        body.put("freq", "D");
        body.put("h", HORIZON);
        body.put("model", "timegpt-1");

        ObjectNode series = body.putObject("series");
        ArrayNode yA = series.putArray("y");
        ArrayNode sizes = series.putArray("sizes");
        for (int[] row : y) {
            for (int v : row) yA.add(v);
            sizes.add(row.length);
        }
        ArrayNode x = series.putArray("X");
        for (int f = 0; f < NB_FLAGS; f++) {
            ArrayNode col = x.addArray();
            for (int p = 0; p < n; p++) for (int[] day : fh) col.add(day[f]);
        }
        ArrayNode xf = series.putArray("X_future");
        for (int f = 0; f < NB_FLAGS; f++) {
            ArrayNode col = xf.addArray();
            for (int p = 0; p < n; p++) for (int[] day : ff) col.add(day[f]);
        }

        HttpRequest req = HttpRequest.newBuilder(URI.create("https://api.nixtla.io/v2/forecast"))
                .timeout(Duration.ofSeconds(60))
                .header("Authorization", "Bearer " + apiKey)
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(mapper.writeValueAsString(body)))
                .build();
        HttpResponse<String> res = http.send(req, HttpResponse.BodyHandlers.ofString());
        if (res.statusCode() != 200) {
            String b = res.body() == null ? "" : res.body();
            throw new IllegalStateException("HTTP " + res.statusCode() + " " + b.substring(0, Math.min(300, b.length())));
        }
        JsonNode mean = mapper.readTree(res.body()).get("mean");
        if (mean == null || mean.size() != n * HORIZON) {
            throw new IllegalStateException("reponse inattendue de l'API");
        }
        double[][] out = new double[n][HORIZON];
        for (int p = 0; p < n; p++) {
            for (int h = 0; h < HORIZON; h++) {
                out[p][h] = Math.max(0, mean.get(p * HORIZON + h).asDouble());
            }
        }
        return out;
    }

    // ------------------------------------------------------------------ local model

    /** Learns a base level, a weekend factor and one multiplier per event from the history itself. */
    private double[] modeleLocal(int[] y, int[][] fh, int[][] ff) {
        double sumB = 0, nB = 0, sumW = 0, nW = 0, total = 0;
        for (int i = 0; i < y.length; i++) {
            total += y[i];
            if (!evenement(fh[i])) {
                if (fh[i][WEEKEND] == 1) { sumW += y[i]; nW++; } else { sumB += y[i]; nB++; }
            }
        }
        double base = nB > 0 ? sumB / nB : total / Math.max(1, y.length);
        double wf = (nW > 0 && base > 0) ? (sumW / nW) / base : 1.0;

        double[] mult = new double[NB_EVT];
        Arrays.fill(mult, 1.0);
        for (int f = 0; f < NB_EVT; f++) {
            double s = 0, c = 0;
            for (int i = 0; i < y.length; i++) {
                if (seul(fh[i], f)) {
                    s += y[i] / (fh[i][WEEKEND] == 1 ? wf : 1.0);
                    c++;
                }
            }
            if (c >= 3 && base > 0) mult[f] = Math.max(0.3, (s / c) / base);
        }

        double[] out = new double[ff.length];
        for (int i = 0; i < ff.length; i++) {
            double m = 1.0;
            boolean any = false;
            for (int f = 0; f < NB_EVT; f++) {
                if (ff[i][f] == 1) { m = any ? Math.max(m, mult[f]) : mult[f]; any = true; }
            }
            out[i] = base * m * (ff[i][WEEKEND] == 1 ? wf : 1.0);
        }
        return out;
    }

    private static boolean evenement(int[] f) {
        return f[RAMADAN] == 1 || f[PRE_RAMADAN] == 1 || f[EID_FITR] == 1 || f[EID_ADHA] == 1;
    }

    private static boolean seul(int[] f, int k) {
        for (int i = 0; i < NB_EVT; i++) if (i != k && f[i] == 1) return false;
        return f[k] == 1;
    }

    // ------------------------------------------------------------------ data access

    private List<Article> articles() {
        return jdbc.query(
                "SELECT p.id, p.nom, COALESCE(s.quantite, 0) AS stock, COALESCE(s.seuil_alerte, 10) AS seuil "
                        + "FROM produit p LEFT JOIN stock s ON s.produit_id = p.id ORDER BY p.id",
                (rs, i) -> new Article(rs.getLong("id"), rs.getString("nom"), rs.getInt("stock"), rs.getInt("seuil")));
    }

    private Map<Long, Integer> ventesReelles(LocalDate asOf, LocalDate today) {
        LocalDate fin = asOf.plusDays(HORIZON);
        Map<Long, Integer> m = new HashMap<>();
        if (fin.isAfter(today)) return m;
        jdbc.query(
                "SELECT produit_id, SUM(quantite_vendue) AS q FROM vente "
                        + "WHERE \"date\" >= ? AND \"date\" < ? GROUP BY produit_id",
                (RowCallbackHandler) rs -> m.put(rs.getLong("produit_id"), rs.getInt("q")),
                Date.valueOf(asOf), Date.valueOf(fin));
        return m;
    }

    // ------------------------------------------------------------------ synthetic history

    /** Replaces the content of "vente" with 3 years of simulated daily sales. */
    @Transactional
    public Map<String, Object> genererHistorique() {
        List<Article> articles = articles();
        LocalDate fin = LocalDate.now();
        int jours = 1095;
        LocalDate debut = fin.minusDays(jours);

        int[][] fl = new int[jours][];
        for (int i = 0; i < jours; i++) fl[i] = flags(debut.plusDays(i));

        jdbc.update("DELETE FROM vente");
        List<Object[]> rows = new ArrayList<>();
        for (Article a : articles) {
            Random rnd = new Random(1000 + a.id());
            for (int i = 0; i < jours; i++) {
                LocalDate d = debut.plusDays(i);
                rows.add(new Object[]{Date.valueOf(d), a.id(), ventesSimulees(a, d, fl[i], rnd)});
            }
        }
        jdbc.batchUpdate("INSERT INTO vente (\"date\", produit_id, quantite_vendue) VALUES (?, ?, ?)", rows);
        cacheApi.clear();
        return Map.of("produits", articles.size(), "jours", jours, "lignes", rows.size());
    }

    private int ventesSimulees(Article a, LocalDate d, int[] f, Random rnd) {
        String n = normaliser(a.nom());
        double[] prof = profil(n); // ramadan, pre-ramadan, eid al-fitr, eid al-adha, winter, summer
        double base = 8 + Math.floorMod(n.hashCode(), 13);

        double m = 1.0;
        if (f[RAMADAN] == 1) m = Math.max(m, prof[0]);
        if (f[PRE_RAMADAN] == 1) m = Math.max(m, prof[1]);
        if (f[EID_FITR] == 1) m = Math.max(m, prof[2]);
        if (f[EID_ADHA] == 1) m = Math.max(m, prof[3]);

        int mois = d.getMonthValue();
        if (mois == 11 || mois == 12 || mois == 1 || mois == 2) m *= prof[4];
        else if (mois >= 6 && mois <= 8) m *= prof[5];
        if (f[WEEKEND] == 1) m *= 1.2;

        double v = base * m * (1 + 0.18 * rnd.nextGaussian());
        return (int) Math.max(0, Math.round(v));
    }

    private static double[] profil(String n) {
        if (n.contains("datte")) return new double[]{4.0, 2.0, 1.8, 1.1, 1.0, 0.8};
        if (n.contains("lait") || n.contains("yaourt") || n.contains("fromage"))
            return new double[]{2.0, 1.4, 2.2, 1.3, 1.0, 1.0};
        if (n.contains("orange") || n.contains("mandarine") || n.contains("citron"))
            return new double[]{1.4, 1.2, 1.0, 1.0, 1.6, 0.7};
        if (n.contains("banane")) return new double[]{2.5, 1.6, 1.3, 1.0, 1.0, 1.15};
        if (n.contains("tomate") || n.contains("legume") || n.contains("oignon") || n.contains("pomme de terre"))
            return new double[]{1.8, 1.3, 1.3, 1.5, 1.0, 1.2};
        if (n.contains("pomme")) return new double[]{1.6, 1.3, 1.2, 1.0, 1.2, 0.9};
        return new double[]{1.5, 1.2, 1.3, 1.2, 1.0, 1.0};
    }

    private static String normaliser(String s) {
        return Normalizer.normalize(s == null ? "" : s, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "").toLowerCase();
    }

    // ------------------------------------------------------------------ helpers

    private static double somme(double[] a) {
        double s = 0;
        for (double v : a) s += v;
        return s;
    }

    private static double r1(double v) {
        return Math.round(v * 10.0) / 10.0;
    }
}