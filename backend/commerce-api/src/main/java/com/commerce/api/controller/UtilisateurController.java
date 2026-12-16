package com.commerce.api.controller;



import com.commerce.api.model.Utilisateur;
import com.commerce.api.repository.UtilisateurRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/utilisateurs")
@CrossOrigin(origins = "*")
public class UtilisateurController {

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @GetMapping
    public List<Utilisateur> getAll() {
        return utilisateurRepository.findAll();
    }

    public record SyncRequest(String email, String nom) {}

    @PostMapping
    public Utilisateur create(@RequestBody Utilisateur utilisateur) {
        // Note : le mot de passe doit être hashé avant sauvegarde (à faire en phase sécurité)
        return utilisateurRepository.save(utilisateur);
    }

    @PostMapping("/sync")
    public Utilisateur sync(@RequestBody SyncRequest req) {
        if (req.email() == null || req.email().isBlank()) {
            throw new IllegalArgumentException("L'email est obligatoire.");
        }
        String email = req.email().trim().toLowerCase();
        Utilisateur u = utilisateurRepository.findByEmail(email).orElse(null);
        if (u == null) {
            u = new Utilisateur();
            u.setEmail(email);
            u.setNom(req.nom() == null || req.nom().isBlank() ? email : req.nom());
            u.setMotDePasse("firebase-" + UUID.randomUUID());
            u.setRole(Utilisateur.EMPLOYEE);   // always employee, never from the request
            return utilisateurRepository.save(u);
        }
        if (req.nom() != null && !req.nom().isBlank() && !req.nom().equals(u.getNom())) {
            u.setNom(req.nom());
            u = utilisateurRepository.save(u);
        }
        return u;
    }
}