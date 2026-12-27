package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.*;
import com.otel.rezervasyon.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;

import java.time.LocalDateTime;
import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional
public class RezervasyonService {

    private final RezervasyonRepository repository;
    private final MisafirRepository misafirRepository;
    private final OdaRepository odaRepository;
    private final KonaklamaRepository konaklamaRepository;
    private final KullaniciRepository kullaniciRepository;

    public RezervasyonService(
            RezervasyonRepository repository,
            MisafirRepository misafirRepository,
            OdaRepository odaRepository,
            KonaklamaRepository konaklamaRepository,
            KullaniciRepository kullaniciRepository) {

        this.repository = repository;
        this.misafirRepository = misafirRepository;
        this.odaRepository = odaRepository;
        this.konaklamaRepository = konaklamaRepository;
        this.kullaniciRepository = kullaniciRepository;
    }

    public List<Rezervasyon> listele() {
        return repository.findAll();
    }

    public Rezervasyon getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Rezervasyon bulunamadi."));
    }

    public List<Rezervasyon> misafireGoreListele(Integer misafirId) {
        return repository.findByMisafir_MisafirId(misafirId);
    }

    public Rezervasyon ekle(Rezervasyon rezervasyon) {
        Rezervasyon yeni = new Rezervasyon();

        bilgileriAktar(yeni, rezervasyon);

        yeni.setDurum("Beklemede");
        yeni.setOlusturmaTarihi(LocalDateTime.now());

        return repository.save(yeni);
    }

    public Rezervasyon guncelle(Integer id, Rezervasyon rezervasyon) {
        Rezervasyon mevcut = getir(id);

        duzenlemeKontrolu(mevcut);
        bilgileriAktar(mevcut, rezervasyon);

        return repository.save(mevcut);
    }

    public Rezervasyon onayla(Integer id) {
        Rezervasyon mevcut = getir(id);

        duzenlemeKontrolu(mevcut);

        mevcut.setDurum("Onayli");
        return repository.save(mevcut);
    }

    public void sil(Integer id) {
        Rezervasyon mevcut = getir(id);

        duzenlemeKontrolu(mevcut);

        mevcut.setDurum("Iptal");
        repository.save(mevcut);
    }

    private void duzenlemeKontrolu(Rezervasyon rezervasyon) {
        if ("Iptal".equals(rezervasyon.getDurum())
                || "Tamamlandi".equals(rezervasyon.getDurum())
                || konaklamaRepository
                .findByRezervasyon_RezervasyonId(
                        rezervasyon.getRezervasyonId()).isPresent()) {

            throw new IllegalArgumentException(
                    "Bu rezervasyon artik degistirilemez.");
        }
    }

    private void bilgileriAktar(
            Rezervasyon hedef, Rezervasyon kaynak) {

        if (kaynak.getMisafir() == null
                || kaynak.getMisafir().getMisafirId() == null
                || kaynak.getOda() == null
                || kaynak.getOda().getOdaId() == null) {

            throw new IllegalArgumentException(
                    "Misafir ve oda secilmelidir.");
        }

        Misafir misafir = misafirRepository
                .findById(kaynak.getMisafir().getMisafirId())
                .orElseThrow(() ->
                        new NoSuchElementException("Misafir bulunamadi."));

        Oda oda = odaRepository
                .findById(kaynak.getOda().getOdaId())
                .orElseThrow(() ->
                        new NoSuchElementException("Oda bulunamadi."));

        if (kaynak.getGirisTarihi() == null
                || kaynak.getCikisTarihi() == null
                || !kaynak.getCikisTarihi()
                .isAfter(kaynak.getGirisTarihi())) {

            throw new IllegalArgumentException("Tarihler gecersiz.");
        }
        if (kaynak.getGirisTarihi().isBefore(
                java.time.LocalDate.now(java.time.ZoneId.of("Europe/Istanbul")))) {
            throw new IllegalArgumentException("Giriş tarihi geçmişte olamaz.");
        }

        if ("Bakimda".equals(oda.getDurum())) {
            throw new IllegalArgumentException("Bakımdaki oda rezerve edilemez.");
        }
        if (kaynak.getKisiSayisi() == null
                || kaynak.getKisiSayisi() <= 0
                || kaynak.getKisiSayisi() > oda.getOdaTipi().getKapasite()) {

            throw new IllegalArgumentException("Kisi sayisi gecersiz.");
        }

        hedef.setMisafir(misafir);
        hedef.setOda(oda);
        hedef.setGirisTarihi(kaynak.getGirisTarihi());
        hedef.setCikisTarihi(kaynak.getCikisTarihi());
        hedef.setKisiSayisi(kaynak.getKisiSayisi());
    }

    // Giris yapan misafiri bulma
    private Misafir girisYapanMisafir(String eposta) {
        Kullanici kullanici = kullaniciRepository
                .findByEposta(eposta)
                .orElseThrow(() ->
                        new ResponseStatusException(HttpStatus.FORBIDDEN));

        if (kullanici.getMisafir() == null
                || !"Misafir".equals(kullanici.getRol())) {

            throw new ResponseStatusException(HttpStatus.FORBIDDEN);
        }

        return kullanici.getMisafir();
    }

    // Misafirin kendi rezervasyonlarini listeleme
    public List<Rezervasyon> kendiRezervasyonlari(String eposta) {
        Misafir misafir = girisYapanMisafir(eposta);

        return misafireGoreListele(misafir.getMisafirId());
    }

    // Misafirin kendi rezervasyonunu olusturmasi
    public Rezervasyon kendiRezervasyonunuEkle(
            String eposta, Rezervasyon rezervasyon) {

        rezervasyon.setMisafir(girisYapanMisafir(eposta));

        return ekle(rezervasyon);
    }

    // Misafirin kendi rezervasyonunu iptal etmesi
    public void kendiRezervasyonunuIptalEt(
            String eposta, Integer id) {

        Misafir misafir = girisYapanMisafir(eposta);
        Rezervasyon rezervasyon = getir(id);

        if (!misafir.getMisafirId().equals(
                rezervasyon.getMisafir().getMisafirId())) {

            throw new ResponseStatusException(HttpStatus.FORBIDDEN);
        }

        sil(id);
    }
}