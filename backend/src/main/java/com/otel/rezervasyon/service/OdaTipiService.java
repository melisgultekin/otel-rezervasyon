package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.OdaTipi;
import com.otel.rezervasyon.repository.OdaTipiRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional
public class OdaTipiService {

    private final OdaTipiRepository repository;

    public OdaTipiService(OdaTipiRepository repository) {
        this.repository = repository;
    }

    public List<OdaTipi> listele() {
        return repository.findAll();
    }

    public OdaTipi getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Oda tipi bulunamadi."));
    }

    public OdaTipi ekle(OdaTipi odaTipi) {
        odaTipi.setOdaTipiId(null);
        return repository.save(odaTipi);
    }

    public OdaTipi guncelle(Integer id, OdaTipi odaTipi) {
        OdaTipi mevcut = getir(id);

        mevcut.setTipAdi(odaTipi.getTipAdi());
        mevcut.setKapasite(odaTipi.getKapasite());
        mevcut.setAciklama(odaTipi.getAciklama());
        mevcut.setTemelFiyat(odaTipi.getTemelFiyat());

        return repository.save(mevcut);
    }

    public void sil(Integer id) {
        repository.delete(getir(id));
    }
}
