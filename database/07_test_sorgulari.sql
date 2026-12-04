USE OtelRezervasyon;
GO
SELECT MisafirID, Ad, Soyad, Telefon, Eposta
FROM Misafir
WHERE Ad LIKE N'%a%' OR Soyad LIKE N'%a%'
ORDER BY Soyad, Ad;
GO

SELECT R.RezervasyonID, M.Ad, M.Soyad, O.OdaNumarasi,
       R.GirisTarihi, R.CikisTarihi, R.KisiSayisi, R.Durum
FROM Rezervasyon R
JOIN Misafir M ON M.MisafirID = R.MisafirID
JOIN Oda O ON O.OdaID = R.OdaID
ORDER BY R.GirisTarihi;
GO


SELECT M.MisafirID, M.Ad, M.Soyad, COUNT(R.RezervasyonID) AS RezervasyonSayisi
FROM Misafir M
LEFT JOIN Rezervasyon R ON R.MisafirID = M.MisafirID
GROUP BY M.MisafirID, M.Ad, M.Soyad
ORDER BY RezervasyonSayisi DESC;
GO


SELECT M.MisafirID, M.Ad, M.Soyad, SUM(Od.Tutar) AS ToplamOdeme
FROM Misafir M
JOIN Rezervasyon R ON R.MisafirID = M.MisafirID
JOIN Konaklama K ON K.RezervasyonID = R.RezervasyonID
JOIN Odeme Od ON Od.KonaklamaID = K.KonaklamaID
GROUP BY M.MisafirID, M.Ad, M.Soyad
ORDER BY ToplamOdeme DESC;
GO

DECLARE @Baslangic DATE = '2025-02-01';
DECLARE @Bitis DATE = '2025-03-01';

SELECT R.RezervasyonID, M.Ad, M.Soyad, O.OdaNumarasi,R.GirisTarihi, R.CikisTarihi, R.Durum
FROM Rezervasyon R
JOIN Misafir M ON M.MisafirID = R.MisafirID
JOIN Oda O ON O.OdaID = R.OdaID
WHERE R.GirisTarihi < @Bitis
  AND R.CikisTarihi > @Baslangic
ORDER BY R.GirisTarihi;
GO


SELECT OdaID, OdaNumarasi, Kat, OdaTipiID, Durum
FROM Oda
ORDER BY Kat, OdaNumarasi;
GO


SELECT O.OdaID, O.OdaNumarasi, O.Kat, O.Durum, OT.TipAdi, OT.Kapasite, OT.TemelFiyat
FROM Oda O
JOIN OdaTipi OT ON OT.OdaTipiID = O.OdaTipiID
ORDER BY OT.TipAdi, O.OdaNumarasi;
GO


SELECT OT.TipAdi, COUNT(R.RezervasyonID) AS RezervasyonSayisi
FROM OdaTipi OT
JOIN Oda O ON O.OdaTipiID = OT.OdaTipiID
LEFT JOIN Rezervasyon R ON R.OdaID = O.OdaID
GROUP BY OT.TipAdi
ORDER BY RezervasyonSayisi DESC;
GO

SELECT OT.TipAdi, COUNT(R.RezervasyonID) AS RezervasyonSayisi
FROM OdaTipi OT
JOIN Oda O ON O.OdaTipiID = OT.OdaTipiID
JOIN Rezervasyon R ON R.OdaID = O.OdaID
GROUP BY OT.TipAdi
HAVING COUNT(R.RezervasyonID) >= 10;
GO


SELECT M.Ad, M.Soyad, R.RezervasyonID, O.OdaNumarasi, OT.TipAdi,R.GirisTarihi, R.CikisTarihi, Od.Tutar, Od.OdemeTuru
FROM Misafir M
JOIN Rezervasyon R ON R.MisafirID = M.MisafirID
JOIN Oda O ON O.OdaID = R.OdaID
JOIN OdaTipi OT ON OT.OdaTipiID = O.OdaTipiID
LEFT JOIN Konaklama K ON K.RezervasyonID = R.RezervasyonID
LEFT JOIN Odeme Od ON Od.KonaklamaID = K.KonaklamaID
ORDER BY R.GirisTarihi;
GO
