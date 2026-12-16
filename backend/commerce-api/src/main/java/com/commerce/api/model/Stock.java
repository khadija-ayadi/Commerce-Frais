package com.commerce.api.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.Getter;
import lombok.Setter;
import java.time.LocalDate;

@Entity
@Table(name = "stock")
@Getter
@Setter
public class Stock {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne
    @JoinColumn(name = "produit_id")
    @NotNull(message = "Le produit est obligatoire")
    private Produit produit;

    @Min(value = 0, message = "La quantité ne peut pas être négative")
    private int quantite;

    @Min(value = 0, message = "Le seuil d'alerte ne peut pas être négatif")
    private int seuilAlerte;

    private LocalDate dateMaj;
}