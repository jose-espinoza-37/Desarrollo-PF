package com.poseidon.nauticaapi.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;


@Embeddable
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Socio {

    @Column(name = "socio_id", nullable = false)
    private Long id;

    @Column(name = "socio_correo", nullable = false, length = 150)
    private String correo;

    @Column(name = "socio_nombres", nullable = false, length = 80)
    private String nombres;

    @Column(name = "socio_apellidos", nullable = false, length = 80)
    private String apellidos;
}
