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

GO

-- Ornek kullanicilarin BCrypt test sifreleri
-- Test sifresi: OtelTest123!

UPDATE Kullanici
SET SifreHash = '$2y$10$1sZkARxiW4EFqYMQ2zkHquVomnRriGWJ3Snupdu.l3ES3fxtSZZkK';

GO
