package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.KonaklamaHizmeti;
import com.otel.rezervasyon.service.KonaklamaHizmetiService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/konaklama-hizmetleri")
public class KonaklamaHizmetiController {

    private final KonaklamaHizmetiService service;

    public KonaklamaHizmetiController(
            KonaklamaHizmetiService service) {

        this.service = service;
    }

    @GetMapping
    public List<KonaklamaHizmeti> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public KonaklamaHizmeti getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @GetMapping("/konaklama/{konaklamaId}")
    public List<KonaklamaHizmeti> konaklamayaGoreListele(
            @PathVariable Integer konaklamaId) {

        return service.konaklamayaGoreListele(konaklamaId);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public KonaklamaHizmeti ekle(
            @RequestBody KonaklamaHizmeti hizmet) {

        return service.ekle(hizmet);
    }

    @PutMapping("/{id}")
    public KonaklamaHizmeti guncelle(
            @PathVariable Integer id,
            @RequestBody KonaklamaHizmeti hizmet) {

        return service.guncelle(id, hizmet);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void sil(@PathVariable Integer id) {
        service.sil(id);
    }
}
