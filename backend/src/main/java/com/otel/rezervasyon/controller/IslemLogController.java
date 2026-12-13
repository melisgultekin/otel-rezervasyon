package com.otel.rezervasyon.controller;

import com.otel.rezervasyon.entity.IslemLog;
import com.otel.rezervasyon.service.IslemLogService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/islem-loglari")
public class IslemLogController {

    private final IslemLogService service;

    public IslemLogController(IslemLogService service) {
        this.service = service;
    }

    @GetMapping
    public List<IslemLog> listele() {
        return service.listele();
    }

    @GetMapping("/{id}")
    public IslemLog getir(@PathVariable Integer id) {
        return service.getir(id);
    }
}
