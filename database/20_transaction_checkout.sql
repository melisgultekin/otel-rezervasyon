USE OtelRezervasyon;
GO

CREATE OR ALTER PROCEDURE dbo.sp_CheckOut
    @KonaklamaID INT,
    @OdemeTuru NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @RezervasyonID INT;
    DECLARE @OdaID INT;
    DECLARE @ToplamTutar DECIMAL(18,2);

    DECLARE @Hesap TABLE
    (
        KonaklamaID INT,
        GeceSayisi INT,
        OdaTutari DECIMAL(18,2),
        EkHizmetTutari DECIMAL(18,2),
        ToplamTutar DECIMAL(18,2)
    );

    BEGIN TRY

        BEGIN TRANSACTION;

        -- Aktif konaklamayi kontrol et
        SELECT
            @RezervasyonID = K.RezervasyonID,
            @OdaID = R.OdaID
        FROM Konaklama K WITH (UPDLOCK, HOLDLOCK)
        JOIN Rezervasyon R
            ON R.RezervasyonID = K.RezervasyonID
        WHERE K.KonaklamaID = @KonaklamaID
          AND K.GercekGiris IS NOT NULL
          AND K.GercekCikis IS NULL
          AND R.Durum = N'Onayli';

        IF @RezervasyonID IS NULL
            THROW 54001,
                N'Aktif konaklama bulunamadi.', 1;

        -- Daha once odeme yapilmis mi?
        IF EXISTS
        (
            SELECT 1 FROM Odeme
            WHERE KonaklamaID = @KonaklamaID
        )
            THROW 54002,
                N'Konaklama icin odeme zaten mevcut.', 1;

        -- Toplam tutari hesapla
        INSERT INTO @Hesap
        EXEC dbo.sp_ToplamTutar
            @KonaklamaID = @KonaklamaID;

        SELECT @ToplamTutar = ToplamTutar
        FROM @Hesap;

        -- Konaklamayi kapat
        UPDATE Konaklama
        SET GercekCikis = SYSDATETIME()
        WHERE KonaklamaID = @KonaklamaID;

        -- Trigger oda durumunu gunceller
        IF NOT EXISTS
        (
            SELECT 1 FROM Oda
            WHERE OdaID = @OdaID
              AND Durum = N'Temizlikte'
        )
            THROW 54003,
                N'Oda durumu guncellenemedi.', 1;

        -- Odemeyi kaydet
        INSERT INTO Odeme
            (KonaklamaID, Tutar, OdemeTuru)
        VALUES
            (@KonaklamaID, @ToplamTutar, @OdemeTuru);

        -- Rezervasyonu tamamla
        UPDATE Rezervasyon
        SET Durum = N'Tamamlandi'
        WHERE RezervasyonID = @RezervasyonID;

        COMMIT TRANSACTION;

        SELECT
            @KonaklamaID AS KonaklamaID,
            @ToplamTutar AS ToplamTutar,
            N'Check-out basarili' AS Sonuc;

    END TRY
    BEGIN CATCH

        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;
GO
