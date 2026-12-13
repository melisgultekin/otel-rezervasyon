package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.Rezervasyon;
import com.otel.rezervasyon.service.RezervasyonService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/rezervasyonlar")
public class RezervasyonController {

    private final RezervasyonService service;

    public RezervasyonController(RezervasyonService service) {
        this.service = service;
    }

    @GetMapping
    public List<Rezervasyon> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public Rezervasyon getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @GetMapping("/misafir/{misafirId}")
    public List<Rezervasyon> misafireGoreListele(
            @PathVariable Integer misafirId) {

        return service.misafireGoreListele(misafirId);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Rezervasyon ekle(
            @RequestBody Rezervasyon rezervasyon) {

        return service.ekle(rezervasyon);
    }

    @PutMapping("/{id}")
    public Rezervasyon guncelle(
            @PathVariable Integer id,
            @RequestBody Rezervasyon rezervasyon) {

        return service.guncelle(id, rezervasyon);
    }

    @PutMapping("/{id}/onayla")
    public Rezervasyon onayla(@PathVariable Integer id) {
        return service.onayla(id);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void sil(@PathVariable Integer id) {
        service.sil(id);
    }
}
