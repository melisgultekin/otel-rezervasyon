USE OtelRezervasyon;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- TEST 1: Tarih indeksi kullanilmadan
PRINT N'--- INDEKSSIZ REZERVASYON SORGUSU ---';

SELECT
    RezervasyonID,
    OdaID,
    GirisTarihi,
    CikisTarihi,
    Durum
FROM dbo.Rezervasyon WITH (INDEX(0))
WHERE GirisTarihi >= '2025-01-01'
  AND GirisTarihi < '2025-02-01';

-- TEST 2: Tarih indeksi kullanilarak
PRINT N'--- INDEKSLI REZERVASYON SORGUSU ---';

SELECT
    RezervasyonID,
    OdaID,
    GirisTarihi,
    CikisTarihi,
    Durum
FROM dbo.Rezervasyon
    WITH (INDEX(IX_Rezervasyon_Tarihler))
WHERE GirisTarihi >= '2025-01-01'
  AND GirisTarihi < '2025-02-01';

-- Test icin mevcut bir e-posta sec
DECLARE @Eposta NVARCHAR(254);

SELECT TOP 1 @Eposta = Eposta
FROM Misafir
WHERE Eposta IS NOT NULL
ORDER BY MisafirID;

-- TEST 3: E-posta indeksi kullanilmadan
PRINT N'--- INDEKSSIZ MISAFIR SORGUSU ---';

SELECT MisafirID, Eposta
FROM dbo.Misafir WITH (INDEX(0))
WHERE Eposta = @Eposta;

-- TEST 4: E-posta indeksi kullanilarak
PRINT N'--- INDEKSLI MISAFIR SORGUSU ---';

SELECT MisafirID, Eposta
FROM dbo.Misafir
    WITH (INDEX(IX_Misafir_Eposta))
WHERE Eposta = @Eposta;

-- TEST 5: Oda numarasi indeksi kullanilmadan
PRINT N'--- INDEKSSIZ ODA SORGUSU ---';

SELECT OdaID, OdaNumarasi
FROM dbo.Oda WITH (INDEX(0))
WHERE OdaNumarasi = N'101';

-- TEST 6: Oda numarasi indeksi kullanilarak
PRINT N'--- INDEKSLI ODA SORGUSU ---';

SELECT OdaID, OdaNumarasi
FROM dbo.Oda
    WITH (INDEX(UQ_Oda_OdaNumarasi))
WHERE OdaNumarasi = N'101';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
