package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.TemizlikKaydi;
import com.otel.rezervasyon.service.TemizlikKaydiService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

import java.util.List;

@RestController
@RequestMapping("/api/temizlik-kayitlari")
public class TemizlikKaydiController {

    private final TemizlikKaydiService service;

    public TemizlikKaydiController(TemizlikKaydiService service) {
        this.service = service;
    }

    @GetMapping
    public List<TemizlikKaydi> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public TemizlikKaydi getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @PostMapping("/tamamla")
    @ResponseStatus(HttpStatus.CREATED)
    public TemizlikKaydi temizligiTamamla(
            @RequestParam Integer odaId,
            @RequestParam Integer personelId) {

        return service.temizligiTamamla(odaId, personelId);
    }
}
