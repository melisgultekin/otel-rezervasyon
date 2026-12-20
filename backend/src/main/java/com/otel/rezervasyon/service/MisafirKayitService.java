package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.Misafir;
import com.otel.rezervasyon.entity.Kullanici;
import com.otel.rezervasyon.repository.MisafirRepository;
import com.otel.rezervasyon.repository.KullaniciRepository;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.Map;

@Service
public class MisafirKayitService {
    private final MisafirRepository misafirRepository;
    private final KullaniciRepository kullaniciRepository;

    public MisafirKayitService(MisafirRepository misafirRepository,
                               KullaniciRepository kullaniciRepository) {
        this.misafirRepository = misafirRepository;
        this.kullaniciRepository = kullaniciRepository;
    }

    @Transactional
    public void kayitOl(Map<String, String> veri) {
        String ad = zorunlu(veri, "ad", 50);
        String soyad = zorunlu(veri, "soyad", 50);
        String kimlik = zorunlu(veri, "tcknPasaportNo", 20);
        String eposta = zorunlu(veri, "eposta", 254).toLowerCase(Locale.ROOT);
        String telefon = veri.get("telefon");
        String sifre = veri.get("sifre");

        if (!eposta.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new IllegalArgumentException("E-posta gecersiz.");
        }
        if (telefon != null && telefon.trim().length() > 20) {
            throw new IllegalArgumentException("Telefon gecersiz.");
        }
        if (sifre == null || sifre.isBlank() || sifre.length() < 8
                || sifre.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new IllegalArgumentException("Sifre en az 8 karakter ve en fazla 72 bayt olmalidir.");
        }
        if (kullaniciRepository.existsByEposta(eposta)
                || misafirRepository.existsByTcknPasaportNo(kimlik)) {
            throw new IllegalArgumentException("Bu bilgilerle kayit yapilamaz.");
        }

        Misafir misafir = new Misafir();
        misafir.setAd(ad);
        misafir.setSoyad(soyad);
        misafir.setTcknPasaportNo(kimlik);
        misafir.setTelefon(telefon == null || telefon.isBlank() ? null : telefon.trim());
        misafir.setEposta(eposta);
        misafir = misafirRepository.save(misafir);

        Kullanici kullanici = new Kullanici();
        kullanici.setEposta(eposta);
        kullanici.setSifreHash(new BCryptPasswordEncoder().encode(sifre));
        kullanici.setRol("Misafir");
        kullanici.setMisafir(misafir);
        kullaniciRepository.save(kullanici);
    }

    private String zorunlu(Map<String, String> veri, String alan, int max) {
        String deger = veri.get(alan);
        if (deger == null || deger.isBlank() || deger.trim().length() > max) {
            throw new IllegalArgumentException(alan + " gecersiz.");
        }
        return deger.trim();
    }
}

