package com.poseidon.nauticaapi.dto.request;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Datos que envía ms-socios al aprobar una solicitud (HU10). La contraseña ya viene encriptada. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class NuevoSocioRequest {
    private String nombres;
    private String apellidos;
    private String correo;
    private String passwordHash;
}
