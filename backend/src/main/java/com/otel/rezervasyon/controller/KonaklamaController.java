package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.Konaklama;
import com.otel.rezervasyon.service.KonaklamaService;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/konaklamalar")
public class KonaklamaController {

    private final KonaklamaService service;

    public KonaklamaController(KonaklamaService service) {
        this.service = service;
    }

    @GetMapping
    public List<Konaklama> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public Konaklama getir(@PathVariable Integer id) {
        return service.getir(id);
    }

    @PostMapping("/giris")
    public Konaklama girisYap(
            @RequestParam Integer rezervasyonId,
            java.security.Principal principal) {

        return service.girisYap(rezervasyonId, principal.getName());
    }

    @PostMapping("/{id}/cikis")
    public Map<String, Object> cikisYap(
            @PathVariable Integer id,
            @RequestParam String odemeTuru) {

        return service.cikisYap(id, odemeTuru);
    }
}
