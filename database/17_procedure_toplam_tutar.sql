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
