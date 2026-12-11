package com.poseidon.nauticaapi.client;

import com.poseidon.nauticaapi.entity.Socio;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

/** Cliente Feign hacia ms-seguridad para obtener los datos del socio. */
@FeignClient(name = "ms-seguridad")
public interface SeguridadClient {

    @GetMapping("/interno/usuarios/socio")
    Socio buscarSocio(@RequestParam("correo") String correo);
}
