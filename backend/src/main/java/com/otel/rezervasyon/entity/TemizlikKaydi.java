package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "TemizlikKaydi")
public class TemizlikKaydi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "TemizlikKaydiID")
    private Integer temizlikKaydiId;

    @ManyToOne(optional = false)
    @JoinColumn(name = "OdaID", nullable = false)
    private Oda oda;

    @ManyToOne(optional = false)
    @JoinColumn(name = "PersonelID", nullable = false)
    private Personel personel;

    @Column(name = "Tarih", nullable = false)
    private LocalDateTime tarih = LocalDateTime.now();

    @Column(name = "Durum", nullable = false, length = 30)
    private String durum;

    public Integer getTemizlikKaydiId() {
        return temizlikKaydiId;
    }

    public void setTemizlikKaydiId(Integer temizlikKaydiId) {
        this.temizlikKaydiId = temizlikKaydiId;
    }

    public Oda getOda() {
        return oda;
    }

    public void setOda(Oda oda) {
        this.oda = oda;
    }

    public Personel getPersonel() {
        return personel;
    }

    public void setPersonel(Personel personel) {
        this.personel = personel;
    }

    public LocalDateTime getTarih() {
        return tarih;
    }

    public void setTarih(LocalDateTime tarih) {
        this.tarih = tarih;
    }

    public String getDurum() {
        return durum;
    }

    public void setDurum(String durum) {
        this.durum = durum;
    }
}
