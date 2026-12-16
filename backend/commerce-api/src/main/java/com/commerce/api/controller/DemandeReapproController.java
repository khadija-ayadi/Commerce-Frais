package com.commerce.api.controller;

import com.commerce.api.model.DemandeReappro;
import com.commerce.api.model.Produit;
import com.commerce.api.model.Stock;
import com.commerce.api.model.Utilisateur;
import com.commerce.api.repository.DemandeReapproRepository;
import com.commerce.api.repository.ProduitRepository;
import com.commerce.api.repository.StockRepository;
import com.commerce.api.repository.UtilisateurRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/demandes")
@CrossOrigin(origins = "*")
public class DemandeReapproController {

    @Autowired private DemandeReapproRepository demandeRepository;
    @Autowired private ProduitRepository produitRepository;
    @Autowired private UtilisateurRepository utilisateurRepository;
    @Autowired private StockRepository stockRepository;

    public record DemandeForm(Long utilisateurId, Long produitId, Integer quantite) {}
    public record PaiementForm(String mode, String fournisseurNom, String fournisseurTel) {}

    @PostMapping
    public DemandeReappro create(@RequestBody DemandeForm f) {
        if (f == null || f.utilisateurId() == null || f.produitId() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Utilisateur et produit obligatoires.");
        }
        if (f.quantite() == null || f.quantite() <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Quantite invalide.");
        }
        Utilisateur u = utilisateurRepository.findById(f.utilisateurId()).orElseThrow(
                () -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Utilisateur introuvable."));
        Produit p = produitRepository.findById(f.produitId()).orElseThrow(
                () -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Produit introuvable."));

        DemandeReappro d = new DemandeReappro();
        d.setUtilisateur(u);
        d.setProduit(p);
        d.setQuantite(f.quantite());
        d.setStatut("demandee");
        d.setDateDemande(LocalDate.now());
        return demandeRepository.save(d);
    }

    @GetMapping("/utilisateur/{id}")
    public List<DemandeReappro> mine(@PathVariable Long id) {
        return demandeRepository.findByUtilisateurIdOrderByIdDesc(id);
    }

    // Admin: every request
    @GetMapping
    public List<DemandeReappro> all() {
        return demandeRepository.findAllByOrderByIdDesc();
    }

    @PostMapping("/produit/{produitId}/valider")
    @Transactional
    public Map<String, Object> valider(@PathVariable Long produitId) {
        return changer(produitId, "demandee", "validee");
    }

    @PostMapping("/produit/{produitId}/rejeter")
    @Transactional
    public Map<String, Object> rejeter(@PathVariable Long produitId) {
        return changer(produitId, "demandee", "rejetee");
    }

    @PostMapping("/produit/{produitId}/payer")
    @Transactional
    public Map<String, Object> payer(@PathVariable Long produitId, @RequestBody PaiementForm f) {
        if (f == null || f.mode() == null || !(f.mode().equals("carte") || f.mode().equals("cash"))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Mode de paiement invalide.");
        }
        if (f.fournisseurNom() == null || f.fournisseurNom().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Nom du fournisseur obligatoire.");
        }
        if (f.fournisseurTel() == null || f.fournisseurTel().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Telephone du fournisseur obligatoire.");
        }
        List<DemandeReappro> list = demandeRepository.findByProduitId(produitId).stream()
                .filter(d -> "validee".equals(d.getStatut()) && d.getModePaiement() == null)
                .toList();
        if (list.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Aucune demande validee a payer.");
        }
        list.forEach(d -> {
            d.setModePaiement(f.mode());
            d.setFournisseurNom(f.fournisseurNom().trim());
            d.setFournisseurTel(f.fournisseurTel().trim());
        });
        demandeRepository.saveAll(list);
        return Map.of("payees", list.size());
    }

    @PostMapping("/produit/{produitId}/recevoir")
    @Transactional
    public Map<String, Object> recevoir(@PathVariable Long produitId) {
        List<DemandeReappro> list = demandeRepository.findByProduitId(produitId).stream()
                .filter(d -> "validee".equals(d.getStatut()))
                .toList();
        if (list.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Aucune demande validee.");
        }
        if (list.stream().anyMatch(d -> d.getModePaiement() == null)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Paiement requis avant la reception.");
        }

        int total = list.stream().mapToInt(DemandeReappro::getQuantite).sum();

        Stock s = stockRepository.findAll().stream()
                .filter(x -> x.getProduit() != null && x.getProduit().getId().equals(produitId))
                .findFirst()
                .orElseGet(() -> {
                    Produit p = produitRepository.findById(produitId).orElseThrow(
                            () -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Produit introuvable."));
                    Stock n = new Stock();
                    n.setProduit(p);
                    n.setSeuilAlerte(10);
                    return n;
                });
        s.setQuantite(s.getQuantite() + total);
        s.setDateMaj(LocalDate.now());
        stockRepository.save(s);

        list.forEach(d -> d.setStatut("recue"));
        demandeRepository.saveAll(list);
        return Map.of("stockAjoute", total);
    }

    private Map<String, Object> changer(Long produitId, String de, String vers) {
        List<DemandeReappro> list = demandeRepository.findByProduitId(produitId).stream()
                .filter(d -> de.equals(d.getStatut()))
                .toList();
        if (list.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Aucune demande a modifier.");
        }
        list.forEach(d -> d.setStatut(vers));
        demandeRepository.saveAll(list);
        return Map.of("modifiees", list.size());
    }
}