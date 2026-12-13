package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.Odeme;
import com.otel.rezervasyon.repository.OdemeRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional(readOnly = true)
public class OdemeService {

    private final OdemeRepository repository;

    public OdemeService(OdemeRepository repository) {
        this.repository = repository;
    }

    public List<Odeme> listele() {
        return repository.findAll();
    }

    public Odeme getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Odeme bulunamadi."));
    }

    public List<Odeme> konaklamayaGoreListele(Integer konaklamaId) {
        return repository.findByKonaklama_KonaklamaId(konaklamaId);
    }
}
