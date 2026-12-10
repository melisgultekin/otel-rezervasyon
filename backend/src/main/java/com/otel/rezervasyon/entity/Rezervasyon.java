package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "Rezervasyon")
public class Rezervasyon {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "RezervasyonID")
    private Integer rezervasyonId;

    @ManyToOne(optional = false)
    @JoinColumn(name = "MisafirID", nullable = false)
    private Misafir misafir;

    @ManyToOne(optional = false)
    @JoinColumn(name = "OdaID", nullable = false)
    private Oda oda;

    @Column(name = "GirisTarihi", nullable = false)
    private LocalDate girisTarihi;

    @Column(name = "CikisTarihi", nullable = false)
    private LocalDate cikisTarihi;

    @Column(name = "KisiSayisi", nullable = false)
    private Integer kisiSayisi;

    @Column(name = "Durum", nullable = false, length = 20)
    private String durum = "Beklemede";

    @Column(name = "OlusturmaTarihi", nullable = false)
    private LocalDateTime olusturmaTarihi = LocalDateTime.now();

    public Integer getRezervasyonId() {
        return rezervasyonId;
    }

    public void setRezervasyonId(Integer rezervasyonId) {
        this.rezervasyonId = rezervasyonId;
    }

    public Misafir getMisafir() {
        return misafir;
    }

    public void setMisafir(Misafir misafir) {
        this.misafir = misafir;
    }

    public Oda getOda() {
        return oda;
    }

    public void setOda(Oda oda) {
        this.oda = oda;
    }

    public LocalDate getGirisTarihi() {
        return girisTarihi;
    }

    public void setGirisTarihi(LocalDate girisTarihi) {
        this.girisTarihi = girisTarihi;
    }

    public LocalDate getCikisTarihi() {
        return cikisTarihi;
    }

    public void setCikisTarihi(LocalDate cikisTarihi) {
        this.cikisTarihi = cikisTarihi;
    }

    public Integer getKisiSayisi() {
        return kisiSayisi;
    }

    public void setKisiSayisi(Integer kisiSayisi) {
        this.kisiSayisi = kisiSayisi;
    }

    public String getDurum() {
        return durum;
    }

    public void setDurum(String durum) {
        this.durum = durum;
    }

    public LocalDateTime getOlusturmaTarihi() {
        return olusturmaTarihi;
    }

    public void setOlusturmaTarihi(LocalDateTime olusturmaTarihi) {
        this.olusturmaTarihi = olusturmaTarihi;
    }
}
