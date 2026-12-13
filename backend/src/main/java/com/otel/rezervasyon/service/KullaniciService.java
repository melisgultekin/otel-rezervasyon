package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.Kullanici;
import com.otel.rezervasyon.repository.KullaniciRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.NoSuchElementException;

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
}
