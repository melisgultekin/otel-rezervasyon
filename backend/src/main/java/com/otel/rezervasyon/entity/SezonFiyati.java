package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.math.BigDecimal;

@Entity
@Table(name = "SezonFiyati")
public class SezonFiyati {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "SezonFiyatiID")
    private Integer sezonFiyatiId;

    @ManyToOne(optional = false)
    @JoinColumn(name = "OdaTipiID", nullable = false)
    private OdaTipi odaTipi;

    @Column(name = "BaslangicTarihi", nullable = false)
    private LocalDate baslangicTarihi;

    @Column(name = "BitisTarihi", nullable = false)
    private LocalDate bitisTarihi;

    @Column(name = "GecelikFiyat", nullable = false,
            precision = 10, scale = 2)
    private BigDecimal gecelikFiyat;

    public Integer getSezonFiyatiId() {
        return sezonFiyatiId;
    }

    public void setSezonFiyatiId(Integer sezonFiyatiId) {
        this.sezonFiyatiId = sezonFiyatiId;
    }

    public OdaTipi getOdaTipi() {
        return odaTipi;
    }

    public void setOdaTipi(OdaTipi odaTipi) {
        this.odaTipi = odaTipi;
    }

    public LocalDate getBaslangicTarihi() {
        return baslangicTarihi;
    }

    public void setBaslangicTarihi(LocalDate baslangicTarihi) {
        this.baslangicTarihi = baslangicTarihi;
    }

    public LocalDate getBitisTarihi() {
        return bitisTarihi;
    }

    public void setBitisTarihi(LocalDate bitisTarihi) {
        this.bitisTarihi = bitisTarihi;
    }

    public BigDecimal getGecelikFiyat() {
        return gecelikFiyat;
    }

    public void setGecelikFiyat(BigDecimal gecelikFiyat) {
        this.gecelikFiyat = gecelikFiyat;
    }
}
