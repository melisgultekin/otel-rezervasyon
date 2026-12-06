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
