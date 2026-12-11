package com.poseidon.nauticaapi.controller;

import com.poseidon.nauticaapi.dto.response.EventoResponse;
import com.poseidon.nauticaapi.entity.auditoria.Cambio;
import com.poseidon.nauticaapi.entity.auditoria.Evento;
import com.poseidon.nauticaapi.repository.auditoria.CambioRepository;
import com.poseidon.nauticaapi.repository.auditoria.EventoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/** Eventos de auditoría de este microservicio; ms-seguridad los consulta por Feign y los une. */
@RestController
@RequestMapping("/interno/auditoria")
public class InternoAuditoriaController {

    @Autowired
    private EventoRepository eventoRepository;
    @Autowired
    private CambioRepository cambioRepository;

    @GetMapping("/eventos")
    @Transactional(readOnly = true)
    public List<EventoResponse> eventos() {
        List<Evento> eventos = eventoRepository.findTop300ByOrderByIdEventoDesc();
        Map<Long, List<Cambio>> cambios = cambioRepository
                .findByEvento_IdEventoInOrderByIdCambio(eventos.stream().map(Evento::getIdEvento).toList())
                .stream()
                .collect(Collectors.groupingBy(c -> c.getEvento().getIdEvento()));
        return eventos.stream()
                .map(e -> EventoResponse.fromEntity(e, null, cambios.getOrDefault(e.getIdEvento(), List.of())))
                .toList();
    }
}
