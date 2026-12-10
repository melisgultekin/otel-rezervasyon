package com.otel.rezervasyon.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "Kullanici")
public class Kullanici {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "KullaniciID")
    private Integer kullaniciId;

    @Column(name = "Eposta", nullable = false,
            unique = true, length = 254)
    private String eposta;

    @Column(name = "SifreHash", nullable = false, length = 255)
    private String sifreHash;

    @Column(name = "Rol", nullable = false, length = 20)
    private String rol;

    @OneToOne
    @JoinColumn(name = "MisafirID")
    private Misafir misafir;

    @OneToOne
    @JoinColumn(name = "PersonelID")
    private Personel personel;

    public Integer getKullaniciId() {
        return kullaniciId;
    }

    public void setKullaniciId(Integer kullaniciId) {
        this.kullaniciId = kullaniciId;
    }

    public String getEposta() {
        return eposta;
    }

    public void setEposta(String eposta) {
        this.eposta = eposta;
    }

    public String getSifreHash() {
        return sifreHash;
    }

    public void setSifreHash(String sifreHash) {
        this.sifreHash = sifreHash;
    }

    public String getRol() {
        return rol;
    }

    public void setRol(String rol) {
        this.rol = rol;
    }

    public Misafir getMisafir() {
        return misafir;
    }

    public void setMisafir(Misafir misafir) {
        this.misafir = misafir;
    }

    public Personel getPersonel() {
        return personel;
    }

    public void setPersonel(Personel personel) {
        this.personel = personel;
    }
}
