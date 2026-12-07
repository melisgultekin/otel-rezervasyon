USE OtelRezervasyon;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AylikRapor
    @Yil INT,
    @Ay INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Ay IS NULL OR @Ay NOT BETWEEN 1 AND 12
       OR @Yil IS NULL OR @Yil NOT BETWEEN 1 AND 9998
        THROW 51004, N'Gecersiz yil veya ay.', 1;

    DECLARE @AyBaslangic DATE =
        DATEFROMPARTS(@Yil, @Ay, 1);

    DECLARE @AyBitis DATE =
        DATEADD(MONTH, 1, @AyBaslangic);

    DECLARE @GunSayisi INT =
        DATEDIFF(DAY, @AyBaslangic, @AyBitis);

    DECLARE @OdaSayisi INT;
    DECLARE @DoluGece INT;
    DECLARE @ToplamGelir DECIMAL(18,2);

    SELECT @OdaSayisi = COUNT(*)
    FROM Oda;

    SELECT @DoluGece = ISNULL(SUM(
        DATEDIFF(DAY,
            CASE
                WHEN R.GirisTarihi > @AyBaslangic
                THEN R.GirisTarihi
                ELSE @AyBaslangic
            END,
            CASE
                WHEN R.CikisTarihi < @AyBitis
                THEN R.CikisTarihi
                ELSE @AyBitis
            END
        )
    ), 0)
    FROM Rezervasyon R
    WHERE R.Durum IN (N'Onayli', N'Tamamlandi')
      AND R.GirisTarihi < @AyBitis
      AND R.CikisTarihi > @AyBaslangic;

    SELECT @ToplamGelir = ISNULL(SUM(Tutar), 0)
    FROM Odeme
    WHERE Tarih >= @AyBaslangic
      AND Tarih < @AyBitis;

    SELECT
        @Yil AS Yil,
        @Ay AS Ay,
        @OdaSayisi AS ToplamOda,
        @GunSayisi AS GunSayisi,
        @DoluGece AS DoluGeceSayisi,
        CAST(
            ISNULL(
                100.0 * @DoluGece /
                NULLIF(@OdaSayisi * @GunSayisi, 0),
                0
            ) AS DECIMAL(10,2)
        ) AS DolulukOrani,
        @ToplamGelir AS ToplamGelir;
END;
GO
