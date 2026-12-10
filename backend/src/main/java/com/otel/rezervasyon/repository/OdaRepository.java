package com.otel.rezervasyon.repository;

import com.otel.rezervasyon.entity.Oda;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface OdaRepository extends JpaRepository<Oda, Integer> {

    List<Oda> findByOdaTipi_OdaTipiId(Integer odaTipiId);
}
