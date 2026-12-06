USE OtelRezervasyon;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    PRINT N'--- KONAKLAMA TESTLERI BASLADI ---';

    -- Oda tipi
    INSERT INTO OdaTipi
        (TipAdi, Kapasite, TemelFiyat)
    VALUES
        (N'TEST_TIPI_02', 2, 1200);

    DECLARE @TipID INT = SCOPE_IDENTITY();

    -- Oda
    INSERT INTO Oda
        (OdaNumarasi, Kat, OdaTipiID)
    VALUES
        (N'TEST202', 2, @TipID);

    DECLARE @OdaID INT = SCOPE_IDENTITY();

    -- Misafir
    INSERT INTO Misafir
        (Ad, Soyad, TCKN_PasaportNo)
    VALUES
        (N'Test', N'Misafir2', N'TEST-002');

    DECLARE @MisafirID INT = SCOPE_IDENTITY();

    -- Rezervasyon
    INSERT INTO Rezervasyon
        (MisafirID, OdaID, GirisTarihi,
         CikisTarihi, KisiSayisi, Durum)
    VALUES
        (@MisafirID, @OdaID,
         '2027-02-10', '2027-02-15', 2, N'Onayli');

    DECLARE @RezID INT = SCOPE_IDENTITY();

    -- TEST 1: Konaklama kaydi olustur
    INSERT INTO Konaklama
        (RezervasyonID)
    VALUES
        (@RezID);

    DECLARE @KonaklamaID INT = SCOPE_IDENTITY();

    PRINT N'BASARILI: Konaklama kaydi olusturuldu.';

    -- TEST 2: Check-in
    UPDATE Konaklama
    SET GercekGiris = SYSDATETIME()
    WHERE KonaklamaID = @KonaklamaID;

    IF NOT EXISTS (
        SELECT 1
        FROM Oda
        WHERE OdaID = @OdaID
          AND Durum = N'Dolu'
    )
        THROW 52001, N'HATA: Oda Dolu olmadi!', 1;

    PRINT N'BASARILI: Check-in sonrasi oda Dolu oldu.';

    -- TEST 3: Check-out
    UPDATE Konaklama
    SET GercekCikis = DATEADD(HOUR, 2, GercekGiris)
    WHERE KonaklamaID = @KonaklamaID;

    IF NOT EXISTS (
        SELECT 1
        FROM Oda
        WHERE OdaID = @OdaID
          AND Durum = N'Temizlikte'
    )
        THROW 52002, N'HATA: Oda Temizlikte olmadi!', 1;

    PRINT N'BASARILI: Check-out sonrasi oda Temizlikte oldu.';

    PRINT N'--- KONAKLAMA TESTLERI TAMAMLANDI ---';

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
