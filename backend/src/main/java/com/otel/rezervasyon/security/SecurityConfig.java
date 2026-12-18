package com.otel.rezervasyon.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.oauth2.server.resource.authentication.JwtGrantedAuthoritiesConverter;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public JwtDecoder jwtDecoder(JwtService jwtService) {
        return jwtService::tokenDogrula;
    }

    @Bean
    public JwtAuthenticationConverter jwtAuthenticationConverter() {

        JwtGrantedAuthoritiesConverter converter =
                new JwtGrantedAuthoritiesConverter();

        converter.setAuthoritiesClaimName("rol");
        converter.setAuthorityPrefix("ROLE_");

        JwtAuthenticationConverter authenticationConverter =
                new JwtAuthenticationConverter();

        authenticationConverter.setJwtGrantedAuthoritiesConverter(converter);

        return authenticationConverter;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http) throws Exception {

        http
                .csrf(csrf -> csrf.disable())

                .sessionManagement(session -> session
                        .sessionCreationPolicy(SessionCreationPolicy.STATELESS))

                .authorizeHttpRequests(auth -> auth

                        .requestMatchers(HttpMethod.POST,
                                "/api/auth/login").permitAll()

                        .requestMatchers(
                                "/api/personeller/**",
                                "/api/islem-loglari/**",
                                "/api/prosedurler/aylik-rapor")
                        .hasRole("Yonetici")

                        .requestMatchers(HttpMethod.GET,
                                "/api/odalar/**",
                                "/api/oda-tipleri/**",
                                "/api/ek-hizmetler/**",
                                "/api/sezon-fiyatlari/**",
                                "/api/prosedurler/bos-odalar")
                        .authenticated()

                        .requestMatchers(
                                "/api/odalar/**",
                                "/api/oda-tipleri/**",
                                "/api/ek-hizmetler/**",
                                "/api/sezon-fiyatlari/**")
                        .hasRole("Yonetici")

                        // Misafirin kendi rezervasyon islemleri
                        .requestMatchers(
                                "/api/rezervasyonlar/benim",
                                "/api/rezervasyonlar/benim/**")
                        .hasRole("Misafir")

                        .requestMatchers(
                                "/api/rezervasyonlar/**",
                                "/api/misafirler/**",
                                "/api/konaklamalar/**",
                                "/api/konaklama-hizmetleri/**",
                                "/api/odemeler/**",
                                "/api/temizlik-kayitlari/**",
                                "/api/viewler/**",
                                "/api/prosedurler/toplam-tutar/**")
                        .hasAnyRole("Resepsiyon", "Yonetici")

                        .anyRequest().denyAll()
                )

                .oauth2ResourceServer(oauth2 -> oauth2
                        .jwt(jwt -> jwt.jwtAuthenticationConverter(
                                jwtAuthenticationConverter())));

        return http.build();
    }
}