package com.quickserve.infrastructure.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

/**
 * Spring Security 6 configuration.
 *
 * <ul>
 *   <li>Stateless — no HTTP sessions.</li>
 *   <li>CSRF disabled (stateless REST API).</li>
 *   <li>{@code /auth/**} endpoints are public.</li>
 *   <li>All other endpoints require an authenticated principal.</li>
 *   <li>{@link JwtAuthenticationFilter} runs before Spring's default
 *       username/password filter so the JWT principal is in context in time.</li>
 * </ul>
 */
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final JwtAuthenticationFilter        jwtAuthenticationFilter;
    private final CustomAuthenticationEntryPoint authenticationEntryPoint;

    public SecurityConfig(JwtAuthenticationFilter jwtAuthenticationFilter,
                          CustomAuthenticationEntryPoint authenticationEntryPoint) {
        this.jwtAuthenticationFilter = jwtAuthenticationFilter;
        this.authenticationEntryPoint = authenticationEntryPoint;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                // ── Disable CSRF — not needed for stateless JWT APIs ──────────────
                .csrf(AbstractHttpConfigurer::disable)

                // ── Stateless session — never create or use HTTP sessions ─────────
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))

                // ── Custom 401 handler for unauthenticated requests ───────────────
                .exceptionHandling(ex ->
                        ex.authenticationEntryPoint(authenticationEntryPoint))

                // ── Route authorisation ───────────────────────────────────────────
                .authorizeHttpRequests(auth -> auth
                        // OTP auth endpoints are fully public
                        .requestMatchers(
                                "/api/v1/auth/request-otp",
                                "/api/v1/auth/verify-otp",
                                "/api/v1/auth/refresh"
//                                "/api/v1/homepage",
//                                "/api/v1/menu",
//                                "api/v1/orders/place",
//                                "/cart/validate"

                        ).permitAll()
                        // Everything else requires a valid access token
                        .anyRequest().authenticated()
                )

                // ── JWT filter — runs before username/password filter ─────────────
                .addFilterBefore(jwtAuthenticationFilter,
                        UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }
}