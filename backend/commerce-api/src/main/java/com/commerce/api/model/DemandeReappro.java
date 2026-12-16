package com.commerce.api.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import java.time.LocalDate;

@Entity
@Table(name = "demande_reappro")
@Getter
@Setter
public class DemandeReappro {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "produit_id")
    private Produit produit;

    @ManyToOne
    @JoinColumn(name = "utilisateur_id")
    private Utilisateur utilisateur;

    private int quantite;

    // demandee, validee, recue, rejetee
    private String statut;

    private LocalDate dateDemande;

    // carte or cash, null until the admin pays
    private String modePaiement;

    private String fournisseurNom;
    private String fournisseurTel;
}