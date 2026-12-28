package com.otel.rezervasyon.security;

import java.util.List;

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
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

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

    private UrlBasedCorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOrigins(List.of("http://127.0.0.1:5500", "http://localhost:5500"));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(List.of("Content-Type", "Authorization"));
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/api/**", config);
        return source;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http) throws Exception {

        http
                .cors(cors -> cors.configurationSource(corsConfigurationSource()))
                .csrf(csrf -> csrf.disable())

                .sessionManagement(session -> session
                        .sessionCreationPolicy(SessionCreationPolicy.STATELESS))

                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/error").permitAll()

                        .requestMatchers(HttpMethod.POST,
                                "/api/auth/login", "/api/auth/kayit").permitAll()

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