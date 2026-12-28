package com.otel.rezervasyon.exception;

import java.sql.SQLException;
import java.util.Map;
import java.util.NoSuchElementException;

import org.springframework.dao.DataAccessException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(NoSuchElementException.class)
    @ResponseStatus(HttpStatus.NOT_FOUND)
    public Map<String, String> bulunamadi(
            NoSuchElementException ex) {

        return Map.of("mesaj", ex.getMessage());
    }

    @ExceptionHandler(IllegalArgumentException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Map<String, String> gecersizIslem(
            IllegalArgumentException ex) {

        return Map.of("mesaj", ex.getMessage());
    }

    @ExceptionHandler(DataAccessException.class)
    public ResponseEntity<Map<String, String>> veritabaniHatasi(
            DataAccessException ex) {

        Throwable neden = ex;

              while (neden != null) {
            if (neden instanceof SQLException sql) {
                String mesaj = switch (sql.getErrorCode()) {
                    case 50001 -> "Bu oda seçilen tarihlerde zaten rezerve edilmiş.";
                    case 55001 -> "Bu oda tipinin sezon tarihleri çakışıyor.";
                    case 51002 -> "Konaklama bulunamadı.";
                    case 51003 -> "Seçilen tarihler için sezon fiyatı eksik veya çakışıyor.";
                    case 54001 -> "Aktif konaklama bulunamadı.";
                    case 54002 -> "Bu konaklama için ödeme zaten alınmış.";
                    case 54003 -> "Oda durumu güncellenemedi.";
                    default -> null;
                };
                if (mesaj != null) {
                    return ResponseEntity.status(409)
                            .body(Map.of("mesaj", mesaj));
                }
            }
            neden = neden.getCause();
        }

        if (ex instanceof DataIntegrityViolationException) {
            return ResponseEntity.status(409).body(
                    Map.of("mesaj", "Veri bütünlüğü hatası."));
        }

        return ResponseEntity.status(500).body(
                Map.of("mesaj", "Veritabanı işlemi gerçekleştirilemedi."));
    }
}