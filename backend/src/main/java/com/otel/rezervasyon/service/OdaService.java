package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.Oda;
import com.otel.rezervasyon.entity.OdaTipi;
import com.otel.rezervasyon.repository.OdaRepository;
import com.otel.rezervasyon.repository.OdaTipiRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.otel.rezervasyon.repository.RezervasyonRepository;

import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional
public class OdaService {

    private final OdaRepository repository;
    private final OdaTipiRepository odaTipiRepository;
    private final RezervasyonRepository rezervasyonRepository;

    public OdaService(OdaRepository repository,
                      OdaTipiRepository odaTipiRepository,
                      RezervasyonRepository rezervasyonRepository) {

        this.repository = repository;
        this.odaTipiRepository = odaTipiRepository;
        this.rezervasyonRepository = rezervasyonRepository;
    }

    public List<Oda> listele() {
        return repository.findAll();
    }

    public Oda getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Oda bulunamadi."));
    }

    public List<Oda> odaTipineGoreListele(Integer odaTipiId) {
        return repository.findByOdaTipi_OdaTipiId(odaTipiId);
    }

    public Oda ekle(Oda oda) {
        oda.setOdaId(null);
        oda.setOdaTipi(odaTipiniGetir(oda));
        oda.setDurum("Bos");

        return repository.save(oda);
    }

    public Oda guncelle(Integer id, Oda oda) {
        Oda mevcut = getir(id);

        String durum = oda.getDurum();

        if (durum != null && !durum.equals(mevcut.getDurum())) {

            if ("Bos".equals(mevcut.getDurum())
                    && "Bakimda".equals(durum)) {

                if (rezervasyonRepository
                        .existsByOda_OdaIdAndDurumInAndCikisTarihiAfter(
                                id,
                                List.of("Beklemede", "Onayli"),
                                java.time.LocalDate.now(
                                        java.time.ZoneId.of("Europe/Istanbul")))) {

                    throw new IllegalArgumentException(
                            "Rezervasyonu olan oda bakıma alınamaz.");
                }

                mevcut.setDurum("Bakimda");

            } else if ("Bakimda".equals(mevcut.getDurum())
                    && "Bos".equals(durum)) {

                mevcut.setDurum("Bos");

            } else {
                throw new IllegalArgumentException(
                        "Geçersiz oda durumu değişikliği.");
            }
        }

        mevcut.setOdaNumarasi(oda.getOdaNumarasi());
        mevcut.setKat(oda.getKat());
        mevcut.setOdaTipi(odaTipiniGetir(oda));

        return repository.save(mevcut);
    }

    public void sil(Integer id) {
        repository.delete(getir(id));
    }

    private OdaTipi odaTipiniGetir(Oda oda) {
        if (oda.getOdaTipi() == null
                || oda.getOdaTipi().getOdaTipiId() == null) {

            throw new IllegalArgumentException("Oda tipi secilmelidir.");
        }

        return odaTipiRepository
                .findById(oda.getOdaTipi().getOdaTipiId())
                .orElseThrow(() ->
                        new NoSuchElementException("Oda tipi bulunamadi."));
    }
}
