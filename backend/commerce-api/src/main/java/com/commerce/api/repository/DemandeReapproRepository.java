package com.commerce.api.repository;

import com.commerce.api.model.DemandeReappro;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DemandeReapproRepository extends JpaRepository<DemandeReappro, Long> {
    List<DemandeReappro> findByUtilisateurIdOrderByIdDesc(Long utilisateurId);
    List<DemandeReappro> findByProduitId(Long produitId);
    List<DemandeReappro> findAllByOrderByIdDesc();
}