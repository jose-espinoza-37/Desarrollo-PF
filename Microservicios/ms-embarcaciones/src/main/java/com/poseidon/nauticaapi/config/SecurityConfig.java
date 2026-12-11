package com.poseidon.nauticaapi.config;

import com.poseidon.nauticaapi.security.JwtAuthenticationFilter;
import com.poseidon.nauticaapi.security.RestAccessDeniedHandler;
import com.poseidon.nauticaapi.security.RestAuthenticationEntryPoint;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

/**
 * Seguridad del microservicio. El CORS lo resuelve el API Gateway (punto de entrada único),
 * por eso aquí se desactiva. Las rutas /interno/** solo se usan entre microservicios (Feign).
 */
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Autowired
    private JwtAuthenticationFilter jwtAuthenticationFilter;
    @Autowired
    private RestAuthenticationEntryPoint authenticationEntryPoint;
    @Autowired
    private RestAccessDeniedHandler accessDeniedHandler;

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(AbstractHttpConfigurer::disable)
                .cors(AbstractHttpConfigurer::disable)
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers(HttpMethod.GET, "/api/catalogos/**").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/embarcaciones/mias").hasRole("SOCIO")
                        .requestMatchers(HttpMethod.POST, "/api/embarcaciones", "/api/embarcaciones/*/documentos").hasRole("SOCIO")
                        .requestMatchers(HttpMethod.PUT, "/api/embarcaciones/*/verificar").hasAnyRole("SERVICIOS_NAVIEROS", "GERENTE")
                        .requestMatchers(HttpMethod.PUT, "/api/embarcaciones/*").hasRole("SOCIO")
                        .requestMatchers(HttpMethod.GET, "/api/embarcaciones/documentos/**")
                            .hasAnyRole("SOCIO", "SERVICIOS_NAVIEROS", "GERENTE")
                        .requestMatchers(HttpMethod.GET, "/api/embarcaciones").hasAnyRole("SERVICIOS_NAVIEROS", "GERENTE")
                        .requestMatchers("/api/radas/**").hasAnyRole("SERVICIOS_NAVIEROS", "GERENTE")
                        // Comunicación interna entre microservicios, estado y Actuator
                        .requestMatchers("/interno/**").permitAll()
                        // Documentación Swagger (springdoc)
                        .requestMatchers("/docs", "/docs/**", "/swagger-ui/**", "/v3/api-docs/**").permitAll()
                        .requestMatchers(HttpMethod.GET, "/").permitAll()
                        .requestMatchers("/actuator/**", "/error").permitAll()
                        .anyRequest().authenticated())
                .exceptionHandling(ex -> ex
                        .authenticationEntryPoint(authenticationEntryPoint)
                        .accessDeniedHandler(accessDeniedHandler))
                .httpBasic(AbstractHttpConfigurer::disable)
                .formLogin(AbstractHttpConfigurer::disable)
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
