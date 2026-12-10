package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "Konaklama")
public class Konaklama {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "KonaklamaID")
    private Integer konaklamaId;

    @OneToOne(optional = false)
    @JoinColumn(name = "RezervasyonID",
            nullable = false, unique = true)
    private Rezervasyon rezervasyon;

    @Column(name = "GercekGiris")
    private LocalDateTime gercekGiris;

    @Column(name = "GercekCikis")
    private LocalDateTime gercekCikis;

    @ManyToOne
    @JoinColumn(name = "PersonelID")
    private Personel personel;

    public Integer getKonaklamaId() {
        return konaklamaId;
    }

    public void setKonaklamaId(Integer konaklamaId) {
        this.konaklamaId = konaklamaId;
    }

    public Rezervasyon getRezervasyon() {
        return rezervasyon;
    }

    public void setRezervasyon(Rezervasyon rezervasyon) {
        this.rezervasyon = rezervasyon;
    }

    public LocalDateTime getGercekGiris() {
        return gercekGiris;
    }

    public void setGercekGiris(LocalDateTime gercekGiris) {
        this.gercekGiris = gercekGiris;
    }

    public LocalDateTime getGercekCikis() {
        return gercekCikis;
    }

    public void setGercekCikis(LocalDateTime gercekCikis) {
        this.gercekCikis = gercekCikis;
    }

    public Personel getPersonel() {
        return personel;
    }

    public void setPersonel(Personel personel) {
        this.personel = personel;
    }
}
