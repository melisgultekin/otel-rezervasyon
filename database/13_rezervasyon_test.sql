USE OtelRezervasyon;
GO


DELETE FROM dbo.Rezervasyon WHERE OdaID IN (SELECT OdaID FROM dbo.Oda WHERE OdaNumarasi = N'TEST101');
DELETE FROM dbo.Oda WHERE OdaNumarasi = N'TEST101';
DELETE FROM dbo.OdaTipi WHERE TipAdi = N'TEST_TIPI_01';
DELETE FROM dbo.Misafir WHERE TCKN_PasaportNo = N'TEST-001';
DROP TABLE IF EXISTS #TestVeri;
GO

PRINT N'--- REZERVASYON TESTLERI BASLADI ---';

CREATE TABLE #TestVeri (OdaTipiID INT, OdaID INT, MisafirID INT, Rez1 INT, Rez2 INT);

INSERT INTO dbo.OdaTipi (TipAdi, Kapasite, TemelFiyat) VALUES (N'TEST_TIPI_01', 2, 1000);
DECLARE @OdaTipiID INT = SCOPE_IDENTITY();

INSERT INTO dbo.Oda (OdaNumarasi, Kat, OdaTipiID) VALUES (N'TEST101', 1, @OdaTipiID);
DECLARE @OdaID INT = SCOPE_IDENTITY();

INSERT INTO dbo.Misafir (Ad, Soyad, TCKN_PasaportNo) VALUES (N'Test', N'Misafir1', N'TEST-001');
DECLARE @MisafirID INT = SCOPE_IDENTITY();

-- TEST 1: Normal rezervasyon
INSERT INTO dbo.Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, KisiSayisi, Durum)
VALUES (@MisafirID, @OdaID, '2027-01-10', '2027-01-15', 2, N'Onayli');
DECLARE @Rez1 INT = SCOPE_IDENTITY();

INSERT INTO #TestVeri VALUES (@OdaTipiID, @OdaID, @MisafirID, @Rez1, NULL);
PRINT N'BASARILI (TEST 1): Normal rezervasyon eklendi.';
GO

-- TEST 2: Cakisan rezervasyon 
DECLARE @OdaID INT = (SELECT OdaID FROM #TestVeri);
DECLARE @MisafirID INT = (SELECT MisafirID FROM #TestVeri);

BEGIN TRY
    INSERT INTO dbo.Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, KisiSayisi, Durum)
    VALUES (@MisafirID, @OdaID, '2027-01-12', '2027-01-17', 2, N'Onayli');

    PRINT N'HATA (TEST 2): Cakisan rezervasyon kabul edildi!';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() = 50001
        PRINT N'BASARILI (TEST 2): Cakisan rezervasyon engellendi.';
    ELSE
        PRINT N'HATA (TEST 2): ' + ERROR_MESSAGE();
END CATCH;
GO

-- TEST 3: Ardisik tarihler
DECLARE @OdaID INT = (SELECT OdaID FROM #TestVeri);
DECLARE @MisafirID INT = (SELECT MisafirID FROM #TestVeri);

INSERT INTO dbo.Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, KisiSayisi, Durum)
VALUES (@MisafirID, @OdaID, '2027-01-15', '2027-01-20', 2, N'Onayli');

UPDATE #TestVeri SET Rez2 = SCOPE_IDENTITY();
PRINT N'BASARILI (TEST 3): Ardisik tarihler kabul edildi.';
GO

-- TEST 4: Cakisma yaratacak tarih guncellemesi
DECLARE @Rez2 INT = (SELECT Rez2 FROM #TestVeri);

BEGIN TRY
    UPDATE dbo.Rezervasyon
    SET GirisTarihi = '2027-01-14'
    WHERE RezervasyonID = @Rez2;

    PRINT N'HATA (TEST 4): Cakisan tarih guncellemesi kabul edildi!';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() = 50001
        PRINT N'BASARILI (TEST 4): Cakisan tarih guncellemesi engellendi.';
    ELSE
        PRINT N'HATA (TEST 4): ' + ERROR_MESSAGE();
END CATCH;
GO

-- TEST 5: Iptal edilen rezervasyonun tarih araliginin yeniden kullanilmasi
DECLARE @Rez1 INT = (SELECT Rez1 FROM #TestVeri);
DECLARE @Rez2 INT = (SELECT Rez2 FROM #TestVeri);

UPDATE dbo.Rezervasyon SET Durum = N'Iptal' WHERE RezervasyonID = @Rez1;
UPDATE dbo.Rezervasyon SET GirisTarihi = '2027-01-10' WHERE RezervasyonID = @Rez2;
PRINT N'BASARILI (TEST 5): Iptal edilen rezervasyonun tarihleri yeniden kullanildi.';
PRINT N'--- TUM TESTLER BASARIYLA TAMAMLANDI ---';
GO

DECLARE @OdaTipiID INT = (SELECT OdaTipiID FROM #TestVeri);
DECLARE @OdaID INT = (SELECT OdaID FROM #TestVeri);
DECLARE @MisafirID INT = (SELECT MisafirID FROM #TestVeri);

DELETE FROM dbo.Rezervasyon WHERE OdaID = @OdaID;
DELETE FROM dbo.Oda WHERE OdaID = @OdaID;
DELETE FROM dbo.OdaTipi WHERE OdaTipiID = @OdaTipiID;
DELETE FROM dbo.Misafir WHERE MisafirID = @MisafirID;
DROP TABLE #TestVeri;
PRINT N'TEST VERILERI TEMIZLENDI.';
GO
