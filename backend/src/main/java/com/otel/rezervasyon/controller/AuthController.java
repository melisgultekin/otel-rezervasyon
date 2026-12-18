package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.service.KullaniciService;
import com.otel.rezervasyon.security.JwtService;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final KullaniciService kullaniciService;
    private final JwtService jwtService;

    public AuthController(KullaniciService kullaniciService,
                          JwtService jwtService) {
        this.kullaniciService = kullaniciService;
        this.jwtService = jwtService;
    }

    @PostMapping("/login")
    public Map<String, String> login(
            @RequestBody Map<String, String> veri) {

        String eposta = veri.get("eposta");
        String sifre = veri.get("sifre");

        String token = kullaniciService.girisYap(
                eposta, sifre, jwtService);

        return Map.of("token", token);
    }
}