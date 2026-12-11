package com.poseidon.nauticaapi.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Datos básicos del socio que necesita ms-embarcaciones. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SocioResumenResponse {
    private Long id;
    private String correo;
    private String nombres;
    private String apellidos;
}
