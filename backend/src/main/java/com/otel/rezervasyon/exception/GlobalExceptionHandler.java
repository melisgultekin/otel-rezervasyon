package com.otel.rezervasyon.exception;

import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DataAccessException;

import java.util.Map;
import java.util.NoSuchElementException;
import org.springframework.http.ResponseEntity;
import java.sql.SQLException;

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

                if (sql.getErrorCode() == 50001) {
                    return ResponseEntity.status(409).body(
                            Map.of("mesaj",
                                    "Bu oda seçilen tarihlerde zaten rezerve edilmiş."));
                }

                if (sql.getErrorCode() == 55001) {
                    return ResponseEntity.status(409).body(
                            Map.of("mesaj",
                                    "Bu oda tipinin sezon tarihleri çakışıyor."));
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