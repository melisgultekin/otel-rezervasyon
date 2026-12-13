package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.*;
import com.otel.rezervasyon.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional
public class KonaklamaHizmetiService {

    private final KonaklamaHizmetiRepository repository;
    private final KonaklamaRepository konaklamaRepository;
    private final EkHizmetRepository ekHizmetRepository;

    public KonaklamaHizmetiService(
            KonaklamaHizmetiRepository repository,
            KonaklamaRepository konaklamaRepository,
            EkHizmetRepository ekHizmetRepository) {

        this.repository = repository;
        this.konaklamaRepository = konaklamaRepository;
        this.ekHizmetRepository = ekHizmetRepository;
    }

    public List<KonaklamaHizmeti> listele() {
        return repository.findAll();
    }

    public KonaklamaHizmeti getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Hizmet kaydi bulunamadi."));
    }

    public List<KonaklamaHizmeti> konaklamayaGoreListele(
            Integer konaklamaId) {

        return repository.findByKonaklama_KonaklamaId(konaklamaId);
    }

    public KonaklamaHizmeti ekle(KonaklamaHizmeti hizmet) {

        if (hizmet.getKonaklama() == null
                || hizmet.getKonaklama().getKonaklamaId() == null
                || hizmet.getEkHizmet() == null
                || hizmet.getEkHizmet().getEkHizmetId() == null) {

            throw new IllegalArgumentException(
                    "Konaklama ve ek hizmet secilmelidir.");
        }

        Konaklama konaklama = konaklamaRepository
                .findById(hizmet.getKonaklama().getKonaklamaId())
                .orElseThrow(() ->
                        new NoSuchElementException("Konaklama bulunamadi."));

        EkHizmet ekHizmet = ekHizmetRepository
                .findById(hizmet.getEkHizmet().getEkHizmetId())
                .orElseThrow(() ->
                        new NoSuchElementException("Ek hizmet bulunamadi."));

        aktifKonaklamaKontrolu(konaklama);

        hizmet.setKonaklamaHizmetId(null);
        hizmet.setKonaklama(konaklama);
        hizmet.setEkHizmet(ekHizmet);
        hizmet.setTarih(LocalDateTime.now());

        return repository.save(hizmet);
    }

    public KonaklamaHizmeti guncelle(
            Integer id, KonaklamaHizmeti hizmet) {

        KonaklamaHizmeti mevcut = getir(id);

        aktifKonaklamaKontrolu(mevcut.getKonaklama());

        mevcut.setAdet(hizmet.getAdet());

        return repository.save(mevcut);
    }

    public void sil(Integer id) {
        KonaklamaHizmeti mevcut = getir(id);

        aktifKonaklamaKontrolu(mevcut.getKonaklama());

        repository.delete(mevcut);
    }

    private void aktifKonaklamaKontrolu(Konaklama konaklama) {
        if (konaklama.getGercekGiris() == null
                || konaklama.getGercekCikis() != null) {

            throw new IllegalArgumentException(
                    "Konaklama aktif degil.");
        }
    }
}
