package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.EkHizmet;
import com.otel.rezervasyon.repository.EkHizmetRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional
public class EkHizmetService {

    private final EkHizmetRepository repository;

    public EkHizmetService(EkHizmetRepository repository) {
        this.repository = repository;
    }

    public List<EkHizmet> listele() {
        return repository.findAll();
    }

    public EkHizmet getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Ek hizmet bulunamadi."));
    }

    public EkHizmet ekle(EkHizmet ekHizmet) {
        ekHizmet.setEkHizmetId(null);
        return repository.save(ekHizmet);
    }

    public EkHizmet guncelle(Integer id, EkHizmet ekHizmet) {
        EkHizmet mevcut = getir(id);

        mevcut.setHizmetAdi(ekHizmet.getHizmetAdi());
        mevcut.setBirimFiyat(ekHizmet.getBirimFiyat());

        return repository.save(mevcut);
    }

    public void sil(Integer id) {
        repository.delete(getir(id));
    }
}
