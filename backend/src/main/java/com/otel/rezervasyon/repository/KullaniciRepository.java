package com.otel.rezervasyon.repository;

import com.otel.rezervasyon.entity.Kullanici;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface KullaniciRepository extends JpaRepository<Kullanici, Integer> {

    Optional<Kullanici> findByEposta(String eposta);

    boolean existsByEposta(String eposta);
}
