package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.service.ProcedureService;
import org.springframework.web.bind.annotation.*;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/prosedurler")
public class ProcedureController {

    private final ProcedureService service;

    public ProcedureController(ProcedureService service) {
        this.service = service;
    }

    @GetMapping("/bos-odalar")
    public List<Map<String, Object>> bosOdalar(
            @RequestParam
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
            LocalDate girisTarihi,

            @RequestParam
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
            LocalDate cikisTarihi,

            @RequestParam Integer odaTipiId) {

        return service.bosOdalar(
                girisTarihi, cikisTarihi, odaTipiId);
    }

    @GetMapping("/toplam-tutar/{konaklamaId}")
    public Map<String, Object> toplamTutar(
            @PathVariable Integer konaklamaId) {

        return service.toplamTutar(konaklamaId);
    }

    @GetMapping("/aylik-rapor")
    public Map<String, Object> aylikRapor(
            @RequestParam Integer yil,
            @RequestParam Integer ay) {

        return service.aylikRapor(yil, ay);
    }
}
