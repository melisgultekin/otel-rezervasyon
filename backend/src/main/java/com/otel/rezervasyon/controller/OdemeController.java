package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.Odeme;
import com.otel.rezervasyon.service.OdemeService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/odemeler")
public class OdemeController {

    private final OdemeService service;

    public OdemeController(OdemeService service) {
        this.service = service;
    }

    @GetMapping
    public List<Odeme> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public Odeme getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @GetMapping("/konaklama/{konaklamaId}")
    public List<Odeme> konaklamayaGoreListele(
            @PathVariable Integer konaklamaId) {

        return service.konaklamayaGoreListele(konaklamaId);
    }
}
