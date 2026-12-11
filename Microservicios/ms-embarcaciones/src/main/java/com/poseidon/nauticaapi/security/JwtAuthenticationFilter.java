package com.poseidon.nauticaapi.security;

import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

/**
 * Autentica la petición con los datos del token emitido por ms-seguridad:
 * correo (subject), id y código del rol. No consulta la tabla de usuarios (vive en otro microservicio).
 */
@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    /** Atributo con el id del usuario autenticado, que usa la auditoría. */
    public static final String ATRIBUTO_ID_USUARIO = "idUsuarioAutenticado";

    @Autowired
    private JwtService jwtService;

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String encabezado = request.getHeader("Authorization");
        if (encabezado == null || !encabezado.startsWith("Bearer ")) {
            filterChain.doFilter(request, response);
            return;
        }
        String token = encabezado.substring(7);
        if (jwtService.esTokenValido(token) && SecurityContextHolder.getContext().getAuthentication() == null) {
            Claims claims = jwtService.extraerClaims(token);
            String rol = claims.get("rol", String.class);
            if (rol != null) {
                UsernamePasswordAuthenticationToken autenticacion = new UsernamePasswordAuthenticationToken(
                        claims.getSubject(), null, List.of(new SimpleGrantedAuthority("ROLE_" + rol)));
                autenticacion.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
                SecurityContextHolder.getContext().setAuthentication(autenticacion);
                Object id = claims.get("id");
                if (id instanceof Number numero) {
                    request.setAttribute(ATRIBUTO_ID_USUARIO, numero.longValue());
                }
            }
        }
        filterChain.doFilter(request, response);
    }
}
