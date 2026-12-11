package com.poseidon.nauticaapi.controller;

import com.poseidon.nauticaapi.dto.request.NuevoSocioRequest;
import com.poseidon.nauticaapi.dto.response.SocioResumenResponse;
import com.poseidon.nauticaapi.entity.Rol;
import com.poseidon.nauticaapi.entity.Usuario;
import com.poseidon.nauticaapi.exception.RecursoNoEncontradoException;
import com.poseidon.nauticaapi.repository.RolRepository;
import com.poseidon.nauticaapi.repository.UsuarioRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * API interna (no la publica el Gateway): la consumen ms-socios y ms-embarcaciones con Feign.
 */
@RestController
@RequestMapping("/interno/usuarios")
public class InternoUsuarioController {

    @Autowired
    private UsuarioRepository usuarioRepository;
    @Autowired
    private RolRepository rolRepository;

    /** ¿Ya existe un usuario con este correo? (HU08 y HU10) */
    @GetMapping("/existe")
    public boolean existe(@RequestParam String correo) {
        return usuarioRepository.existsByCorreo(correo);
    }

    /** Datos del socio para registrar su embarcación (HU11). */
    @GetMapping("/socio")
    public SocioResumenResponse socio(@RequestParam String correo) {
        Usuario u = usuarioRepository.findByCorreo(correo)
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe el usuario " + correo));
        return SocioResumenResponse.builder()
                .id(u.getId()).correo(u.getCorreo()).nombres(u.getNombres()).apellidos(u.getApellidos())
                .build();
    }

    /** Crea el usuario del nuevo socio al aprobar su solicitud (HU10). Devuelve su id. */
    @PostMapping("/socios")
    @Transactional
    public Long crearSocio(@RequestBody NuevoSocioRequest request) {
        if (usuarioRepository.existsByCorreo(request.getCorreo())) {
            throw new IllegalArgumentException("Ya existe un usuario con el correo " + request.getCorreo() + ".");
        }
        Usuario usuario = usuarioRepository.save(Usuario.builder()
                .nombres(request.getNombres())
                .apellidos(request.getApellidos())
                .correo(request.getCorreo())
                .password(request.getPasswordHash())
                .rol(rolRepository.findByCodigo(Rol.SOCIO)
                        .orElseThrow(() -> new IllegalStateException("No existe el rol SOCIO.")))
                .build());
        return usuario.getId();
    }
}
