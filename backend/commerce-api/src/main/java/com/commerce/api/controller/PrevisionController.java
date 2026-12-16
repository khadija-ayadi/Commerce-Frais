package com.commerce.api.controller;

import com.commerce.api.service.PrevisionService;
import com.commerce.api.service.PrevisionService.ProduitPrevision;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/previsions")
@CrossOrigin(origins = "*")
public class PrevisionController {

    private final PrevisionService service;

    public PrevisionController(PrevisionService service) {
        this.service = service;
    }

    @GetMapping
    public List<ProduitPrevision> toutes(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date,
            @RequestParam(defaultValue = "false") boolean refresh) {
        return service.previsions(date, refresh);
    }

    @GetMapping("/{produitId}")
    public ProduitPrevision une(
            @PathVariable long produitId,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        return service.previsions(date, false).stream()
                .filter(p -> p.produitId() == produitId)
                .findFirst()
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Produit introuvable."));
    }

    @PostMapping("/historique")
    public Map<String, Object> historique() {
        return service.genererHistorique();
    }
}