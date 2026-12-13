package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.service.ViewService;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/viewler")
public class ViewController {

    private final ViewService service;

    public ViewController(ViewService service) {
        this.service = service;
    }

    @GetMapping("/bugun-giris-cikis")
    public List<Map<String, Object>> bugunGirisCikis() {
        return service.bugunGirisCikis();
    }

    @GetMapping("/oda-durum-son-temizlik")
    public List<Map<String, Object>> odaDurumSonTemizlik() {
        return service.odaDurumSonTemizlik();
    }
}
