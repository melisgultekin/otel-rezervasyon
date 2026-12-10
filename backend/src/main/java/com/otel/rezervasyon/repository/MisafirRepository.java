package com.otel.rezervasyon.repository;

import com.otel.rezervasyon.entity.Misafir;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MisafirRepository extends JpaRepository<Misafir, Integer> {

    boolean existsByTcknPasaportNo(String tcknPasaportNo);
}
