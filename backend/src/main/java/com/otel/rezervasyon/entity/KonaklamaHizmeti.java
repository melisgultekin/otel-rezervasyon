package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "KonaklamaHizmeti")
public class KonaklamaHizmeti {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "KonaklamaHizmetID")
    private Integer konaklamaHizmetId;

    @ManyToOne(optional = false)
    @JoinColumn(name = "KonaklamaID", nullable = false)
    private Konaklama konaklama;

    @ManyToOne(optional = false)
    @JoinColumn(name = "EkHizmetID", nullable = false)
    private EkHizmet ekHizmet;

    @Column(name = "Adet", nullable = false)
    private Integer adet;

    @Column(name = "Tarih", nullable = false)
    private LocalDateTime tarih = LocalDateTime.now();

    public Integer getKonaklamaHizmetId() {
        return konaklamaHizmetId;
    }

    public void setKonaklamaHizmetId(Integer konaklamaHizmetId) {
        this.konaklamaHizmetId = konaklamaHizmetId;
    }

    public Konaklama getKonaklama() {
        return konaklama;
    }

    public void setKonaklama(Konaklama konaklama) {
        this.konaklama = konaklama;
    }

    public EkHizmet getEkHizmet() {
        return ekHizmet;
    }

    public void setEkHizmet(EkHizmet ekHizmet) {
        this.ekHizmet = ekHizmet;
    }

    public Integer getAdet() {
        return adet;
    }

    public void setAdet(Integer adet) {
        this.adet = adet;
    }

    public LocalDateTime getTarih() {
        return tarih;
    }

    public void setTarih(LocalDateTime tarih) {
        this.tarih = tarih;
    }
}
