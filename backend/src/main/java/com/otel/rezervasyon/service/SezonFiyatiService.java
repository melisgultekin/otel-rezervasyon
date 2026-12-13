package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.SezonFiyati;
import com.otel.rezervasyon.entity.OdaTipi;
import com.otel.rezervasyon.repository.SezonFiyatiRepository;
import com.otel.rezervasyon.repository.OdaTipiRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional
public class SezonFiyatiService {

    private final SezonFiyatiRepository repository;
    private final OdaTipiRepository odaTipiRepository;

    public SezonFiyatiService(
            SezonFiyatiRepository repository,
            OdaTipiRepository odaTipiRepository) {

        this.repository = repository;
        this.odaTipiRepository = odaTipiRepository;
    }

    public List<SezonFiyati> listele() {
        return repository.findAll();
    }

    public SezonFiyati getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Sezon fiyati bulunamadi."));
    }

    public SezonFiyati ekle(SezonFiyati sezonFiyati) {
        sezonFiyati.setSezonFiyatiId(null);
        sezonFiyati.setOdaTipi(odaTipiniGetir(sezonFiyati));

        return repository.save(sezonFiyati);
    }

    public SezonFiyati guncelle(Integer id, SezonFiyati sezonFiyati) {
        SezonFiyati mevcut = getir(id);

        mevcut.setOdaTipi(odaTipiniGetir(sezonFiyati));
        mevcut.setBaslangicTarihi(sezonFiyati.getBaslangicTarihi());
        mevcut.setBitisTarihi(sezonFiyati.getBitisTarihi());
        mevcut.setGecelikFiyat(sezonFiyati.getGecelikFiyat());

        return repository.save(mevcut);
    }

    public void sil(Integer id) {
        repository.delete(getir(id));
    }

    private OdaTipi odaTipiniGetir(SezonFiyati sezonFiyati) {
        if (sezonFiyati.getOdaTipi() == null
                || sezonFiyati.getOdaTipi().getOdaTipiId() == null) {
            throw new IllegalArgumentException("Oda tipi secilmelidir.");
        }

        return odaTipiRepository
                .findById(sezonFiyati.getOdaTipi().getOdaTipiId())
                .orElseThrow(() ->
                        new NoSuchElementException("Oda tipi bulunamadi."));
    }
}
