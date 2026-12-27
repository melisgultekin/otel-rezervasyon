package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.*;
import com.otel.rezervasyon.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.jdbc.core.JdbcTemplate;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;

@Service
public class KonaklamaService {

    private final KonaklamaRepository repository;
    private final RezervasyonRepository rezervasyonRepository;
    private final KullaniciRepository kullaniciRepository;
    private final JdbcTemplate jdbcTemplate;

    public KonaklamaService(
            KonaklamaRepository repository,
            RezervasyonRepository rezervasyonRepository,
            KullaniciRepository kullaniciRepository,
            JdbcTemplate jdbcTemplate) {

        this.repository = repository;
        this.rezervasyonRepository = rezervasyonRepository;
        this.kullaniciRepository = kullaniciRepository;
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<Konaklama> listele() {
        return repository.findAll();
    }

    public Konaklama getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Konaklama bulunamadi."));
    }

    @Transactional
    public Konaklama girisYap(Integer rezervasyonId,
                              String eposta) {

        Rezervasyon rezervasyon = rezervasyonRepository
                .findById(rezervasyonId)
                .orElseThrow(() ->
                        new NoSuchElementException("Rezervasyon bulunamadi."));

        if (!"Onayli".equals(rezervasyon.getDurum())) {
            throw new IllegalArgumentException(
                    "Rezervasyon onayli olmalidir.");
        }
        if (!rezervasyon.getGirisTarihi().equals(
                java.time.LocalDate.now(java.time.ZoneId.of("Europe/Istanbul")))) {
            throw new IllegalArgumentException(
                    "Check-in yalnızca rezervasyonun giriş gününde yapılabilir.");
        }
        if (!"Bos".equals(rezervasyon.getOda().getDurum())) {
            throw new IllegalArgumentException("Oda girise uygun degil.");
        }

        Personel personel = kullaniciRepository.findByEposta(eposta)
                .filter(k -> "Resepsiyon".equals(k.getRol())
                        || "Yonetici".equals(k.getRol()))
                .map(Kullanici::getPersonel)
                .orElseThrow(() -> new org.springframework.web.server.ResponseStatusException(
                        org.springframework.http.HttpStatus.FORBIDDEN,
                        "Personel hesabı gerekli."));

        Konaklama konaklama = repository
                .findByRezervasyon_RezervasyonId(rezervasyonId)
                .orElseGet(Konaklama::new);

        if (konaklama.getGercekGiris() != null) {
            throw new IllegalArgumentException(
                    "Bu rezervasyon icin zaten giris yapilmis.");
        }

        konaklama.setRezervasyon(rezervasyon);
        konaklama.setPersonel(personel);
        konaklama.setGercekGiris(LocalDateTime.now());

        return repository.save(konaklama);
    }

    public Map<String, Object> cikisYap(
            Integer konaklamaId, String odemeTuru) {

        if (!"Nakit".equals(odemeTuru)
                && !"Kart".equals(odemeTuru)) {
            throw new IllegalArgumentException(
                    "Odeme turu Nakit veya Kart olmalidir.");
        }

        return jdbcTemplate.queryForMap(
                "EXEC dbo.sp_CheckOut @KonaklamaID = ?, @OdemeTuru = ?",
                konaklamaId, odemeTuru);
    }
}
