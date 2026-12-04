USE OtelRezervasyon;
GO

CREATE OR ALTER TRIGGER TR_Rezervasyon_Log
ON dbo.Rezervasyon
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.IslemLog
    (
        TabloAdi,
        IslemTuru,
        KayitID,
        Aciklama
    )
    SELECT
        N'Rezervasyon',

        CASE
            WHEN d.RezervasyonID IS NULL THEN N'INSERT'
            WHEN i.RezervasyonID IS NULL THEN N'DELETE'
            ELSE N'UPDATE'
        END,

        COALESCE(i.RezervasyonID, d.RezervasyonID),

        CASE
            WHEN d.RezervasyonID IS NULL THEN
                CONCAT(
                    N'Yeni rezervasyon eklendi. OdaID: ',
                    i.OdaID,
                    N', MisafirID: ',
                    i.MisafirID
                )

            WHEN i.RezervasyonID IS NULL THEN
                CONCAT(
                    N'Rezervasyon silindi. Eski OdaID: ',
                    d.OdaID,
                    N', Eski MisafirID: ',
                    d.MisafirID
                )

            ELSE
                CONCAT(
                    N'Rezervasyon güncellendi. Eski OdaID: ',
                    d.OdaID,
                    N', Yeni OdaID: ',
                    i.OdaID,
                    N', Eski Durum: ',
                    d.Durum,
                    N', Yeni Durum: ',
                    i.Durum
                )
        END

    FROM inserted i
    FULL OUTER JOIN deleted d
        ON i.RezervasyonID = d.RezervasyonID;
END;
GO
