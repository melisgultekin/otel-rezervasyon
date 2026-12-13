package com.otel.rezervasyon.service;

import com.otel.rezervasyon.entity.IslemLog;
import com.otel.rezervasyon.repository.IslemLogRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional(readOnly = true)
public class IslemLogService {

    private final IslemLogRepository repository;

    public IslemLogService(IslemLogRepository repository) {
        this.repository = repository;
    }

    public List<IslemLog> listele() {
        return repository.findAll();
    }

    public IslemLog getir(Integer id) {
        return repository.findById(id)
                .orElseThrow(() ->
                        new NoSuchElementException("Islem kaydi bulunamadi."));
    }
}
