USE OtelRezervasyon;
GO

CREATE OR ALTER TRIGGER TR_Odeme_Log
ON dbo.Odeme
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
        N'Odeme',

        CASE
            WHEN d.OdemeID IS NULL THEN N'INSERT'
            WHEN i.OdemeID IS NULL THEN N'DELETE'
            ELSE N'UPDATE'
        END,

        COALESCE(i.OdemeID, d.OdemeID),

        CASE
            WHEN d.OdemeID IS NULL THEN
                CONCAT(
                    N'Yeni ödeme eklendi. KonaklamaID: ',
                    i.KonaklamaID,
                    N', Tutar: ',
                    i.Tutar
                )

            WHEN i.OdemeID IS NULL THEN
                CONCAT(
                    N'Ödeme silindi. Eski KonaklamaID: ',
                    d.KonaklamaID,
                    N', Eski Tutar: ',
                    d.Tutar
                )

            ELSE
                CONCAT(
                    N'Ödeme güncellendi. Eski Tutar: ',
                    d.Tutar,
                    N', Yeni Tutar: ',
                    i.Tutar,
                    N', Eski Tür: ',
                    d.OdemeTuru,
                    N', Yeni Tür: ',
                    i.OdemeTuru
                )
        END

    FROM inserted i
    FULL OUTER JOIN deleted d
        ON i.OdemeID = d.OdemeID;
END;
GO
