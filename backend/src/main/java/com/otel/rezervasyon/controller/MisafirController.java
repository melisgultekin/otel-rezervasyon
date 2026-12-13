package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.Misafir;
import com.otel.rezervasyon.service.MisafirService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/misafirler")
public class MisafirController {

    private final MisafirService service;

    public MisafirController(MisafirService service) {
        this.service = service;
    }

    @GetMapping
    public List<Misafir> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public Misafir getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Misafir ekle(@RequestBody Misafir misafir) {
        return service.ekle(misafir);
    }

    @PutMapping("/{id}")
    public Misafir guncelle(@PathVariable Integer id,
                            @RequestBody Misafir misafir) {
        return service.guncelle(id, misafir);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void sil(@PathVariable Integer id) {
        service.sil(id);
    }
}
