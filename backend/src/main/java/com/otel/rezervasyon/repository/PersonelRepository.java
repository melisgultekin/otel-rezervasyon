package com.otel.rezervasyon.repository;

import com.otel.rezervasyon.entity.Personel;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PersonelRepository extends JpaRepository<Personel, Integer> {
}
