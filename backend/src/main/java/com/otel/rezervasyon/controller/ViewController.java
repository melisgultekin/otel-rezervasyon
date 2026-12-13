package com.otel.rezervasyon.service;

import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;

import java.util.List;
import java.util.Map;

@Service
public class ViewService {

    private final JdbcTemplate jdbcTemplate;

    public ViewService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<Map<String, Object>> bugunGirisCikis() {

        return jdbcTemplate.queryForList(
                "SELECT * FROM dbo.vw_BugunGirisCikis");
    }

    public List<Map<String, Object>> odaDurumSonTemizlik() {

        return jdbcTemplate.queryForList(
                "SELECT * FROM dbo.vw_OdaDurumSonTemizlik " +
                "ORDER BY Kat, OdaNumarasi");
    }
}
