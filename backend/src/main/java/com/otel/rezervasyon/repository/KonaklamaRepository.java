package com.otel.rezervasyon.repository;

import com.otel.rezervasyon.entity.Konaklama;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface KonaklamaRepository extends JpaRepository<Konaklama, Integer> {

    Optional<Konaklama> findByRezervasyon_RezervasyonId(Integer rezervasyonId);
}
