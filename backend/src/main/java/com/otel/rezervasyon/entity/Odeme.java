package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "Odeme")
public class Odeme {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "OdemeID")
    private Integer odemeId;

    @ManyToOne(optional = false)
    @JoinColumn(name = "KonaklamaID", nullable = false)
    private Konaklama konaklama;

    @Column(name = "Tutar", nullable = false,
            precision = 10, scale = 2)
    private BigDecimal tutar;

    @Column(name = "OdemeTuru", nullable = false, length = 20)
    private String odemeTuru;

    @Column(name = "Tarih", nullable = false)
    private LocalDateTime tarih = LocalDateTime.now();

    public Integer getOdemeId() {
        return odemeId;
    }

    public void setOdemeId(Integer odemeId) {
        this.odemeId = odemeId;
    }

    public Konaklama getKonaklama() {
        return konaklama;
    }

    public void setKonaklama(Konaklama konaklama) {
        this.konaklama = konaklama;
    }

    public BigDecimal getTutar() {
        return tutar;
    }

    public void setTutar(BigDecimal tutar) {
        this.tutar = tutar;
    }

    public String getOdemeTuru() {
        return odemeTuru;
    }

    public void setOdemeTuru(String odemeTuru) {
        this.odemeTuru = odemeTuru;
    }

    public LocalDateTime getTarih() {
        return tarih;
    }

    public void setTarih(LocalDateTime tarih) {
        this.tarih = tarih;
    }
}
