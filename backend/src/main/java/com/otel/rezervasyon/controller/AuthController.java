package com.otel.rezervasyon.controller;

import java.util.Map;

import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.otel.rezervasyon.security.JwtService;
import com.otel.rezervasyon.service.KullaniciService;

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