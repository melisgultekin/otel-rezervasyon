package com.otel.rezervasyon.repository;

import com.otel.rezervasyon.entity.IslemLog;
import org.springframework.data.repository.Repository;
import java.util.List;
import java.util.Optional;

public interface IslemLogRepository extends Repository<IslemLog, Integer> {

    List<IslemLog> findAll();

    Optional<IslemLog> findById(Integer id);
}
