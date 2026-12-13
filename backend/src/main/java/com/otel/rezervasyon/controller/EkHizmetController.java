package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.EkHizmet;
import com.otel.rezervasyon.service.EkHizmetService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/ek-hizmetler")
public class EkHizmetController {

    private final EkHizmetService service;

    public EkHizmetController(EkHizmetService service) {
        this.service = service;
    }

    @GetMapping
    public List<EkHizmet> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public EkHizmet getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public EkHizmet ekle(@RequestBody EkHizmet ekHizmet) {
        return service.ekle(ekHizmet);
    }

    @PutMapping("/{id}")
    public EkHizmet guncelle(
            @PathVariable Integer id,
            @RequestBody EkHizmet ekHizmet) {

        return service.guncelle(id, ekHizmet);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void sil(@PathVariable Integer id) {
        service.sil(id);
    }
}
