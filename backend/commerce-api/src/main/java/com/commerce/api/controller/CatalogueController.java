package com.commerce.api.controller;

import com.commerce.api.model.Categorie;
import com.commerce.api.model.Produit;
import com.commerce.api.model.Stock;
import com.commerce.api.repository.CategorieRepository;
import com.commerce.api.repository.ProduitRepository;
import com.commerce.api.repository.StockRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.dao.DataIntegrityViolationException;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/catalogue")
@CrossOrigin(origins = "*")
public class CatalogueController {

    @Autowired private ProduitRepository produitRepository;
    @Autowired private StockRepository stockRepository;
    @Autowired private CategorieRepository categorieRepository;

    public record ProduitForm(String nom, String categorieNom, Integer quantite, Integer seuilAlerte) {}

    @GetMapping("/categories")
    public List<Categorie> categories() {
        return categorieRepository.findAll();
    }

    @PostMapping
    @Transactional
    public Map<String, Object> create(@RequestBody ProduitForm f) {
        check(f);
        String nom = f.nom().trim();

        boolean exists = produitRepository.findAll().stream()
                .anyMatch(x -> x.getNom().equalsIgnoreCase(nom));
        if (exists) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ce produit existe deja.");
        }

        Produit p = new Produit();
        p.setNom(nom);
        p.setCategorie(findOrCreateCategorie(f.categorieNom()));
        p.setPrix(BigDecimal.ONE);   // placeholder: prix is @Positive, not displayed in the app
        p.setUnite("piece");
        p.setPerissable(true);
        p = produitRepository.save(p);

        Stock s = new Stock();
        s.setProduit(p);
        s.setQuantite(f.quantite());
        s.setSeuilAlerte(f.seuilAlerte());
        s.setDateMaj(LocalDate.now());
        stockRepository.save(s);

        return Map.of("id", p.getId());
    }

    @PostMapping("/{id}/delete")
    @Transactional
    public Map<String, Object> delete(@PathVariable Long id) {
        Produit p = produitRepository.findById(id).orElseThrow(
                () -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Produit introuvable."));
        try {
            stockRepository.findAll().stream()
                    .filter(x -> x.getProduit() != null && x.getProduit().getId().equals(id))
                    .forEach(stockRepository::delete);
            produitRepository.delete(p);
            produitRepository.flush();
        } catch (DataIntegrityViolationException e) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Ce produit est utilise dans des commandes ou des ventes.");
        }
        return Map.of("deleted", id);
    }

    public record StockForm(Integer quantite) {}

    @PostMapping("/{id}/stock")
    @Transactional
    public Map<String, Object> ajusterStock(@PathVariable Long id, @RequestBody StockForm f) {
        if (f == null || f.quantite() == null || f.quantite() < 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Quantite invalide.");
        }
        Produit p = produitRepository.findById(id).orElseThrow(
                () -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Produit introuvable."));

        Stock s = stockRepository.findAll().stream()
                .filter(x -> x.getProduit() != null && x.getProduit().getId().equals(id))
                .findFirst()
                .orElseGet(() -> {
                    Stock n = new Stock();
                    n.setProduit(p);
                    n.setSeuilAlerte(10);
                    return n;
                });
        s.setQuantite(f.quantite());
        s.setDateMaj(LocalDate.now());
        stockRepository.save(s);

        return Map.of("quantite", s.getQuantite(), "seuilAlerte", s.getSeuilAlerte());
    }

    @PostMapping("/{id}")
    @Transactional
    public Map<String, Object> update(@PathVariable Long id, @RequestBody ProduitForm f) {
        check(f);
        String nom = f.nom().trim();

        Produit p = produitRepository.findById(id).orElseThrow(
                () -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Produit introuvable."));

        boolean taken = produitRepository.findAll().stream()
                .anyMatch(x -> !x.getId().equals(id) && x.getNom().equalsIgnoreCase(nom));
        if (taken) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ce produit existe deja.");
        }

        p.setNom(nom);
        p.setCategorie(findOrCreateCategorie(f.categorieNom()));
        produitRepository.save(p);

        // Reuse the stock row if it exists, otherwise create it (repairs products without stock).
        Stock s = stockRepository.findAll().stream()
                .filter(x -> x.getProduit() != null && x.getProduit().getId().equals(id))
                .findFirst()
                .orElseGet(() -> {
                    Stock n = new Stock();
                    n.setProduit(p);
                    return n;
                });
        s.setQuantite(f.quantite());
        s.setSeuilAlerte(f.seuilAlerte());
        s.setDateMaj(LocalDate.now());
        stockRepository.save(s);

        return Map.of("id", id);
    }

    private Categorie findOrCreateCategorie(String nom) {
        String clean = nom.trim();
        return categorieRepository.findAll().stream()
                .filter(c -> c.getNom().equalsIgnoreCase(clean))
                .findFirst()
                .orElseGet(() -> {
                    Categorie c = new Categorie();
                    c.setNom(clean);
                    return categorieRepository.save(c);
                });
    }

    private void check(ProduitForm f) {
        if (f == null || f.nom() == null || f.nom().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Le nom est obligatoire.");
        }
        if (f.categorieNom() == null || f.categorieNom().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La categorie est obligatoire.");
        }
        if (f.quantite() == null || f.quantite() < 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Quantite invalide.");
        }
        if (f.seuilAlerte() == null || f.seuilAlerte() < 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Seuil invalide.");
        }
    }
}