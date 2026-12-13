package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.OdaTipi;
import com.otel.rezervasyon.service.OdaTipiService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/oda-tipleri")
public class OdaTipiController {

    private final OdaTipiService service;

    public OdaTipiController(OdaTipiService service) {
        this.service = service;
    }

    @GetMapping
    public List<OdaTipi> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public OdaTipi getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public OdaTipi ekle(@RequestBody OdaTipi odaTipi) {
        return service.ekle(odaTipi);
    }

    @PutMapping("/{id}")
    public OdaTipi guncelle(@PathVariable Integer id,
                            @RequestBody OdaTipi odaTipi) {
        return service.guncelle(id, odaTipi);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void sil(@PathVariable Integer id) {
        service.sil(id);
    }
}
