package com.commerce.api.controller;

import com.commerce.api.model.Stock;
import com.commerce.api.repository.StockRepository;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/stocks")
@CrossOrigin(origins = "*")
public class StockController {

    @Autowired
    private StockRepository stockRepository;

    @GetMapping
    public List<Stock> getAll() {
        return stockRepository.findAll();
    }

    @PutMapping("/{id}")
    public Stock updateQuantite(@PathVariable Long id, @RequestBody Stock stockDetails) {
        Stock stock = stockRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Stock non trouvé avec id : " + id));

        stock.setQuantite(stockDetails.getQuantite());
        stock.setSeuilAlerte(stockDetails.getSeuilAlerte());
        stock.setDateMaj(LocalDate.now());

        return stockRepository.save(stock);
    }
    @PostMapping
    public Stock create(@Valid @RequestBody Stock stock) {
        return stockRepository.save(stock);
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        stockRepository.deleteById(id);
    }
}