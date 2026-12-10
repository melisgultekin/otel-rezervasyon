package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name = "OdaTipi")
public class OdaTipi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "OdaTipiID")
    private Integer odaTipiId;

    @Column(name = "TipAdi", nullable = false,
            unique = true, length = 50)
    private String tipAdi;

    @Column(name = "Kapasite", nullable = false)
    private Integer kapasite;

    @Column(name = "Aciklama", length = 300)
    private String aciklama;

    @Column(name = "TemelFiyat", nullable = false,
            precision = 10, scale = 2)
    private BigDecimal temelFiyat;

    public Integer getOdaTipiId() {
        return odaTipiId;
    }

    public void setOdaTipiId(Integer odaTipiId) {
        this.odaTipiId = odaTipiId;
    }

    public String getTipAdi() {
        return tipAdi;
    }

    public void setTipAdi(String tipAdi) {
        this.tipAdi = tipAdi;
    }

    public Integer getKapasite() {
        return kapasite;
    }

    public void setKapasite(Integer kapasite) {
        this.kapasite = kapasite;
    }

    public String getAciklama() {
        return aciklama;
    }

    public void setAciklama(String aciklama) {
        this.aciklama = aciklama;
    }

    public BigDecimal getTemelFiyat() {
        return temelFiyat;
    }

    public void setTemelFiyat(BigDecimal temelFiyat) {
        this.temelFiyat = temelFiyat;
    }
}
