USE OtelRezervasyon;
GO

DECLARE @TipID INT;
DECLARE @OdaID INT;
DECLARE @MisafirID INT;
DECLARE @RezID INT;
DECLARE @KonaklamaID INT;

-- Test oda tipi
INSERT INTO OdaTipi
    (TipAdi, Kapasite, TemelFiyat)
VALUES
    (N'TEST_TRANSACTION', 2, 1000);

SET @TipID = SCOPE_IDENTITY();

-- Test sezon fiyati
INSERT INTO SezonFiyati
    (OdaTipiID, BaslangicTarihi,
     BitisTarihi, GecelikFiyat)
VALUES
    (@TipID, '2025-01-01', '2026-01-01', 1000);

-- Test oda
INSERT INTO Oda
    (OdaNumarasi, Kat, OdaTipiID)
VALUES
    (N'TEST404', 1, @TipID);

SET @OdaID = SCOPE_IDENTITY();

-- Test misafir
INSERT INTO Misafir
    (Ad, Soyad, TCKN_PasaportNo)
VALUES
    (N'Test', N'Transaction', N'TEST-004');

SET @MisafirID = SCOPE_IDENTITY();

-- Test rezervasyon
INSERT INTO Rezervasyon
    (MisafirID, OdaID, GirisTarihi,
     CikisTarihi, KisiSayisi, Durum)
VALUES
    (@MisafirID, @OdaID, '2025-01-10',
     '2025-01-12', 2, N'Onayli');

SET @RezID = SCOPE_IDENTITY();

-- Check-in
INSERT INTO Konaklama
    (RezervasyonID, GercekGiris)
VALUES
    (@RezID, '2025-01-10T14:00:00');

SET @KonaklamaID = SCOPE_IDENTITY();

-- TEST 1: Hatali odeme ve ROLLBACK
BEGIN TRY

    EXEC dbo.sp_CheckOut
        @KonaklamaID = @KonaklamaID,
        @OdemeTuru = N'Gecersiz';

    PRINT N'HATA: Gecersiz odeme kabul edildi.';

END TRY
BEGIN CATCH

    PRINT ERROR_MESSAGE();

    IF EXISTS
    (
        SELECT 1 FROM Konaklama
        WHERE KonaklamaID = @KonaklamaID
          AND GercekCikis IS NULL
    )
    AND EXISTS
    (
        SELECT 1 FROM Oda
        WHERE OdaID = @OdaID
          AND Durum = N'Dolu'
    )
    AND NOT EXISTS
    (
        SELECT 1 FROM Odeme
        WHERE KonaklamaID = @KonaklamaID
    )
    AND EXISTS
    (
        SELECT 1 FROM Rezervasyon
        WHERE RezervasyonID = @RezID
          AND Durum = N'Onayli'
    )
        PRINT N'BASARILI: ROLLBACK calisti.';
    ELSE
        PRINT N'HATA: ROLLBACK basarisiz.';

END CATCH;

-- ROLLBACK sonrasi durum
SELECT GercekCikis
FROM Konaklama
WHERE KonaklamaID = @KonaklamaID;

SELECT Durum
FROM Oda
WHERE OdaID = @OdaID;

-- TEST 2: Basarili check-out
EXEC dbo.sp_CheckOut
    @KonaklamaID = @KonaklamaID,
    @OdemeTuru = N'Kart';

-- Sonuclari kontrol et
SELECT GercekGiris, GercekCikis
FROM Konaklama
WHERE KonaklamaID = @KonaklamaID;

SELECT Durum
FROM Oda
WHERE OdaID = @OdaID;

SELECT Tutar, OdemeTuru
FROM Odeme
WHERE KonaklamaID = @KonaklamaID;

SELECT Durum
FROM Rezervasyon
WHERE RezervasyonID = @RezID;

-- Test verilerini temizle
DELETE FROM Odeme
WHERE KonaklamaID = @KonaklamaID;

DELETE FROM Konaklama
WHERE KonaklamaID = @KonaklamaID;

DELETE FROM Rezervasyon
WHERE RezervasyonID = @RezID;

DELETE FROM Oda
WHERE OdaID = @OdaID;

DELETE FROM SezonFiyati
WHERE OdaTipiID = @TipID;

DELETE FROM OdaTipi
WHERE OdaTipiID = @TipID;

DELETE FROM Misafir
WHERE MisafirID = @MisafirID;

PRINT N'TEST VERILERI TEMIZLENDI.';
GO
