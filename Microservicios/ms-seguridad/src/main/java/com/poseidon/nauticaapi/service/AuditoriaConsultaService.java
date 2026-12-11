package com.poseidon.nauticaapi.service;

import com.poseidon.nauticaapi.client.EmbarcacionesClient;
import com.poseidon.nauticaapi.client.SociosClient;
import com.poseidon.nauticaapi.dto.response.EventoResponse;
import com.poseidon.nauticaapi.entity.Usuario;
import com.poseidon.nauticaapi.entity.auditoria.Cambio;
import com.poseidon.nauticaapi.entity.auditoria.Evento;
import com.poseidon.nauticaapi.repository.UsuarioRepository;
import com.poseidon.nauticaapi.repository.auditoria.CambioRepository;
import com.poseidon.nauticaapi.repository.auditoria.EventoRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.function.Supplier;
import java.util.stream.Collectors;

/**
 * Bitácora consolidada: une los eventos de ms-seguridad con los de ms-socios y ms-embarcaciones
 * (consultados por Feign) y completa el correo del responsable con la tabla de usuarios.
 */
@Service
@Transactional(readOnly = true)
public class AuditoriaConsultaService {

    private static final Logger log = LoggerFactory.getLogger(AuditoriaConsultaService.class);

    @Autowired
    private EventoRepository eventoRepository;
    @Autowired
    private CambioRepository cambioRepository;
    @Autowired
    private UsuarioRepository usuarioRepository;
    @Autowired
    private SociosClient sociosClient;
    @Autowired
    private EmbarcacionesClient embarcacionesClient;

    public List<EventoResponse> listarEventos() {
        Map<Long, String> correos = usuarioRepository.findAll().stream()
                .collect(Collectors.toMap(Usuario::getId, Usuario::getCorreo, (a, b) -> a));

        List<EventoResponse> todos = new ArrayList<>(eventosPropios());
        todos.addAll(remotos("ms-socios", sociosClient::eventosAuditoria));
        todos.addAll(remotos("ms-embarcaciones", embarcacionesClient::eventosAuditoria));

        todos.forEach(e -> e.setUsuario(correos.getOrDefault(e.getIdUsuario(), "anónimo")));
        return todos.stream()
                .sorted(Comparator.comparing(EventoResponse::getFechaEvento,
                        Comparator.nullsLast(Comparator.reverseOrder())))
                .limit(300)
                .toList();
    }

    private List<EventoResponse> eventosPropios() {
        List<Evento> eventos = eventoRepository.findTop300ByOrderByIdEventoDesc();
        Map<Long, List<Cambio>> cambios = cambioRepository
                .findByEvento_IdEventoInOrderByIdCambio(eventos.stream().map(Evento::getIdEvento).toList())
                .stream()
                .collect(Collectors.groupingBy(c -> c.getEvento().getIdEvento()));
        return eventos.stream()
                .map(e -> EventoResponse.fromEntity(e, null, cambios.getOrDefault(e.getIdEvento(), List.of())))
                .toList();
    }

    /** Si un microservicio no responde, la bitácora se muestra igual con los demás. */
    private List<EventoResponse> remotos(String servicio, Supplier<List<EventoResponse>> consulta) {
        try {
            return consulta.get();
        } catch (Exception e) {
            log.warn("No se pudo consultar la auditoría de {}: {}", servicio, e.getMessage());
            return List.of();
        }
    }
}
