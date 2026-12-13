package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.Oda;
import com.otel.rezervasyon.service.OdaService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/odalar")
public class OdaController {

    private final OdaService service;

    public OdaController(OdaService service) {
        this.service = service;
    }

    @GetMapping
    public List<Oda> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public Oda getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @GetMapping("/oda-tipi/{odaTipiId}")
    public List<Oda> odaTipineGoreListele(
            @PathVariable Integer odaTipiId) {

        return service.odaTipineGoreListele(odaTipiId);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Oda ekle(@RequestBody Oda oda) {
        return service.ekle(oda);
    }

    @PutMapping("/{id}")
    public Oda guncelle(@PathVariable Integer id,
                        @RequestBody Oda oda) {

        return service.guncelle(id, oda);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void sil(@PathVariable Integer id) {
        service.sil(id);
    }
}
