USE OtelRezervasyon;
GO

CREATE OR ALTER TRIGGER TR_Konaklama_OdaDurum
ON dbo.Konaklama
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH EtkilenenOdalar AS
    (
        SELECT DISTINCT r.OdaID
        FROM inserted i
        INNER JOIN dbo.Rezervasyon r
            ON i.RezervasyonID = r.RezervasyonID

        UNION

        SELECT DISTINCT r.OdaID
        FROM deleted d
        INNER JOIN dbo.Rezervasyon r
            ON d.RezervasyonID = r.RezervasyonID
    )
    UPDATE o
    SET Durum =
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM dbo.Konaklama k
                INNER JOIN dbo.Rezervasyon r
                    ON k.RezervasyonID = r.RezervasyonID
                WHERE r.OdaID = o.OdaID
                  AND k.GercekGiris IS NOT NULL
                  AND k.GercekCikis IS NULL
            )
            THEN N'Dolu'

            WHEN EXISTS (
                SELECT 1
                FROM inserted i
                INNER JOIN dbo.Rezervasyon r
                    ON i.RezervasyonID = r.RezervasyonID
                LEFT JOIN deleted d
                    ON i.KonaklamaID = d.KonaklamaID
                WHERE r.OdaID = o.OdaID
                  AND i.GercekCikis IS NOT NULL
                  AND (
                      d.KonaklamaID IS NULL
                      OR d.GercekCikis IS NULL
                  )
            )
            THEN N'Temizlikte'

            ELSE o.Durum
        END
    FROM dbo.Oda o
    INNER JOIN EtkilenenOdalar e
        ON o.OdaID = e.OdaID;
END;
GO
