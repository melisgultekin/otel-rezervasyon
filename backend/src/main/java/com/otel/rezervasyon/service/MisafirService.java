package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.Misafir;
import com.otel.rezervasyon.repository.MisafirRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Objects;
import java.util.NoSuchElementException;

@Service
@Transactional
public class MisafirService {

    private final MisafirRepository repository;

    public MisafirService(MisafirRepository repository) {
        this.repository = repository;
    }

    public List<Misafir> listele() {
        return repository.findAll();
    }

    public Misafir getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Misafir bulunamadi."));
    }

    public Misafir ekle(Misafir misafir) {
        if (repository.existsByTcknPasaportNo(
                misafir.getTcknPasaportNo())) {
            throw new IllegalArgumentException("Misafir zaten kayitli.");
        }

        misafir.setMisafirId(null);
        return repository.save(misafir);
    }

    public Misafir guncelle(Integer id, Misafir misafir) {
        Misafir mevcut = getir(id);

        if (!Objects.equals(mevcut.getTcknPasaportNo(),
                misafir.getTcknPasaportNo())
                && repository.existsByTcknPasaportNo(
                misafir.getTcknPasaportNo())) {
            throw new IllegalArgumentException("Kimlik numarasi zaten kayitli.");
        }

        mevcut.setAd(misafir.getAd());
        mevcut.setSoyad(misafir.getSoyad());
        mevcut.setTcknPasaportNo(misafir.getTcknPasaportNo());
        mevcut.setTelefon(misafir.getTelefon());
        mevcut.setEposta(misafir.getEposta());
        mevcut.setDogumTarihi(misafir.getDogumTarihi());

        return repository.save(mevcut);
    }

    public void sil(Integer id) {
        repository.delete(getir(id));
    }
}
