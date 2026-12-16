package com.commerce.api.controller;

import com.commerce.api.model.Vente;
import com.commerce.api.repository.VenteRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/ventes")
@CrossOrigin(origins = "*")
public class VenteController {

    @Autowired
    private VenteRepository venteRepository;

    @GetMapping
    public List<Vente> getAll() {
        return venteRepository.findAll();
    }

    @GetMapping("/produit/{produitId}")
    public List<Vente> getByProduit(@PathVariable Long produitId) {
        return venteRepository.findByProduitId(produitId);
    }

    @PostMapping
    public Vente create(@RequestBody Vente vente) {
        return venteRepository.save(vente);
    }
}