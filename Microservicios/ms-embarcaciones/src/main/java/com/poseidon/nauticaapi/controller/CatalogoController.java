package com.poseidon.nauticaapi.controller;

import com.poseidon.nauticaapi.entity.EstadoEmbarcacion;
import com.poseidon.nauticaapi.entity.TipoEmbarcacion;
import com.poseidon.nauticaapi.repository.EstadoEmbarcacionRepository;
import com.poseidon.nauticaapi.repository.TipoEmbarcacionRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/** Catálogos de embarcaciones: tipos y estados. */
@RestController
@RequestMapping("/api/catalogos")
public class CatalogoController {

    @Autowired
    private TipoEmbarcacionRepository tipoRepository;
    @Autowired
    private EstadoEmbarcacionRepository estadoRepository;

    @GetMapping("/tipos-embarcacion")
    public ResponseEntity<List<TipoEmbarcacion>> tipos() {
        return ResponseEntity.ok(tipoRepository.findAllByOrderByOrden());
    }

    @GetMapping("/estados-embarcacion")
    public ResponseEntity<List<EstadoEmbarcacion>> estados() {
        return ResponseEntity.ok(estadoRepository.findAllByOrderByOrden());
    }
}
