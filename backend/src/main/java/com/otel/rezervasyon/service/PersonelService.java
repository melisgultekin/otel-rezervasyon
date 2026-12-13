package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.Personel;
import com.otel.rezervasyon.repository.PersonelRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional
public class PersonelService {

    private final PersonelRepository repository;

    public PersonelService(PersonelRepository repository) {
        this.repository = repository;
    }

    public List<Personel> listele() {
        return repository.findAll();
    }

    public Personel getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Personel bulunamadi."));
    }

    public Personel ekle(Personel personel) {
        personel.setPersonelId(null);
        return repository.save(personel);
    }

    public Personel guncelle(Integer id, Personel personel) {
        Personel mevcut = getir(id);

        mevcut.setAd(personel.getAd());
        mevcut.setSoyad(personel.getSoyad());
        mevcut.setGorev(personel.getGorev());
        mevcut.setIseGirisTarihi(personel.getIseGirisTarihi());

        return repository.save(mevcut);
    }

    public void sil(Integer id) {
        repository.delete(getir(id));
    }
}
