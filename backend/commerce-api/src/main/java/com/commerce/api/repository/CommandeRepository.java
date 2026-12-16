package com.commerce.api.repository;

import com.commerce.api.model.Commande;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;


public interface CommandeRepository extends JpaRepository<Commande, Long> {
    List<Commande> findByUtilisateurIdOrderByIdDesc(Long utilisateurId);
}