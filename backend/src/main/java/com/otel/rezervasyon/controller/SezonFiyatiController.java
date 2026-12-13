package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.SezonFiyati;
import com.otel.rezervasyon.service.SezonFiyatiService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/sezon-fiyatlari")
public class SezonFiyatiController {

    private final SezonFiyatiService service;

    public SezonFiyatiController(SezonFiyatiService service) {
        this.service = service;
    }

    @GetMapping
    public List<SezonFiyati> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public SezonFiyati getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public SezonFiyati ekle(
            @RequestBody SezonFiyati sezonFiyati) {

        return service.ekle(sezonFiyati);
    }

    @PutMapping("/{id}")
    public SezonFiyati guncelle(
            @PathVariable Integer id,
            @RequestBody SezonFiyati sezonFiyati) {

        return service.guncelle(id, sezonFiyati);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void sil(@PathVariable Integer id) {
        service.sil(id);
    }
}
