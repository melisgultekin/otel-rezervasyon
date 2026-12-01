USE OtelRezervasyon;
GO

CREATE TABLE Oda (
    OdaID INT IDENTITY(1,1) NOT NULL,
    OdaNumarasi NVARCHAR(10) NOT NULL,
    Kat INT NOT NULL,
    OdaTipiID INT NOT NULL,
    Durum NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Oda_Durum DEFAULT (N'Bos'),

    CONSTRAINT PK_Oda PRIMARY KEY (OdaID),
    CONSTRAINT UQ_Oda_OdaNumarasi UNIQUE (OdaNumarasi),
    CONSTRAINT FK_Oda_OdaTipi
        FOREIGN KEY (OdaTipiID) REFERENCES OdaTipi(OdaTipiID),
    CONSTRAINT CK_Oda_Durum CHECK (
        Durum IN (N'Bos', N'Dolu', N'Temizlikte', N'Bakimda')
    )
);
GO

CREATE TABLE SezonFiyati (
    SezonFiyatiID INT IDENTITY(1,1) NOT NULL,
    OdaTipiID INT NOT NULL,
    BaslangicTarihi DATE NOT NULL,
    BitisTarihi DATE NOT NULL,
    GecelikFiyat DECIMAL(10,2) NOT NULL,

    CONSTRAINT PK_SezonFiyati PRIMARY KEY (SezonFiyatiID),
    CONSTRAINT FK_SezonFiyati_OdaTipi
        FOREIGN KEY (OdaTipiID) REFERENCES OdaTipi(OdaTipiID),
    CONSTRAINT CK_SezonFiyati_Tarih
        CHECK (BitisTarihi > BaslangicTarihi),
    CONSTRAINT CK_SezonFiyati_Fiyat
        CHECK (GecelikFiyat >= 0)
);
GO

CREATE TABLE Kullanici (
    KullaniciID INT IDENTITY(1,1) NOT NULL,
    Eposta NVARCHAR(254) NOT NULL,
    SifreHash NVARCHAR(255) NOT NULL,
    Rol NVARCHAR(20) NOT NULL,
    MisafirID INT NULL,
    PersonelID INT NULL,

    CONSTRAINT PK_Kullanici PRIMARY KEY (KullaniciID),
    CONSTRAINT UQ_Kullanici_Eposta UNIQUE (Eposta),
    CONSTRAINT FK_Kullanici_Misafir
        FOREIGN KEY (MisafirID) REFERENCES Misafir(MisafirID),
    CONSTRAINT FK_Kullanici_Personel
        FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID),
    CONSTRAINT CK_Kullanici_RolVeIliski CHECK (
        (Rol = N'Misafir'
            AND MisafirID IS NOT NULL
            AND PersonelID IS NULL)
        OR
        (Rol IN (N'Resepsiyon', N'Yonetici')
            AND MisafirID IS NULL
            AND PersonelID IS NOT NULL)
    )
);
GO

CREATE UNIQUE INDEX UX_Kullanici_MisafirID
    ON Kullanici(MisafirID)
    WHERE MisafirID IS NOT NULL;
GO

CREATE UNIQUE INDEX UX_Kullanici_PersonelID
    ON Kullanici(PersonelID)
    WHERE PersonelID IS NOT NULL;
GO

CREATE TABLE Rezervasyon (
    RezervasyonID INT IDENTITY(1,1) NOT NULL,
    MisafirID INT NOT NULL,
    OdaID INT NOT NULL,
    GirisTarihi DATE NOT NULL,
    CikisTarihi DATE NOT NULL,
    KisiSayisi INT NOT NULL,
    Durum NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Rezervasyon_Durum DEFAULT (N'Beklemede'),
    OlusturmaTarihi DATETIME2 NOT NULL
        CONSTRAINT DF_Rezervasyon_OlusturmaTarihi DEFAULT (SYSDATETIME()),

    CONSTRAINT PK_Rezervasyon PRIMARY KEY (RezervasyonID),
    CONSTRAINT FK_Rezervasyon_Misafir
        FOREIGN KEY (MisafirID) REFERENCES Misafir(MisafirID),
    CONSTRAINT FK_Rezervasyon_Oda
        FOREIGN KEY (OdaID) REFERENCES Oda(OdaID),
    CONSTRAINT CK_Rezervasyon_Tarih
        CHECK (CikisTarihi > GirisTarihi),
    CONSTRAINT CK_Rezervasyon_KisiSayisi
        CHECK (KisiSayisi > 0),
    CONSTRAINT CK_Rezervasyon_Durum CHECK (
        Durum IN (N'Beklemede', N'Onayli', N'Iptal', N'Tamamlandi')
    )
);
GO
