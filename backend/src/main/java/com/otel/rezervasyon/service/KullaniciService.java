package com.otel.rezervasyon.service;

import java.util.NoSuchElementException;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.otel.rezervasyon.entity.Kullanici;
import com.otel.rezervasyon.repository.KullaniciRepository;
import com.otel.rezervasyon.security.JwtService;

@Service
@Transactional(readOnly = true)
public class KullaniciService {

    private final KullaniciRepository repository;

    public KullaniciService(KullaniciRepository repository) {
        this.repository = repository;
    }

    public Kullanici getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Kullanici bulunamadi."));
    }

    public Kullanici epostayaGoreGetir(String eposta) {
        return repository.findByEposta(eposta)
                .orElseThrow(() ->
                        new NoSuchElementException("Kullanici bulunamadi."));
    }

    public boolean epostaVarMi(String eposta) {
        return repository.existsByEposta(eposta);
    }

    public String girisYap(String eposta, String sifre,
                           JwtService jwtService) {

        Kullanici kullanici = repository.findByEposta(eposta)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED,
                        "E-posta veya sifre hatali."));

        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

        if (!encoder.matches(sifre, kullanici.getSifreHash())) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "E-posta veya sifre hatali.");
        }

        return jwtService.tokenOlustur(
                kullanici.getEposta(),
                kullanici.getRol());
    }
}