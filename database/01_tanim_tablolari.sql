USE OtelRezervasyon;
GO

CREATE TABLE OdaTipi (
    OdaTipiID INT IDENTITY(1,1) NOT NULL,
    TipAdi NVARCHAR(50) NOT NULL,
    Kapasite INT NOT NULL,
    Aciklama NVARCHAR(300) NULL,
    TemelFiyat DECIMAL(10,2) NOT NULL,

    CONSTRAINT PK_OdaTipi PRIMARY KEY (OdaTipiID),
    CONSTRAINT UQ_OdaTipi_TipAdi UNIQUE (TipAdi),
    CONSTRAINT CK_OdaTipi_Kapasite CHECK (Kapasite > 0),
    CONSTRAINT CK_OdaTipi_TemelFiyat CHECK (TemelFiyat >= 0)
);
GO

CREATE TABLE Misafir (
    MisafirID INT IDENTITY(1,1) NOT NULL,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    TCKN_PasaportNo NVARCHAR(20) NOT NULL,
    Telefon NVARCHAR(20) NULL,
    Eposta NVARCHAR(254) NULL,
    DogumTarihi DATE NULL,

    CONSTRAINT PK_Misafir PRIMARY KEY (MisafirID),
    CONSTRAINT UQ_Misafir_TCKN_Pasaport UNIQUE (TCKN_PasaportNo)
);
GO
