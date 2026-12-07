USE OtelRezervasyon;
GO

-- TEST 1: Bos odalar

EXEC dbo.sp_BosOdalar
    @GirisTarihi = '2025-01-01',
    @CikisTarihi = '2025-01-03',
    @OdaTipiID = 1;
GO

-- TEST 2: Gecersiz tarih kontrolu

BEGIN TRY
    EXEC dbo.sp_BosOdalar
        @GirisTarihi = '2025-01-10',
        @CikisTarihi = '2025-01-05',
        @OdaTipiID = 1;

    PRINT N'HATA: Gecersiz tarih kabul edildi.';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 51001
        PRINT N'BASARILI: Gecersiz tarih engellendi.';
    ELSE
        THROW;
END CATCH;
GO

-- TEST 3: Toplam tutar

EXEC dbo.sp_ToplamTutar
    @KonaklamaID = 4;
GO

-- TEST 4: Olmayan konaklama

BEGIN TRY
    EXEC dbo.sp_ToplamTutar
        @KonaklamaID = -1;

    PRINT N'HATA: Olmayan konaklama kabul edildi.';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 51002
        PRINT N'BASARILI: Konaklama bulunamadi.';
    ELSE
        THROW;
END CATCH;
GO

-- TEST 5: Aylik rapor

EXEC dbo.sp_AylikRapor
    @Yil = 2025,
    @Ay = 1;
GO

-- TEST 6: Gecersiz ay

BEGIN TRY
    EXEC dbo.sp_AylikRapor
        @Yil = 2025,
        @Ay = 13;

    PRINT N'HATA: Gecersiz ay kabul edildi.';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 51004
        PRINT N'BASARILI: Gecersiz ay engellendi.';
    ELSE
        THROW;
END CATCH;
GO
