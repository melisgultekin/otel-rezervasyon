package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.Personel;
import com.otel.rezervasyon.service.PersonelService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/personeller")
public class PersonelController {

    private final PersonelService service;

    public PersonelController(PersonelService service) {
        this.service = service;
    }

    @GetMapping
    public List<Personel> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public Personel getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Personel ekle(@RequestBody Personel personel) {
        return service.ekle(personel);
    }

    @PutMapping("/{id}")
    public Personel guncelle(@PathVariable Integer id,
                             @RequestBody Personel personel) {
        return service.guncelle(id, personel);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void sil(@PathVariable Integer id) {
        service.sil(id);
    }
}
