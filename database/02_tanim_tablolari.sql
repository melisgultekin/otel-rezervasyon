USE OtelRezervasyon;
GO

CREATE TABLE Personel (
    PersonelID INT IDENTITY(1,1) NOT NULL,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    Gorev NVARCHAR(30) NOT NULL,
    IseGirisTarihi DATE NOT NULL,

    CONSTRAINT PK_Personel PRIMARY KEY (PersonelID),
    CONSTRAINT CK_Personel_Gorev CHECK (
        Gorev IN (N'Resepsiyon', N'Kat Gorevlisi', N'Yonetici')
    )
);
GO

CREATE TABLE EkHizmet (
    EkHizmetID INT IDENTITY(1,1) NOT NULL,
    HizmetAdi NVARCHAR(100) NOT NULL,
    BirimFiyat DECIMAL(10,2) NOT NULL,

    CONSTRAINT PK_EkHizmet PRIMARY KEY (EkHizmetID),
    CONSTRAINT UQ_EkHizmet_HizmetAdi UNIQUE (HizmetAdi),
    CONSTRAINT CK_EkHizmet_BirimFiyat CHECK (BirimFiyat >= 0)
);
GO
