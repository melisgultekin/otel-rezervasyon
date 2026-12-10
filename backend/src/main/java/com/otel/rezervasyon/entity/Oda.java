package com.otel.rezervasyon.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "Oda")
public class Oda {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "OdaID")
    private Integer odaId;

    @Column(name = "OdaNumarasi", nullable = false,
            unique = true, length = 10)
    private String odaNumarasi;

    @Column(name = "Kat", nullable = false)
    private Integer kat;

    @ManyToOne(optional = false)
    @JoinColumn(name = "OdaTipiID", nullable = false)
    private OdaTipi odaTipi;

    @Column(name = "Durum", nullable = false, length = 20)
    private String durum = "Bos";

    public Integer getOdaId() {
        return odaId;
    }

    public void setOdaId(Integer odaId) {
        this.odaId = odaId;
    }

    public String getOdaNumarasi() {
        return odaNumarasi;
    }

    public void setOdaNumarasi(String odaNumarasi) {
        this.odaNumarasi = odaNumarasi;
    }

    public Integer getKat() {
        return kat;
    }

    public void setKat(Integer kat) {
        this.kat = kat;
    }

    public OdaTipi getOdaTipi() {
        return odaTipi;
    }

    public void setOdaTipi(OdaTipi odaTipi) {
        this.odaTipi = odaTipi;
    }

    public String getDurum() {
        return durum;
    }

    public void setDurum(String durum) {
        this.durum = durum;
    }
}
