package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.service.MisafirKayitService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class MisafirKayitController {
    private final MisafirKayitService service;

    public MisafirKayitController(MisafirKayitService service) {
        this.service = service;
    }

    @PostMapping("/kayit")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, String> kayit(@RequestBody Map<String, String> veri) {
        service.kayitOl(veri);
        return Map.of("mesaj", "Kayit basarili.");
    }
}

