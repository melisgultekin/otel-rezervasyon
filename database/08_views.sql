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
