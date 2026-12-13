package com.otel.rezervasyon.service;

import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;

import java.time.LocalDate;
import java.sql.Date;
import java.util.List;
import java.util.Map;

@Service
public class ProcedureService {

    private final JdbcTemplate jdbcTemplate;

    public ProcedureService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<Map<String, Object>> bosOdalar(
            LocalDate girisTarihi,
            LocalDate cikisTarihi,
            Integer odaTipiId) {

        if (girisTarihi == null || cikisTarihi == null
                || !cikisTarihi.isAfter(girisTarihi)) {
            throw new IllegalArgumentException("Gecersiz tarih araligi.");
        }

        return jdbcTemplate.queryForList(
                "EXEC dbo.sp_BosOdalar ?, ?, ?",
                Date.valueOf(girisTarihi),
                Date.valueOf(cikisTarihi),
                odaTipiId);
    }

    public Map<String, Object> toplamTutar(Integer konaklamaId) {

        return jdbcTemplate.queryForMap(
                "EXEC dbo.sp_ToplamTutar ?",
                konaklamaId);
    }

    public Map<String, Object> aylikRapor(Integer yil, Integer ay) {

        return jdbcTemplate.queryForMap(
                "EXEC dbo.sp_AylikRapor ?, ?",
                yil, ay);
    }
}
