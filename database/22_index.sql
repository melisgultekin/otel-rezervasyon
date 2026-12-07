USE OtelRezervasyon;
GO

-- Rezervasyon tarihleri indeksi
IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Rezervasyon_Tarihler'
      AND object_id = OBJECT_ID(N'dbo.Rezervasyon')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Rezervasyon_Tarihler
    ON dbo.Rezervasyon
        (GirisTarihi, CikisTarihi)
    INCLUDE (OdaID, Durum);
END;
GO

-- Misafir e-posta indeksi
IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Misafir_Eposta'
      AND object_id = OBJECT_ID(N'dbo.Misafir')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Misafir_Eposta
    ON dbo.Misafir (Eposta);
END;
GO

-- OdaNumarasi icin mevcut UNIQUE indeksi kullanilir.
-- UQ_Oda_OdaNumarasi

-- Indeksleri listele
SELECT
    OBJECT_NAME(object_id) AS TabloAdi,
    name AS IndeksAdi,
    type_desc AS IndeksTuru,
    is_unique AS BenzersizMi
FROM sys.indexes
WHERE object_id IN
(
    OBJECT_ID(N'dbo.Rezervasyon'),
    OBJECT_ID(N'dbo.Misafir'),
    OBJECT_ID(N'dbo.Oda')
)
AND name IS NOT NULL
ORDER BY TabloAdi, IndeksAdi;
GO
