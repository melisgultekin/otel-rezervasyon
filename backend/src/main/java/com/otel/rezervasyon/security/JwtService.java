package com.otel.rezervasyon.security;

import javax.crypto.SecretKey;
import java.time.Instant;

import org.springframework.stereotype.Service;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;

import com.nimbusds.jose.jwk.source.ImmutableSecret;

@Service
public class JwtService {

    private final JwtEncoder encoder;
    private final JwtDecoder decoder;

    public JwtService(SecretKey secretKey) {
        encoder = new NimbusJwtEncoder(
                new ImmutableSecret<>(secretKey));

        decoder = NimbusJwtDecoder
                .withSecretKey(secretKey)
                .macAlgorithm(MacAlgorithm.HS256)
                .build();
    }

    public String tokenOlustur(String eposta, String rol) {

        Instant simdi = Instant.now();

        JwtClaimsSet claims = JwtClaimsSet.builder()
                .subject(eposta)
                .claim("rol", rol)
                .issuedAt(simdi)
                .expiresAt(simdi.plusSeconds(3600))
                .build();

        JwsHeader header = JwsHeader
                .with(MacAlgorithm.HS256)
                .build();

        return encoder.encode(
                JwtEncoderParameters.from(header, claims)
        ).getTokenValue();
    }

    public Jwt tokenDogrula(String token) {
        return decoder.decode(token);
    }
}