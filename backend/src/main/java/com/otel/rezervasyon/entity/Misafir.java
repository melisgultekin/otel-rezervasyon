package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "Misafir")
public class Misafir {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "MisafirID")
    private Integer misafirId;

    @Column(name = "Ad", nullable = false, length = 50)
    private String ad;

    @Column(name = "Soyad", nullable = false, length = 50)
    private String soyad;

    @Column(name = "TCKN_PasaportNo", nullable = false,
            unique = true, length = 20)
    private String tcknPasaportNo;

    @Column(name = "Telefon", length = 20)
    private String telefon;

    @Column(name = "Eposta", length = 254)
    private String eposta;

    @Column(name = "DogumTarihi")
    private LocalDate dogumTarihi;

    public Integer getMisafirId() {
        return misafirId;
    }

    public void setMisafirId(Integer misafirId) {
        this.misafirId = misafirId;
    }

    public String getAd() {
        return ad;
    }

    public void setAd(String ad) {
        this.ad = ad;
    }

    public String getSoyad() {
        return soyad;
    }

    public void setSoyad(String soyad) {
        this.soyad = soyad;
    }

    public String getTcknPasaportNo() {
        return tcknPasaportNo;
    }

    public void setTcknPasaportNo(String tcknPasaportNo) {
        this.tcknPasaportNo = tcknPasaportNo;
    }

    public String getTelefon() {
        return telefon;
    }

    public void setTelefon(String telefon) {
        this.telefon = telefon;
    }

    public String getEposta() {
        return eposta;
    }

    public void setEposta(String eposta) {
        this.eposta = eposta;
    }

    public LocalDate getDogumTarihi() {
        return dogumTarihi;
    }

    public void setDogumTarihi(LocalDate dogumTarihi) {
        this.dogumTarihi = dogumTarihi;
    }
}
