package com.otel.rezervasyon.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;
import org.hibernate.annotations.Immutable;

@Entity
@Immutable
@Table(name = "IslemLog")
public class IslemLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IslemLogID")
    private Integer islemLogId;

    @Column(name = "TabloAdi", nullable = false, length = 100)
    private String tabloAdi;

    @Column(name = "IslemTuru", nullable = false, length = 20)
    private String islemTuru;

    @Column(name = "KayitID", nullable = false)
    private Integer kayitId;

    @Column(name = "IslemTarihi", nullable = false)
    private LocalDateTime islemTarihi;

    @Column(name = "Aciklama", length = 500)
    private String aciklama;

    public Integer getIslemLogId() {
        return islemLogId;
    }

    public String getTabloAdi() {
        return tabloAdi;
    }

    public String getIslemTuru() {
        return islemTuru;
    }

    public Integer getKayitId() {
        return kayitId;
    }

    public LocalDateTime getIslemTarihi() {
        return islemTarihi;
    }

    public String getAciklama() {
        return aciklama;
    }
}
