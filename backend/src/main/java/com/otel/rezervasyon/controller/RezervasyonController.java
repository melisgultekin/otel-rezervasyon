package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.Rezervasyon;
import com.otel.rezervasyon.service.RezervasyonService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;
import java.security.Principal;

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

    // Misafirin kendi rezervasyonlarini listelemesi
    @GetMapping("/benim")
    public List<Rezervasyon> kendiRezervasyonlari(
            Principal principal) {

        return service.kendiRezervasyonlari(
                principal.getName());
    }

    // Misafirin rezervasyon olusturmasi
    @PostMapping("/benim")
    @ResponseStatus(HttpStatus.CREATED)
    public Rezervasyon kendiRezervasyonunuEkle(
            Principal principal,
            @RequestBody Rezervasyon rezervasyon) {

        return service.kendiRezervasyonunuEkle(
                principal.getName(), rezervasyon);
    }

    // Misafirin kendi rezervasyonunu iptal etmesi
    @DeleteMapping("/benim/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void kendiRezervasyonunuIptalEt(
            Principal principal,
            @PathVariable Integer id) {

        service.kendiRezervasyonunuIptalEt(
                principal.getName(), id);
    }
}