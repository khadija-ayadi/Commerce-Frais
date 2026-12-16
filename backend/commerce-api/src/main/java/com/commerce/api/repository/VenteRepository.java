package com.commerce.api.repository;

import com.commerce.api.model.Vente;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface VenteRepository extends JpaRepository<Vente, Long> {
    List<Vente> findByProduitId(Long produitId);
}