package com.poseidon.nauticaapi.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;

import java.io.IOException;

/**
 * Rechaza las llamadas directas a /api/**: solo se atienden las que llegan por el API Gateway,
 * que agrega el encabezado X-Gateway-Request. Las rutas /interno/** son para Feign entre microservicios.
 */
@Component
public class GatewayRequestFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        String path = httpRequest.getRequestURI();
        if (path.startsWith("/api/")) {
            String gatewayHeader = httpRequest.getHeader("X-Gateway-Request");
            if (gatewayHeader == null || !gatewayHeader.equals("true")) {
                httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN,
                        "Acceso denegado: las peticiones deben pasar por el API Gateway.");
                return;
            }
        }
        chain.doFilter(request, response);
    }
}
