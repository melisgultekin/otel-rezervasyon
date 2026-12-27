-- Otel Rezervasyon ve Konaklama Yönetim Sistemi
-- Toplu kurulum betiği: mevcut 17 SQL kurulum dosyasının birleşimidir.
-- =====================================================
-- schema.sql
-- =====================================================
IF DB_ID(N'OtelRezervasyon') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE OtelRezervasyon');
END
GO

USE OtelRezervasyon;
GO

-- =====================================================
-- 01_tanim_tablolari.sql
-- =====================================================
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

-- =====================================================
-- 02_tanim_tablolari.sql
-- =====================================================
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

-- =====================================================
-- 03_oda_rezervasyon.sql
-- =====================================================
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

-- =====================================================
-- 04_konaklama_tablolari.sql
-- =====================================================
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

-- =====================================================
-- 05_temel_test_verileri.sql
-- =====================================================
USE OtelRezervasyon;
GO

IF EXISTS (SELECT 1 FROM OdaTipi) OR EXISTS (SELECT 1 FROM Oda) OR EXISTS (SELECT 1 FROM SezonFiyati) OR EXISTS (SELECT 1 FROM Misafir)
BEGIN
    THROW 50001, 'Bu seed dosyasi mevcut kayitlar varken calistirilamaz. Tekrar veri eklemeyin.', 1;
END;
GO

INSERT INTO OdaTipi (TipAdi, Kapasite, Aciklama, TemelFiyat)
VALUES
(N'Standart', 2, N'İki kişilik standart oda', 1800.00),
(N'Deluxe', 2, N'Daha geniş ve konforlu oda', 2600.00),
(N'Suit', 4, N'Oturma alanlı suit oda', 4200.00),
(N'Aile', 4, N'Aile konaklamasına uygun oda', 3200.00),
(N'Tek Kisilik', 1, N'Tek misafir için oda', 1400.00);
GO

INSERT INTO Oda (OdaNumarasi, Kat, OdaTipiID, Durum)
VALUES
(N'101',1,1,N'Bos'), (N'102',1,1,N'Bos'), (N'103',1,5,N'Bos'), (N'104',1,2,N'Bos'), (N'105',1,2,N'Bos'),
(N'201',2,1,N'Bos'), (N'202',2,1,N'Bos'), (N'203',2,2,N'Bos'), (N'204',2,4,N'Bos'), (N'205',2,4,N'Bos'),
(N'301',3,2,N'Bos'), (N'302',3,2,N'Bos'), (N'303',3,3,N'Bos'), (N'304',3,3,N'Bos'), (N'305',3,4,N'Bos'),
(N'401',4,1,N'Bos'), (N'402',4,5,N'Bos'), (N'403',4,2,N'Bos'), (N'404',4,3,N'Bos'), (N'405',4,4,N'Bos');
GO

-- 2026 ve 2027 için 2025'in örnek sezon fiyatlarını kullan
INSERT INTO SezonFiyati
    (OdaTipiID, BaslangicTarihi, BitisTarihi, GecelikFiyat)
SELECT s.OdaTipiID,
       DATEADD(YEAR, yil.n, s.BaslangicTarihi),
       DATEADD(YEAR, yil.n, s.BitisTarihi),
       s.GecelikFiyat
FROM SezonFiyati s
CROSS JOIN (VALUES (1), (2)) AS yil(n)
WHERE s.BaslangicTarihi >= '20250101'
  AND s.BitisTarihi <= '20260101';
GO
INSERT INTO SezonFiyati (OdaTipiID, BaslangicTarihi, BitisTarihi, GecelikFiyat)
VALUES
(1,'2025-01-01','2025-04-01',1600),(1,'2025-04-01','2025-09-01',2100),(1,'2025-09-01','2026-01-01',1800),
(2,'2025-01-01','2025-04-01',2300),(2,'2025-04-01','2025-09-01',3000),(2,'2025-09-01','2026-01-01',2600),
(3,'2025-01-01','2025-04-01',3800),(3,'2025-04-01','2025-09-01',4800),(3,'2025-09-01','2026-01-01',4200),
(4,'2025-01-01','2025-04-01',2800),(4,'2025-04-01','2025-09-01',3600),(4,'2025-09-01','2026-01-01',3200),
(5,'2025-01-01','2025-04-01',1200),(5,'2025-04-01','2025-09-01',1600),(5,'2025-09-01','2026-01-01',1400);
GO

INSERT INTO Misafir (Ad, Soyad, TCKN_PasaportNo, Telefon, Eposta, DogumTarihi)
VALUES
(N'Ada',N'Yılmaz',N'90000000001',N'05000000001',N'ada.yilmaz@example.com','1995-02-14'),
(N'Ahmet',N'Kaya',N'90000000002',N'05000000002',N'ahmet.kaya@example.com','1990-06-23'),
(N'Ayşe',N'Demir',N'90000000003',N'05000000003',N'ayse.demir@example.com','1998-11-05'),
(N'Barış',N'Çelik',N'90000000004',N'05000000004',N'baris.celik@example.com','1988-04-17'),
(N'Buse',N'Şahin',N'90000000005',N'05000000005',N'buse.sahin@example.com','2000-08-29'),
(N'Cem',N'Arslan',N'90000000006',N'05000000006',N'cem.arslan@example.com','1993-01-11'),
(N'Deniz',N'Öztürk',N'90000000007',N'05000000007',N'deniz.ozturk@example.com','1997-07-08'),
(N'Ece',N'Kılıç',N'90000000008',N'05000000008',N'ece.kilic@example.com','1999-03-21'),
(N'Emre',N'Koç',N'90000000009',N'05000000009',N'emre.koc@example.com','1991-12-02'),
(N'Esra',N'Aydın',N'90000000010',N'05000000010',N'esra.aydin@example.com','1996-05-30'),
(N'Fatma',N'Yıldız',N'90000000011',N'05000000011',N'fatma.yildiz@example.com','1989-09-16'),
(N'Gökhan',N'Aksoy',N'90000000012',N'05000000012',N'gokhan.aksoy@example.com','1994-10-04'),
(N'Hakan',N'Polat',N'90000000013',N'05000000013',N'hakan.polat@example.com','1987-02-27'),
(N'İrem',N'Kurt',N'90000000014',N'05000000014',N'irem.kurt@example.com','2001-01-19'),
(N'Kerem',N'Bulut',N'90000000015',N'05000000015',N'kerem.bulut@example.com','1992-08-12'),
(N'Merve',N'Güneş',N'90000000016',N'05000000016',N'merve.gunes@example.com','1998-12-24'),
(N'Murat',N'Yalçın',N'90000000017',N'05000000017',N'murat.yalcin@example.com','1986-03-15'),
(N'Naz',N'Erdoğan',N'90000000018',N'05000000018',N'naz.erdogan@example.com','2000-10-09'),
(N'Oğuz',N'Kara',N'90000000019',N'05000000019',N'oguz.kara@example.com','1995-06-01'),
(N'Pelin',N'Çetin',N'90000000020',N'05000000020',N'pelin.cetin@example.com','1997-04-22'),
(N'Selin',N'Kaplan',N'90000000021',N'05000000021',N'selin.kaplan@example.com','1999-09-13'),
(N'Tuna',N'Özdemir',N'90000000022',N'05000000022',N'tuna.ozdemir@example.com','1993-11-28'),
(N'Veda',N'Avcı',N'90000000023',N'05000000023',N'veda.avci@example.com','1996-02-07'),
(N'Yasemin',N'Ünal',N'90000000024',N'05000000024',N'yasemin.unal@example.com','1991-05-18'),
(N'Zeynep',N'Aslan',N'90000000025',N'05000000025',N'zeynep.aslan@example.com','2002-07-26');
GO

IF EXISTS (SELECT 1 FROM Personel) OR EXISTS (SELECT 1 FROM EkHizmet) OR EXISTS (SELECT 1 FROM Misafir WHERE MisafirID > 25) OR EXISTS (SELECT 1 FROM Kullanici) OR EXISTS (SELECT 1 FROM TemizlikKaydi)
BEGIN
    THROW 50002, 'seed dosyasi mevcut kayitlar varken calistirilamaz. Tekrar veri eklemeyin.', 1;
END;
GO

INSERT INTO Personel (Ad, Soyad, Gorev, IseGirisTarihi)
VALUES
(N'Elif',N'Özkan',N'Resepsiyon','2022-03-01'),
(N'Mehmet',N'Yavuz',N'Resepsiyon','2021-07-15'),
(N'Can',N'Kara',N'Kat Gorevlisi','2023-02-10'),
(N'Derya',N'Akın',N'Kat Gorevlisi','2022-11-05'),
(N'Onur',N'Şimşek',N'Yonetici','2020-01-20');
GO

INSERT INTO EkHizmet (HizmetAdi, BirimFiyat)
VALUES
(N'Kahvaltı',350),(N'Spa',900),(N'Oda Servisi',250),(N'Otopark',150),(N'Mini Bar',300),(N'Ekstra Yatak',600);
GO

INSERT INTO Misafir (Ad, Soyad, TCKN_PasaportNo, Telefon, Eposta, DogumTarihi)
VALUES
(N'Aslı',N'Güler',N'90000000026',N'05000000026',N'asli.guler@example.com','1994-03-03'),
(N'Berk',N'Kılıç',N'90000000027',N'05000000027',N'berk.kilic@example.com','1992-05-05'),
(N'Burcu',N'Öz',N'90000000028',N'05000000028',N'burcu.oz@example.com','1997-06-06'),
(N'Çağla',N'Er',N'90000000029',N'05000000029',N'cagla.er@example.com','1998-07-07'),
(N'Fırat',N'Köse',N'90000000030',N'05000000030',N'firat.kose@example.com','1990-08-08'),
(N'Gizem',N'Bulut',N'90000000031',N'05000000031',N'gizem.bulut@example.com','1995-09-09'),
(N'Kaan',N'Üstün',N'90000000032',N'05000000032',N'kaan.ustun@example.com','1993-10-10'),
(N'Leyla',N'Çakır',N'90000000033',N'05000000033',N'leyla.cakir@example.com','1996-11-11'),
(N'Ömer',N'Kılıç',N'90000000034',N'05000000034',N'omer.kilic@example.com','1989-12-12'),
(N'Sude',N'Yılmaz',N'90000000035',N'05000000035',N'sude.yilmaz@example.com','2001-01-13'),
(N'Tolga',N'Karaca',N'90000000036',N'05000000036',N'tolga.karaca@example.com','1991-02-14'),
(N'Yusuf',N'Çalışkan',N'90000000037',N'05000000037',N'yusuf.caliskan@example.com','1994-03-15'),
(N'Zehra',N'Baş',N'90000000038',N'05000000038',N'zehra.bas@example.com','1999-04-16'),
(N'İlker',N'Korkmaz',N'90000000039',N'05000000039',N'ilker.korkmaz@example.com','1988-05-17'),
(N'Pınar',N'Yıldırım',N'90000000040',N'05000000040',N'pinar.yildirim@example.com','1997-06-18'),
(N'Rana',N'Şen',N'90000000041',N'05000000041',N'rana.sen@example.com','2000-07-19'),
(N'Samet',N'Özcan',N'90000000042',N'05000000042',N'samet.ozcan@example.com','1992-08-20'),
(N'Tuğçe',N'Aktaş',N'90000000043',N'05000000043',N'tugce.aktas@example.com','1995-09-21'),
(N'Veli',N'Çevik',N'90000000044',N'05000000044',N'veli.cevik@example.com','1987-10-22'),
(N'Yelda',N'Keskin',N'90000000045',N'05000000045',N'yelda.keskin@example.com','1998-11-23'),
(N'Ahsen',N'Kurtuluş',N'90000000046',N'05000000046',N'ahsen.kurtulus@example.com','1996-12-24'),
(N'Bora',N'Yaman',N'90000000047',N'05000000047',N'bora.yaman@example.com','1993-01-25'),
(N'Funda',N'Yalın',N'90000000048',N'05000000048',N'funda.yalin@example.com','1990-02-26'),
(N'Koray',N'Güven',N'90000000049',N'05000000049',N'koray.guven@example.com','1994-03-27'),
(N'Nil',N'Poyraz',N'90000000050',N'05000000050',N'nil.poyraz@example.com','2001-04-28');
GO

INSERT INTO Kullanici (Eposta, SifreHash, Rol, MisafirID, PersonelID)
SELECT Eposta, N'DEMO_HASH_DEGISTIR', N'Misafir', MisafirID, NULL
FROM Misafir;
GO

INSERT INTO Kullanici (Eposta, SifreHash, Rol, MisafirID, PersonelID)
SELECT
    CONCAT(LOWER(Ad), N'.', LOWER(Soyad), N'@otel.local'),
    N'DEMO_HASH_DEGISTIR',
    Gorev,
    NULL,
    PersonelID
FROM Personel
WHERE Gorev IN (N'Resepsiyon', N'Yonetici');
GO

INSERT INTO TemizlikKaydi (OdaID, PersonelID, Tarih, Durum)
SELECT OdaID, CASE WHEN OdaID % 2 = 0 THEN 3 ELSE 4 END,
       DATEADD(day, -OdaID, SYSDATETIME()), N'Tamamlandi'
FROM Oda;
GO

-- =====================================================
-- 06_rezervasyon_ve_odeme_verileri.sql
-- =====================================================
USE OtelRezervasyon;
GO

IF EXISTS (SELECT 1 FROM Rezervasyon WHERE OdaID BETWEEN 1 AND 10)
BEGIN
    THROW 50003, 'Rezervasyonlari zaten mevcut. Bu dosyayi tekrar calistirmayin.', 1;
END;
GO

;WITH N AS
(
    SELECT TOP (100) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, KisiSayisi, Durum)
SELECT
    1 + ((n - 1) % 25),
    1 + ((n - 1) % 10),
    DATEADD(day, ((n - 1) / 10) * 5 + ((n - 1) % 10), CONVERT(date,'2025-01-01')),
    DATEADD(day, ((n - 1) / 10) * 5 + ((n - 1) % 10) + 2, CONVERT(date,'2025-01-01')),
    CASE WHEN n % 4 = 0 THEN 3 ELSE 2 END,
    N'Tamamlandi'
FROM N;
GO

INSERT INTO Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, KisiSayisi, Durum)
VALUES (1, 1, CONVERT(date, GETDATE()), DATEADD(day, 1, CONVERT(date, GETDATE())), 2, N'Onayli');
GO

INSERT INTO Konaklama (RezervasyonID, GercekGiris, GercekCikis, PersonelID)
SELECT R.RezervasyonID,
       DATEADD(hour, 14, CONVERT(datetime2, R.GirisTarihi)),
       DATEADD(hour, 11, CONVERT(datetime2, R.CikisTarihi)),
       1 + (R.RezervasyonID % 5)
FROM Rezervasyon R
WHERE R.OdaID BETWEEN 1 AND 10
  AND R.GirisTarihi >= '2025-01-01'
  AND R.Durum = N'Tamamlandi'
  AND NOT EXISTS (SELECT 1 FROM Konaklama K WHERE K.RezervasyonID = R.RezervasyonID);
GO

INSERT INTO KonaklamaHizmeti (KonaklamaID, EkHizmetID, Adet, Tarih)
SELECT K.KonaklamaID, 1 + (K.KonaklamaID % 6), 1, K.GercekGiris
FROM Konaklama K
JOIN Rezervasyon R ON R.RezervasyonID = K.RezervasyonID
WHERE R.OdaID BETWEEN 1 AND 10
  AND R.Durum = N'Tamamlandi'
  AND K.KonaklamaID % 4 = 0
  AND NOT EXISTS (SELECT 1 FROM KonaklamaHizmeti KH WHERE KH.KonaklamaID = K.KonaklamaID);
GO

INSERT INTO Odeme (KonaklamaID, Tutar, OdemeTuru, Tarih)
SELECT K.KonaklamaID,
       CAST(2 * OT.TemelFiyat AS DECIMAL(10,2)),
       CASE WHEN K.KonaklamaID % 2 = 0 THEN N'Kart' ELSE N'Nakit' END,
       K.GercekCikis
FROM Konaklama K
JOIN Rezervasyon R ON R.RezervasyonID = K.RezervasyonID
JOIN Oda O ON O.OdaID = R.OdaID
JOIN OdaTipi OT ON OT.OdaTipiID = O.OdaTipiID
WHERE R.OdaID BETWEEN 1 AND 10
  AND R.GirisTarihi >= '2025-01-01'
  AND R.Durum = N'Tamamlandi'
  AND NOT EXISTS (SELECT 1 FROM Odeme P WHERE P.KonaklamaID = K.KonaklamaID);
GO

IF EXISTS (SELECT 1 FROM Rezervasyon WHERE OdaID BETWEEN 11 AND 20)
BEGIN
    THROW 50003, 'Rezervasyonlari zaten mevcut. Bu dosyayi tekrar calistirmayin.', 1;
END;
GO

;WITH N AS
(
    SELECT TOP (100) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, KisiSayisi, Durum)
SELECT
    26 + ((n - 1) % 25),
    11 + ((n - 1) % 10),
    DATEADD(day, ((n - 1) / 10) * 5 + ((n - 1) % 10), CONVERT(date,'2025-01-01')),
    DATEADD(day, ((n - 1) / 10) * 5 + ((n - 1) % 10) + 2, CONVERT(date,'2025-01-01')),
    CASE WHEN n % 4 = 0 THEN 3 ELSE 2 END,
    N'Tamamlandi'
FROM N;
GO

INSERT INTO Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, KisiSayisi, Durum)
VALUES (26, 11, DATEADD(day, -1, CONVERT(date, GETDATE())), CONVERT(date, GETDATE()), 2, N'Onayli');
GO

INSERT INTO Konaklama (RezervasyonID, GercekGiris, GercekCikis, PersonelID)
SELECT R.RezervasyonID,
       DATEADD(hour, 14, CONVERT(datetime2, R.GirisTarihi)),
       DATEADD(hour, 11, CONVERT(datetime2, R.CikisTarihi)),
       1 + (R.RezervasyonID % 5)
FROM Rezervasyon R
WHERE R.OdaID BETWEEN 11 AND 20
  AND R.GirisTarihi >= '2025-01-01'
  AND R.Durum = N'Tamamlandi'
  AND NOT EXISTS (SELECT 1 FROM Konaklama K WHERE K.RezervasyonID = R.RezervasyonID);
GO

INSERT INTO KonaklamaHizmeti (KonaklamaID, EkHizmetID, Adet, Tarih)
SELECT K.KonaklamaID, 1 + (K.KonaklamaID % 6), 1, K.GercekGiris
FROM Konaklama K
JOIN Rezervasyon R ON R.RezervasyonID = K.RezervasyonID
WHERE R.OdaID BETWEEN 11 AND 20
  AND R.Durum = N'Tamamlandi'
  AND K.KonaklamaID % 4 = 0
  AND NOT EXISTS (SELECT 1 FROM KonaklamaHizmeti KH WHERE KH.KonaklamaID = K.KonaklamaID);
GO

INSERT INTO Odeme (KonaklamaID, Tutar, OdemeTuru, Tarih)
SELECT K.KonaklamaID,
       CAST(2 * OT.TemelFiyat AS DECIMAL(10,2)),
       CASE WHEN K.KonaklamaID % 2 = 0 THEN N'Kart' ELSE N'Nakit' END,
       K.GercekCikis
FROM Konaklama K
JOIN Rezervasyon R ON R.RezervasyonID = K.RezervasyonID
JOIN Oda O ON O.OdaID = R.OdaID
JOIN OdaTipi OT ON OT.OdaTipiID = O.OdaTipiID
WHERE R.OdaID BETWEEN 11 AND 20
  AND R.GirisTarihi >= '2025-01-01'
  AND R.Durum = N'Tamamlandi'
  AND NOT EXISTS (SELECT 1 FROM Odeme P WHERE P.KonaklamaID = K.KonaklamaID);
GO

;WITH OdaUcretleri AS
(
    SELECT K.KonaklamaID,
        SUM(
            DATEDIFF(day,
                CASE
                    WHEN R.GirisTarihi > S.BaslangicTarihi
                    THEN R.GirisTarihi
                    ELSE S.BaslangicTarihi
                END,
                CASE
                    WHEN R.CikisTarihi < S.BitisTarihi
                    THEN R.CikisTarihi
                    ELSE S.BitisTarihi
                END
            ) * S.GecelikFiyat
        ) AS OdaTutari
    FROM Konaklama K
    JOIN Rezervasyon R
        ON R.RezervasyonID = K.RezervasyonID
    JOIN Oda O ON O.OdaID = R.OdaID
    JOIN SezonFiyati S
        ON S.OdaTipiID = O.OdaTipiID
        AND S.BaslangicTarihi < R.CikisTarihi
        AND S.BitisTarihi > R.GirisTarihi
    WHERE R.Durum = N'Tamamlandi'
      AND R.GirisTarihi >= '2025-01-01'
      AND R.CikisTarihi <= '2026-01-01'
    GROUP BY K.KonaklamaID
),
HizmetUcretleri AS
(
    SELECT KH.KonaklamaID,
        SUM(KH.Adet * EH.BirimFiyat) AS EkHizmetTutari
    FROM KonaklamaHizmeti KH
    JOIN EkHizmet EH
        ON EH.EkHizmetID = KH.EkHizmetID
    GROUP BY KH.KonaklamaID
)
UPDATE P
SET P.Tutar = O.OdaTutari
    + ISNULL(H.EkHizmetTutari, 0)
FROM Odeme P
JOIN OdaUcretleri O
    ON O.KonaklamaID = P.KonaklamaID
LEFT JOIN HizmetUcretleri H
    ON H.KonaklamaID = P.KonaklamaID
WHERE P.Tutar <> O.OdaTutari
    + ISNULL(H.EkHizmetTutari, 0)
AND (
    SELECT COUNT(*)
    FROM Odeme P2
    WHERE P2.KonaklamaID = P.KonaklamaID
) = 1;
GO

UPDATE R
SET R.KisiSayisi = OT.Kapasite
FROM Rezervasyon R
JOIN Oda O ON R.OdaID = O.OdaID
JOIN OdaTipi OT ON O.OdaTipiID = OT.OdaTipiID
WHERE R.KisiSayisi > OT.Kapasite;
GO

-- =====================================================
-- 08_views.sql
-- =====================================================
USE OtelRezervasyon;
GO

CREATE OR ALTER VIEW vw_BugunGirisCikis
AS
SELECT R.RezervasyonID, M.Ad, M.Soyad, M.Telefon,
       O.OdaNumarasi, R.GirisTarihi, R.CikisTarihi, R.Durum,
       CASE
           WHEN R.GirisTarihi = CONVERT(date, GETDATE()) THEN N'Bugün Giriş'
           WHEN R.CikisTarihi = CONVERT(date, GETDATE()) THEN N'Bugün Çıkış'
       END AS Islem
FROM Rezervasyon R
JOIN Misafir M ON M.MisafirID = R.MisafirID
JOIN Oda O ON O.OdaID = R.OdaID
WHERE (
    R.GirisTarihi = CONVERT(date, GETDATE())
    OR R.CikisTarihi = CONVERT(date, GETDATE())
)
AND R.Durum <> N'Iptal';
GO

CREATE OR ALTER VIEW vw_OdaDurumSonTemizlik
AS
SELECT O.OdaID, O.OdaNumarasi, O.Kat, O.Durum,
       OT.TipAdi,
       TK.SonTemizlikTarihi
FROM Oda O
JOIN OdaTipi OT ON OT.OdaTipiID = O.OdaTipiID
OUTER APPLY
(
    SELECT MAX(Tarih) AS SonTemizlikTarihi
    FROM TemizlikKaydi
    WHERE TemizlikKaydi.OdaID = O.OdaID
) TK;
GO

SELECT * FROM vw_BugunGirisCikis;
SELECT * FROM vw_OdaDurumSonTemizlik ORDER BY Kat, OdaNumarasi;
GO

-- =====================================================
-- 09_trigger_rezervasyon.sql
-- =====================================================
USE OtelRezervasyon;
GO
 DROP TRIGGER IF EXISTS dbo.trg_Rezervasyon_CakismaKontrol;
GO

CREATE OR ALTER TRIGGER TR_Rezervasyon_Cakisma
ON dbo.Rezervasyon
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN dbo.Rezervasyon r
            WITH (UPDLOCK, HOLDLOCK)
            ON i.OdaID = r.OdaID
            AND i.RezervasyonID <> r.RezervasyonID
            AND i.GirisTarihi < r.CikisTarihi
            AND i.CikisTarihi > r.GirisTarihi
        WHERE i.Durum <> N'Iptal'
          AND r.Durum <> N'Iptal'
    )
    BEGIN
        THROW 50001,
        N'Bu oda belirtilen tarihlerde zaten rezerve edilmis.',
        1;
    END
END;
GO
USE OtelRezervasyon;
GO

CREATE OR ALTER TRIGGER dbo.TR_SezonFiyati_Cakisma
ON dbo.SezonFiyati
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.SezonFiyati s WITH (UPDLOCK, HOLDLOCK)
          ON i.OdaTipiID = s.OdaTipiID
         AND i.SezonFiyatiID <> s.SezonFiyatiID
         AND i.BaslangicTarihi < s.BitisTarihi
         AND i.BitisTarihi > s.BaslangicTarihi
    )
    BEGIN
        THROW 55001, N'Bu oda tipinde sezon tarihleri çakışıyor.', 1;
    END
END;
GO

-- =====================================================
-- 10_trigger_konaklama_oda_durum.sql
-- =====================================================
USE OtelRezervasyon;
GO

CREATE OR ALTER TRIGGER TR_Konaklama_OdaDurum
ON dbo.Konaklama
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH EtkilenenOdalar AS
    (
        SELECT DISTINCT r.OdaID
        FROM inserted i
        INNER JOIN dbo.Rezervasyon r
            ON i.RezervasyonID = r.RezervasyonID

        UNION

        SELECT DISTINCT r.OdaID
        FROM deleted d
        INNER JOIN dbo.Rezervasyon r
            ON d.RezervasyonID = r.RezervasyonID
    )
    UPDATE o
    SET Durum =
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM dbo.Konaklama k
                INNER JOIN dbo.Rezervasyon r
                    ON k.RezervasyonID = r.RezervasyonID
                WHERE r.OdaID = o.OdaID
                  AND k.GercekGiris IS NOT NULL
                  AND k.GercekCikis IS NULL
            )
            THEN N'Dolu'

            WHEN EXISTS (
                SELECT 1
                FROM inserted i
                INNER JOIN dbo.Rezervasyon r
                    ON i.RezervasyonID = r.RezervasyonID
                LEFT JOIN deleted d
                    ON i.KonaklamaID = d.KonaklamaID
                WHERE r.OdaID = o.OdaID
                  AND i.GercekCikis IS NOT NULL
                  AND (
                      d.KonaklamaID IS NULL
                      OR d.GercekCikis IS NULL
                  )
            )
            THEN N'Temizlikte'

            ELSE o.Durum
        END
    FROM dbo.Oda o
    INNER JOIN EtkilenenOdalar e
        ON o.OdaID = e.OdaID;
END;
GO

-- =====================================================
-- 11_trigger_rezervasyon_log.sql
-- =====================================================
USE OtelRezervasyon;
GO

CREATE OR ALTER TRIGGER TR_Rezervasyon_Log
ON dbo.Rezervasyon
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.IslemLog
    (
        TabloAdi,
        IslemTuru,
        KayitID,
        Aciklama
    )
    SELECT
        N'Rezervasyon',

        CASE
            WHEN d.RezervasyonID IS NULL THEN N'INSERT'
            WHEN i.RezervasyonID IS NULL THEN N'DELETE'
            ELSE N'UPDATE'
        END,

        COALESCE(i.RezervasyonID, d.RezervasyonID),

        CASE
            WHEN d.RezervasyonID IS NULL THEN
                CONCAT(
                    N'Yeni rezervasyon eklendi. OdaID: ',
                    i.OdaID,
                    N', MisafirID: ',
                    i.MisafirID
                )

            WHEN i.RezervasyonID IS NULL THEN
                CONCAT(
                    N'Rezervasyon silindi. Eski OdaID: ',
                    d.OdaID,
                    N', Eski MisafirID: ',
                    d.MisafirID
                )

            ELSE
                CONCAT(
                    N'Rezervasyon güncellendi. Eski OdaID: ',
                    d.OdaID,
                    N', Yeni OdaID: ',
                    i.OdaID,
                    N', Eski Durum: ',
                    d.Durum,
                    N', Yeni Durum: ',
                    i.Durum
                )
        END

    FROM inserted i
    FULL OUTER JOIN deleted d
        ON i.RezervasyonID = d.RezervasyonID;
END;
GO

-- =====================================================
-- 12_trigger_odeme_log.sql
-- =====================================================
USE OtelRezervasyon;
GO

CREATE OR ALTER TRIGGER TR_Odeme_Log
ON dbo.Odeme
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.IslemLog
    (
        TabloAdi,
        IslemTuru,
        KayitID,
        Aciklama
    )
    SELECT
        N'Odeme',

        CASE
            WHEN d.OdemeID IS NULL THEN N'INSERT'
            WHEN i.OdemeID IS NULL THEN N'DELETE'
            ELSE N'UPDATE'
        END,

        COALESCE(i.OdemeID, d.OdemeID),

        CASE
            WHEN d.OdemeID IS NULL THEN
                CONCAT(
                    N'Yeni ödeme eklendi. KonaklamaID: ',
                    i.KonaklamaID,
                    N', Tutar: ',
                    i.Tutar
                )

            WHEN i.OdemeID IS NULL THEN
                CONCAT(
                    N'Ödeme silindi. Eski KonaklamaID: ',
                    d.KonaklamaID,
                    N', Eski Tutar: ',
                    d.Tutar
                )

            ELSE
                CONCAT(
                    N'Ödeme güncellendi. Eski Tutar: ',
                    d.Tutar,
                    N', Yeni Tutar: ',
                    i.Tutar,
                    N', Eski Tür: ',
                    d.OdemeTuru,
                    N', Yeni Tür: ',
                    i.OdemeTuru
                )
        END

    FROM inserted i
    FULL OUTER JOIN deleted d
        ON i.OdemeID = d.OdemeID;
END;
GO

-- =====================================================
-- 16_procedure_bos_odalar.sql
-- =====================================================
USE OtelRezervasyon;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BosOdalar
    @GirisTarihi DATE,
    @CikisTarihi DATE,
    @OdaTipiID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @GirisTarihi IS NULL
       OR @CikisTarihi IS NULL
       OR @CikisTarihi <= @GirisTarihi
    BEGIN
        THROW 51001, N'Gecersiz tarih araligi.', 1;
    END;

    SELECT
        O.OdaID,
        O.OdaNumarasi,
        O.Kat,
        OT.TipAdi,
        OT.Kapasite,
        OT.Aciklama,
        OT.TemelFiyat
    FROM Oda O
    JOIN OdaTipi OT
        ON OT.OdaTipiID = O.OdaTipiID
    WHERE O.OdaTipiID = @OdaTipiID
      AND O.Durum <> N'Bakimda'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Rezervasyon R
          WHERE R.OdaID = O.OdaID
            AND R.Durum <> N'Iptal'
            AND R.GirisTarihi < @CikisTarihi
            AND R.CikisTarihi > @GirisTarihi
      )
    ORDER BY O.OdaNumarasi;
END;
GO

-- =====================================================
-- 17_procedure_toplam_tutar.sql
-- =====================================================
USE OtelRezervasyon;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ToplamTutar
    @KonaklamaID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @GirisTarihi DATE;
    DECLARE @CikisTarihi DATE;
    DECLARE @OdaTipiID INT;
    DECLARE @OdaTutari DECIMAL(18,2) = 0;
    DECLARE @EkHizmetTutari DECIMAL(18,2) = 0;
    DECLARE @GecelikFiyat DECIMAL(18,2);
    DECLARE @Tarih DATE;
    DECLARE @FiyatSayisi INT;

    SELECT
        @GirisTarihi = R.GirisTarihi,
        @CikisTarihi = R.CikisTarihi,
        @OdaTipiID = O.OdaTipiID
    FROM Konaklama K
    JOIN Rezervasyon R
        ON R.RezervasyonID = K.RezervasyonID
    JOIN Oda O
        ON O.OdaID = R.OdaID
    WHERE K.KonaklamaID = @KonaklamaID;

    IF @GirisTarihi IS NULL
        THROW 51002, N'Konaklama bulunamadi.', 1;

    SET @Tarih = @GirisTarihi;

    WHILE @Tarih < @CikisTarihi
    BEGIN
        SELECT
            @FiyatSayisi = COUNT(*),
            @GecelikFiyat = MAX(GecelikFiyat)
        FROM SezonFiyati
        WHERE OdaTipiID = @OdaTipiID
          AND @Tarih >= BaslangicTarihi
          AND @Tarih < BitisTarihi;

        IF @FiyatSayisi <> 1
            THROW 51003, N'Sezon fiyati eksik veya cakismali.', 1;

        SET @OdaTutari =
            @OdaTutari + @GecelikFiyat;

        SET @Tarih = DATEADD(DAY, 1, @Tarih);
    END;

    SELECT @EkHizmetTutari =
        ISNULL(SUM(KH.Adet * EH.BirimFiyat), 0)
    FROM KonaklamaHizmeti KH
    JOIN EkHizmet EH
        ON EH.EkHizmetID = KH.EkHizmetID
    WHERE KH.KonaklamaID = @KonaklamaID;

    SELECT
        @KonaklamaID AS KonaklamaID,
        DATEDIFF(DAY, @GirisTarihi,
            @CikisTarihi) AS GeceSayisi,
        @OdaTutari AS OdaTutari,
        @EkHizmetTutari AS EkHizmetTutari,
        @OdaTutari + @EkHizmetTutari AS ToplamTutar;
END;
GO

-- =====================================================
-- 18_procedure_aylik_rapor.sql
-- =====================================================
USE OtelRezervasyon;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AylikRapor
    @Yil INT,
    @Ay INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Ay IS NULL OR @Ay NOT BETWEEN 1 AND 12
       OR @Yil IS NULL OR @Yil NOT BETWEEN 1 AND 9998
        THROW 51004, N'Gecersiz yil veya ay.', 1;

    DECLARE @AyBaslangic DATE =
        DATEFROMPARTS(@Yil, @Ay, 1);

    DECLARE @AyBitis DATE =
        DATEADD(MONTH, 1, @AyBaslangic);

    DECLARE @GunSayisi INT =
        DATEDIFF(DAY, @AyBaslangic, @AyBitis);

    DECLARE @OdaSayisi INT;
    DECLARE @DoluGece INT;
    DECLARE @ToplamGelir DECIMAL(18,2);

    SELECT @OdaSayisi = COUNT(*)
    FROM Oda;

    SELECT @DoluGece = ISNULL(SUM(
        DATEDIFF(DAY,
            CASE
                WHEN R.GirisTarihi > @AyBaslangic
                THEN R.GirisTarihi
                ELSE @AyBaslangic
            END,
            CASE
                WHEN R.CikisTarihi < @AyBitis
                THEN R.CikisTarihi
                ELSE @AyBitis
            END
        )
    ), 0)
    FROM Rezervasyon R
    WHERE R.Durum IN (N'Onayli', N'Tamamlandi')
      AND R.GirisTarihi < @AyBitis
      AND R.CikisTarihi > @AyBaslangic;

    SELECT @ToplamGelir = ISNULL(SUM(Tutar), 0)
    FROM Odeme
    WHERE Tarih >= @AyBaslangic
      AND Tarih < @AyBitis;

    SELECT
        @Yil AS Yil,
        @Ay AS Ay,
        @OdaSayisi AS ToplamOda,
        @GunSayisi AS GunSayisi,
        @DoluGece AS DoluGeceSayisi,
        CAST(
            ISNULL(
                100.0 * @DoluGece /
                NULLIF(@OdaSayisi * @GunSayisi, 0),
                0
            ) AS DECIMAL(10,2)
        ) AS DolulukOrani,
        @ToplamGelir AS ToplamGelir;
END;
GO

-- =====================================================
-- 20_transaction_checkout.sql
-- =====================================================
USE OtelRezervasyon;
GO

CREATE OR ALTER PROCEDURE dbo.sp_CheckOut
    @KonaklamaID INT,
    @OdemeTuru NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @RezervasyonID INT;
    DECLARE @OdaID INT;
    DECLARE @ToplamTutar DECIMAL(18,2);

    DECLARE @Hesap TABLE
    (
        KonaklamaID INT,
        GeceSayisi INT,
        OdaTutari DECIMAL(18,2),
        EkHizmetTutari DECIMAL(18,2),
        ToplamTutar DECIMAL(18,2)
    );

    BEGIN TRY

        BEGIN TRANSACTION;

        -- Aktif konaklamayi kontrol et
        SELECT
            @RezervasyonID = K.RezervasyonID,
            @OdaID = R.OdaID
        FROM Konaklama K WITH (UPDLOCK, HOLDLOCK)
        JOIN Rezervasyon R
            ON R.RezervasyonID = K.RezervasyonID
        WHERE K.KonaklamaID = @KonaklamaID
          AND K.GercekGiris IS NOT NULL
          AND K.GercekCikis IS NULL
          AND R.Durum = N'Onayli';

        IF @RezervasyonID IS NULL
            THROW 54001,
                N'Aktif konaklama bulunamadi.', 1;

        -- Daha once odeme yapilmis mi?
        IF EXISTS
        (
            SELECT 1 FROM Odeme
            WHERE KonaklamaID = @KonaklamaID
        )
            THROW 54002,
                N'Konaklama icin odeme zaten mevcut.', 1;

        -- Toplam tutari hesapla
        INSERT INTO @Hesap
        EXEC dbo.sp_ToplamTutar
            @KonaklamaID = @KonaklamaID;

        SELECT @ToplamTutar = ToplamTutar
        FROM @Hesap;

        -- Konaklamayi kapat
        UPDATE Konaklama
        SET GercekCikis = SYSDATETIME()
        WHERE KonaklamaID = @KonaklamaID;

        -- Trigger oda durumunu gunceller
        IF NOT EXISTS
        (
            SELECT 1 FROM Oda
            WHERE OdaID = @OdaID
              AND Durum = N'Temizlikte'
        )
            THROW 54003,
                N'Oda durumu guncellenemedi.', 1;

        -- Odemeyi kaydet
        INSERT INTO Odeme
            (KonaklamaID, Tutar, OdemeTuru)
        VALUES
            (@KonaklamaID, @ToplamTutar, @OdemeTuru);

        -- Rezervasyonu tamamla
        UPDATE Rezervasyon
        SET Durum = N'Tamamlandi'
        WHERE RezervasyonID = @RezervasyonID;

        COMMIT TRANSACTION;

        SELECT
            @KonaklamaID AS KonaklamaID,
            @ToplamTutar AS ToplamTutar,
            N'Check-out basarili' AS Sonuc;

    END TRY
    BEGIN CATCH

        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;
GO

-- =====================================================
-- 22_index.sql
-- =====================================================
USE OtelRezervasyon;
GO

-- Rezervasyon tarihleri indeksi
IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Rezervasyon_Tarihler'
      AND object_id = OBJECT_ID(N'dbo.Rezervasyon')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Rezervasyon_Tarihler
    ON dbo.Rezervasyon
        (GirisTarihi, CikisTarihi)
    INCLUDE (OdaID, Durum);
END;
GO

-- Misafir e-posta indeksi
IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Misafir_Eposta'
      AND object_id = OBJECT_ID(N'dbo.Misafir')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Misafir_Eposta
    ON dbo.Misafir (Eposta);
END;
GO

-- OdaNumarasi icin mevcut UNIQUE indeksi kullanilir.
-- UQ_Oda_OdaNumarasi

-- Indeksleri listele
SELECT
    OBJECT_NAME(object_id) AS TabloAdi,
    name AS IndeksAdi,
    type_desc AS IndeksTuru,
    is_unique AS BenzersizMi
FROM sys.indexes
WHERE object_id IN
(
    OBJECT_ID(N'dbo.Rezervasyon'),
    OBJECT_ID(N'dbo.Misafir'),
    OBJECT_ID(N'dbo.Oda')
)
AND name IS NOT NULL
ORDER BY TabloAdi, IndeksAdi;
GO

GO

-- Ornek kullanicilarin BCrypt test sifreleri
-- Test sifresi: OtelTest123!

UPDATE Kullanici
SET SifreHash = '$2y$10$1sZkARxiW4EFqYMQ2zkHquVomnRriGWJ3Snupdu.l3ES3fxtSZZkK';

GO
