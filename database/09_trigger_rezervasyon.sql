USE OtelRezervasyon;
GO
 DROP TRIGGER IF EXISTS dbo.trg_Rezervasyon_CakismaKontrol;
GO

CREATE OR ALTER TRIGGER TR_Rezervasyon_Cakisma
ON dbo.Rezervasyon
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN dbo.Rezervasyon r
            WITH (UPDLOCK, HOLDLOCK)
            ON i.OdaID = r.OdaID
            AND i.RezervasyonID <> r.RezervasyonID
            AND i.GirisTarihi < r.CikisTarihi
            AND i.CikisTarihi > r.GirisTarihi
        WHERE i.Durum <> N'Iptal'
          AND r.Durum <> N'Iptal'
    )
    BEGIN
        THROW 50001,
        N'Bu oda belirtilen tarihlerde zaten rezerve edilmis.',
        1;
    END
END;
GO
USE OtelRezervasyon;
GO

CREATE OR ALTER TRIGGER dbo.TR_SezonFiyati_Cakisma
ON dbo.SezonFiyati
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.SezonFiyati s WITH (UPDLOCK, HOLDLOCK)
          ON i.OdaTipiID = s.OdaTipiID
         AND i.SezonFiyatiID <> s.SezonFiyatiID
         AND i.BaslangicTarihi < s.BitisTarihi
         AND i.BitisTarihi > s.BaslangicTarihi
    )
    BEGIN
        THROW 55001, N'Bu oda tipinde sezon tarihleri çakışıyor.', 1;
    END
END;
GO