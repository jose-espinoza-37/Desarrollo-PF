package com.poseidon.nauticaapi.client;

import com.poseidon.nauticaapi.dto.response.EventoResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.List;

/** Cliente Feign hacia ms-socios (Eureka resuelve la dirección). */
@FeignClient(name = "ms-socios")
public interface SociosClient {

    @GetMapping("/interno/auditoria/eventos")
    List<EventoResponse> eventosAuditoria();
}
