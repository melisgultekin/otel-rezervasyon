USE OtelRezervasyon;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BosOdalar
    @GirisTarihi DATE,
    @CikisTarihi DATE,
    @OdaTipiID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @GirisTarihi IS NULL
       OR @CikisTarihi IS NULL
       OR @CikisTarihi <= @GirisTarihi
    BEGIN
        THROW 51001, N'Gecersiz tarih araligi.', 1;
    END;

    SELECT
        O.OdaID,
        O.OdaNumarasi,
        O.Kat,
        OT.TipAdi,
        OT.Kapasite,
        OT.Aciklama,
        OT.TemelFiyat
    FROM Oda O
    JOIN OdaTipi OT
        ON OT.OdaTipiID = O.OdaTipiID
    WHERE O.OdaTipiID = @OdaTipiID
      AND O.Durum <> N'Bakimda'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Rezervasyon R
          WHERE R.OdaID = O.OdaID
            AND R.Durum <> N'Iptal'
            AND R.GirisTarihi < @CikisTarihi
            AND R.CikisTarihi > @GirisTarihi
      )
    ORDER BY O.OdaNumarasi;
END;
GO
