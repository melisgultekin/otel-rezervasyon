USE OtelRezervasyon;
GO

CREATE TABLE Konaklama (
    KonaklamaID INT IDENTITY(1,1) NOT NULL,
    RezervasyonID INT NOT NULL,
    GercekGiris DATETIME2 NULL,
    GercekCikis DATETIME2 NULL,
    PersonelID INT NULL,

    CONSTRAINT PK_Konaklama PRIMARY KEY (KonaklamaID),
    CONSTRAINT UQ_Konaklama_Rezervasyon UNIQUE (RezervasyonID),
    CONSTRAINT FK_Konaklama_Rezervasyon
        FOREIGN KEY (RezervasyonID) REFERENCES Rezervasyon(RezervasyonID),
    CONSTRAINT FK_Konaklama_Personel
        FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID),
    CONSTRAINT CK_Konaklama_GercekTarih CHECK (
        (GercekGiris IS NULL AND GercekCikis IS NULL)
        OR
        (GercekGiris IS NOT NULL
            AND (GercekCikis IS NULL OR GercekCikis >= GercekGiris))
    )
);
GO

CREATE TABLE KonaklamaHizmeti (
    KonaklamaHizmetID INT IDENTITY(1,1) NOT NULL,
    KonaklamaID INT NOT NULL,
    EkHizmetID INT NOT NULL,
    Adet INT NOT NULL,
    Tarih DATETIME2 NOT NULL
        CONSTRAINT DF_KonaklamaHizmeti_Tarih DEFAULT (SYSDATETIME()),

    CONSTRAINT PK_KonaklamaHizmeti PRIMARY KEY (KonaklamaHizmetID),
    CONSTRAINT FK_KonaklamaHizmeti_Konaklama
        FOREIGN KEY (KonaklamaID) REFERENCES Konaklama(KonaklamaID),
    CONSTRAINT FK_KonaklamaHizmeti_EkHizmet
        FOREIGN KEY (EkHizmetID) REFERENCES EkHizmet(EkHizmetID),
    CONSTRAINT CK_KonaklamaHizmeti_Adet CHECK (Adet > 0)
);
GO

CREATE TABLE Odeme (
    OdemeID INT IDENTITY(1,1) NOT NULL,
    KonaklamaID INT NOT NULL,
    Tutar DECIMAL(10,2) NOT NULL,
    OdemeTuru NVARCHAR(20) NOT NULL,
    Tarih DATETIME2 NOT NULL
        CONSTRAINT DF_Odeme_Tarih DEFAULT (SYSDATETIME()),

    CONSTRAINT PK_Odeme PRIMARY KEY (OdemeID),
    CONSTRAINT FK_Odeme_Konaklama
        FOREIGN KEY (KonaklamaID) REFERENCES Konaklama(KonaklamaID),
    CONSTRAINT CK_Odeme_Tutar CHECK (Tutar > 0),
    CONSTRAINT CK_Odeme_Turu CHECK (
        OdemeTuru IN (N'Nakit', N'Kart')
    )
);
GO

CREATE TABLE TemizlikKaydi (
    TemizlikKaydiID INT IDENTITY(1,1) NOT NULL,
    OdaID INT NOT NULL,
    PersonelID INT NOT NULL,
    Tarih DATETIME2 NOT NULL
        CONSTRAINT DF_TemizlikKaydi_Tarih DEFAULT (SYSDATETIME()),
    Durum NVARCHAR(30) NOT NULL,

    CONSTRAINT PK_TemizlikKaydi PRIMARY KEY (TemizlikKaydiID),
    CONSTRAINT FK_TemizlikKaydi_Oda
        FOREIGN KEY (OdaID) REFERENCES Oda(OdaID),
    CONSTRAINT FK_TemizlikKaydi_Personel
        FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID)
);
GO

CREATE TABLE IslemLog (
    IslemLogID INT IDENTITY(1,1) NOT NULL,
    TabloAdi NVARCHAR(100) NOT NULL,
    IslemTuru NVARCHAR(20) NOT NULL,
    KayitID INT NOT NULL,
    IslemTarihi DATETIME2 NOT NULL
        CONSTRAINT DF_IslemLog_IslemTarihi DEFAULT (SYSDATETIME()),
    Aciklama NVARCHAR(500) NULL,

    CONSTRAINT PK_IslemLog PRIMARY KEY (IslemLogID)
);
GO
