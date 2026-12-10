package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name = "EkHizmet")
public class EkHizmet {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "EkHizmetID")
    private Integer ekHizmetId;

    @Column(name = "HizmetAdi", nullable = false,
            unique = true, length = 100)
    private String hizmetAdi;

    @Column(name = "BirimFiyat", nullable = false,
            precision = 10, scale = 2)
    private BigDecimal birimFiyat;

    public Integer getEkHizmetId() {
        return ekHizmetId;
    }

    public void setEkHizmetId(Integer ekHizmetId) {
        this.ekHizmetId = ekHizmetId;
    }

    public String getHizmetAdi() {
        return hizmetAdi;
    }

    public void setHizmetAdi(String hizmetAdi) {
        this.hizmetAdi = hizmetAdi;
    }

    public BigDecimal getBirimFiyat() {
        return birimFiyat;
    }

    public void setBirimFiyat(BigDecimal birimFiyat) {
        this.birimFiyat = birimFiyat;
    }
}
