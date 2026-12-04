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
