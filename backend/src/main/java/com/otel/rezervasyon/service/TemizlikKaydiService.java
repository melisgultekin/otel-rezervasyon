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
public class TemizlikKaydiService {

    private final TemizlikKaydiRepository repository;
    private final OdaRepository odaRepository;
    private final PersonelRepository personelRepository;

    public TemizlikKaydiService(
            TemizlikKaydiRepository repository,
            OdaRepository odaRepository,
            PersonelRepository personelRepository) {

        this.repository = repository;
        this.odaRepository = odaRepository;
        this.personelRepository = personelRepository;
    }

    public List<TemizlikKaydi> listele() {
        return repository.findAll();
    }

    public TemizlikKaydi getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Temizlik kaydi bulunamadi."));
    }

    public TemizlikKaydi temizligiTamamla(
            Integer odaId, Integer personelId) {

        Oda oda = odaRepository.findById(odaId)
                .orElseThrow(() ->
                        new NoSuchElementException("Oda bulunamadi."));

        Personel personel = personelRepository.findById(personelId)
                .orElseThrow(() ->
                        new NoSuchElementException("Personel bulunamadi."));

        if (!"Temizlikte".equals(oda.getDurum())) {
            throw new IllegalArgumentException(
                    "Oda temizlik durumunda degil.");
        }

        TemizlikKaydi kayit = new TemizlikKaydi();

        kayit.setOda(oda);
        kayit.setPersonel(personel);
        kayit.setTarih(LocalDateTime.now());
        kayit.setDurum("Tamamlandi");

        oda.setDurum("Bos");
        odaRepository.save(oda);

        return repository.save(kayit);
    }
}
