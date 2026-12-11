package com.poseidon.nauticaapi.client;

import com.poseidon.nauticaapi.dto.request.NuevoSocioRequest;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;

@FeignClient(name = "ms-seguridad")
public interface SeguridadClient {

    @GetMapping("/interno/usuarios/existe")
    boolean existeCorreo(@RequestParam("correo") String correo);

    @PostMapping("/interno/usuarios/socios")
    Long crearSocio(@RequestBody NuevoSocioRequest request);
}
