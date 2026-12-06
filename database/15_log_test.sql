
USE OtelRezervasyon;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    PRINT N'--- LOG TESTLERI BASLADI ---';

    -- Oda tipi
    INSERT INTO OdaTipi
        (TipAdi, Kapasite, TemelFiyat)
    VALUES
        (N'TEST_TIPI_03', 2, 1500);

    DECLARE @TipID INT = SCOPE_IDENTITY();

    -- Oda
    INSERT INTO Oda
        (OdaNumarasi, Kat, OdaTipiID)
    VALUES
        (N'TEST303', 3, @TipID);

    DECLARE @OdaID INT = SCOPE_IDENTITY();

    -- Misafir
    INSERT INTO Misafir
        (Ad, Soyad, TCKN_PasaportNo)
    VALUES
        (N'Test', N'Misafir3', N'TEST-003');

    DECLARE @MisafirID INT = SCOPE_IDENTITY();

    -- Rezervasyon 1: Log testleri
    INSERT INTO Rezervasyon
        (MisafirID, OdaID, GirisTarihi,
         CikisTarihi, KisiSayisi, Durum)
    VALUES
        (@MisafirID, @OdaID,
         '2027-03-01', '2027-03-05', 2, N'Beklemede');

    DECLARE @RezID INT = SCOPE_IDENTITY();

    -- TEST 1: Rezervasyon INSERT
    IF NOT EXISTS (
        SELECT 1 FROM IslemLog
        WHERE TabloAdi = N'Rezervasyon'
          AND IslemTuru = N'INSERT'
          AND KayitID = @RezID
    )
        THROW 53001, N'Rezervasyon INSERT logu bulunamadi!', 1;

    PRINT N'BASARILI: Rezervasyon INSERT logu.';

    -- TEST 2: Rezervasyon UPDATE
    UPDATE Rezervasyon
    SET Durum = N'Onayli'
    WHERE RezervasyonID = @RezID;

    IF NOT EXISTS (
        SELECT 1 FROM IslemLog
        WHERE TabloAdi = N'Rezervasyon'
          AND IslemTuru = N'UPDATE'
          AND KayitID = @RezID
    )
        THROW 53002, N'Rezervasyon UPDATE logu bulunamadi!', 1;

    PRINT N'BASARILI: Rezervasyon UPDATE logu.';

    -- TEST 3: Rezervasyon DELETE
    DELETE FROM Rezervasyon
    WHERE RezervasyonID = @RezID;

    IF NOT EXISTS (
        SELECT 1 FROM IslemLog
        WHERE TabloAdi = N'Rezervasyon'
          AND IslemTuru = N'DELETE'
          AND KayitID = @RezID
    )
        THROW 53003, N'Rezervasyon DELETE logu bulunamadi!', 1;

    PRINT N'BASARILI: Rezervasyon DELETE logu.';

    -- Odeme testi icin ikinci rezervasyon
    INSERT INTO Rezervasyon
        (MisafirID, OdaID, GirisTarihi,
         CikisTarihi, KisiSayisi, Durum)
    VALUES
        (@MisafirID, @OdaID,
         '2027-03-10', '2027-03-15', 2, N'Onayli');

    DECLARE @Rez2 INT = SCOPE_IDENTITY();

    INSERT INTO Konaklama (RezervasyonID)
    VALUES (@Rez2);

    DECLARE @KonaklamaID INT = SCOPE_IDENTITY();

    -- TEST 4: Odeme INSERT
    INSERT INTO Odeme
        (KonaklamaID, Tutar, OdemeTuru)
    VALUES
        (@KonaklamaID, 2000, N'Nakit');

    DECLARE @OdemeID INT = SCOPE_IDENTITY();

    IF NOT EXISTS (
        SELECT 1 FROM IslemLog
        WHERE TabloAdi = N'Odeme'
          AND IslemTuru = N'INSERT'
          AND KayitID = @OdemeID
    )
        THROW 53004, N'Odeme INSERT logu bulunamadi!', 1;

    PRINT N'BASARILI: Odeme INSERT logu.';

    -- TEST 5: Odeme UPDATE
    UPDATE Odeme
    SET Tutar = 2500
    WHERE OdemeID = @OdemeID;

    IF NOT EXISTS (
        SELECT 1 FROM IslemLog
        WHERE TabloAdi = N'Odeme'
          AND IslemTuru = N'UPDATE'
          AND KayitID = @OdemeID
    )
        THROW 53005, N'Odeme UPDATE logu bulunamadi!', 1;

    PRINT N'BASARILI: Odeme UPDATE logu.';

    -- TEST 6: Odeme DELETE
    DELETE FROM Odeme
    WHERE OdemeID = @OdemeID;

    IF NOT EXISTS (
        SELECT 1 FROM IslemLog
        WHERE TabloAdi = N'Odeme'
          AND IslemTuru = N'DELETE'
          AND KayitID = @OdemeID
    )
        THROW 53006, N'Odeme DELETE logu bulunamadi!', 1;

    PRINT N'BASARILI: Odeme DELETE logu.';

    PRINT N'--- LOG TESTLERI TAMAMLANDI ---';

    ROLLBACK TRANSACTION;

    PRINT N'TEST VERILERI GERI ALINDI.';

END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    PRINT N'TEST BASARISIZ:';
    PRINT ERROR_MESSAGE();
END CATCH;
GO
