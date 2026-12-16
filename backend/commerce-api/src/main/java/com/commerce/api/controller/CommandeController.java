package com.commerce.api.controller;

import com.commerce.api.exception.ResourceNotFoundException;
import com.commerce.api.model.Commande;
import com.commerce.api.model.LigneCommande;
import com.commerce.api.model.Stock;
import com.commerce.api.model.Vente;
import com.commerce.api.repository.CommandeRepository;
import com.commerce.api.repository.StockRepository;
import com.commerce.api.repository.VenteRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/commandes")
@CrossOrigin(origins = "*")
public class CommandeController {

    @Autowired
    private CommandeRepository commandeRepository;

    @Autowired
    private StockRepository stockRepository;

    @Autowired
    private VenteRepository venteRepository;

    @GetMapping
    public List<Commande> getAll() {
        return commandeRepository.findAll();
    }

    @GetMapping("/{id}")
    public Commande getById(@PathVariable Long id) {
        return commandeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Commande non trouvée avec id : " + id));
    }

    @PostMapping
    @Transactional
    public Commande create(@RequestBody Commande commande) {
        if (commande.getLignes() == null || commande.getLignes().isEmpty()) {
            throw new IllegalArgumentException("La commande doit contenir au moins un article.");
        }

        for (LigneCommande ligne : commande.getLignes()) {
            ligne.setCommande(commande);

            Long produitId = ligne.getProduit().getId();
            Stock stock = stockRepository.findByProduitId(produitId)
                    .orElseThrow(() -> new ResourceNotFoundException(
                            "Aucun stock enregistré pour le produit " + produitId));

            if (stock.getQuantite() < ligne.getQuantite()) {
                throw new IllegalStateException(
                        "Stock insuffisant (disponible : " + stock.getQuantite() + ")");
            }

            stock.setQuantite(stock.getQuantite() - ligne.getQuantite());
            stock.setDateMaj(LocalDate.now());
            stockRepository.save(stock);

            Vente vente = new Vente();
            vente.setProduit(ligne.getProduit());
            vente.setDate(LocalDate.now());
            vente.setQuantiteVendue(ligne.getQuantite());
            venteRepository.save(vente);
        }

        return commandeRepository.save(commande);
    }

    @PutMapping("/{id}/statut")
    public Commande updateStatut(@PathVariable Long id, @RequestBody String statut) {
        Commande commande = commandeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Commande non trouvée avec id : " + id));
        commande.setStatut(statut);
        return commandeRepository.save(commande);
    }

    @GetMapping("/utilisateur/{utilisateurId}")
    public List<Commande> getByUtilisateur(@PathVariable Long utilisateurId) {
        return commandeRepository.findByUtilisateurIdOrderByIdDesc(utilisateurId);
    }
}