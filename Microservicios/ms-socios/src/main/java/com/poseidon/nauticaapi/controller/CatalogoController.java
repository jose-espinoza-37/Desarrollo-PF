package com.poseidon.nauticaapi.controller;

import com.poseidon.nauticaapi.entity.ClasificacionPago;
import com.poseidon.nauticaapi.entity.EstadoSolicitud;
import com.poseidon.nauticaapi.repository.ClasificacionPagoRepository;
import com.poseidon.nauticaapi.repository.EstadoSolicitudRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/** Catálogos de la solicitud: estados y clasificación de pago. */
@RestController
@RequestMapping("/api/catalogos")
public class CatalogoController {

    @Autowired
    private EstadoSolicitudRepository estadoRepository;
    @Autowired
    private ClasificacionPagoRepository clasificacionRepository;

    @GetMapping("/estados")
    public ResponseEntity<List<EstadoSolicitud>> estados() {
        return ResponseEntity.ok(estadoRepository.findAllByOrderByOrden());
    }

    @GetMapping("/clasificaciones")
    public ResponseEntity<List<ClasificacionPago>> clasificaciones() {
        return ResponseEntity.ok(clasificacionRepository.findAllByOrderByOrden());
    }
}
