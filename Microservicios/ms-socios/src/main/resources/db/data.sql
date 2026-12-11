-- ============================================================
--  DATOS INICIALES - NauticaApi (Club Náutico Poseidón)
--  Spring Boot ejecuta este script al iniciar, después de que
--  Hibernate crea las tablas (spring.sql.init.mode=always).
--  Todas las sentencias son idempotentes: se pueden ejecutar
--  muchas veces sin duplicar registros.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Catálogo de estados de la solicitud
-- ------------------------------------------------------------
INSERT INTO estado_solicitud (codigo, descripcion, orden) VALUES
    ('PENDIENTE',   'Pendiente de verificación', 1),
    ('VERIFICADA',  'Pendiente de aprobación',   2),
    ('NO_APTA',     'No apta (no pagador)',      3),
    ('APROBADA',    'Aprobada',                  4),
    ('DESAPROBADA', 'Desaprobada',               5)
ON CONFLICT (codigo) DO UPDATE
    SET descripcion = EXCLUDED.descripcion, orden = EXCLUDED.orden;

-- ------------------------------------------------------------
-- 2. Catálogo de clasificación de pago (verificación con otros clubes)
-- ------------------------------------------------------------
INSERT INTO clasificacion_pago (codigo, descripcion, detalle, apto, orden) VALUES
    ('PAGADOR',            'Pagador',            'Paga puntualmente. Pasa a aprobación del Jefe de Atención al Cliente.', TRUE,  1),
    ('PAGADOR_ESPORADICO', 'Pagador esporádico', 'Paga con atrasos. La solicitud queda como NO APTA.',                    FALSE, 2),
    ('RENUENTE',           'Renuente a pago',    'No paga sus obligaciones. La solicitud queda como NO APTA.',            FALSE, 3)
ON CONFLICT (codigo) DO UPDATE
    SET descripcion = EXCLUDED.descripcion, detalle = EXCLUDED.detalle,
        apto = EXCLUDED.apto, orden = EXCLUDED.orden;

-- Llaves foráneas de solicitudes_socio hacia los catálogos
ALTER TABLE solicitudes_socio DROP CONSTRAINT IF EXISTS fk_solicitud_estado;
ALTER TABLE solicitudes_socio ADD CONSTRAINT fk_solicitud_estado
    FOREIGN KEY (estado) REFERENCES estado_solicitud (codigo);
ALTER TABLE solicitudes_socio DROP CONSTRAINT IF EXISTS fk_solicitud_clasificacion;
ALTER TABLE solicitudes_socio ADD CONSTRAINT fk_solicitud_clasificacion
    FOREIGN KEY (clasificacion) REFERENCES clasificacion_pago (codigo);

-- Columna del formato antiguo de código de seguimiento (sprint 3)
ALTER TABLE solicitudes_socio DROP COLUMN IF EXISTS codigo_seguimiento;
UPDATE solicitudes_socio SET codigo = gen_random_uuid() WHERE codigo IS NULL;

-- ------------------------------------------------------------
-- 7. Solicitudes de ejemplo para el dashboard (180 postulantes, últimos 120 días)
--    Se generan una sola vez: si ya existen correos @demo.poseidon.pe no se vuelven a insertar.
-- ------------------------------------------------------------
INSERT INTO solicitudes_socio (
    codigo, nombres, apellidos, dni, fecha_nacimiento, correo, celular, direccion,
    posee_embarcacion, cantidad_embarcaciones, password_hash, estado, clasificacion,
    resultado_verificacion, motivo_desaprobacion, fecha_solicitud, fecha_verificacion,
    fecha_resolucion, verificado_por, resuelto_por)
SELECT
    gen_random_uuid(),
    b.nombre,
    b.apellido,
    b.dni,
    b.fecha_nacimiento,
    'postulante' || LPAD(CAST(b.g AS text), 3, '0') || '@demo.poseidon.pe',
    '9' || LPAD(CAST((b.g * 7919) % 100000000 AS text), 8, '0'),
    b.direccion,
    b.embarcaciones > 0,
    b.embarcaciones,
    '$2a$10$B0jA6.CLeBQj3x3RLqeXXOpR6sslfQAs/sfccYt6Ms1EtbR9DeZxW',
    b.estado,
    b.clasificacion,
    CASE b.clasificacion
        WHEN 'PAGADOR'            THEN 'Los clubes consultados confirman pagos puntuales de cuotas.'
        WHEN 'PAGADOR_ESPORADICO' THEN 'Un club consultado reporta pagos con atrasos frecuentes.'
        WHEN 'RENUENTE'           THEN 'Un club consultado reporta deuda impaga de más de 6 meses.'
    END,
    CASE WHEN b.estado = 'DESAPROBADA' THEN
        (ARRAY['Documento de identidad ilegible. Debe adjuntar copia legible del DNI.',
               'La dirección declarada no coincide con el recibo de servicios presentado.',
               'Falta la carta de presentación de dos socios del club.'])[1 + b.g % 3]
    END,
    b.fecha_solicitud,
    CASE WHEN b.clasificacion IS NOT NULL THEN b.fecha_solicitud + b.horas_verificacion END,
    CASE WHEN b.estado IN ('APROBADA', 'DESAPROBADA')
         THEN LEAST(b.fecha_solicitud + b.horas_verificacion + b.horas_resolucion, LOCALTIMESTAMP) END,
    CASE WHEN b.clasificacion IS NOT NULL THEN 'atencion@poseidon.pe' END,
    CASE WHEN b.estado IN ('APROBADA', 'DESAPROBADA') THEN 'gerente@poseidon.pe' END
FROM (
    SELECT a.*,
           CASE
               WHEN a.dias_atras <= 5 THEN 'PENDIENTE'
               WHEN a.clasif_base <> 'PAGADOR' THEN 'NO_APTA'
               WHEN a.dias_atras <= 14 THEN 'VERIFICADA'
               WHEN a.g % 7 = 0 THEN 'DESAPROBADA'
               ELSE 'APROBADA'
           END AS estado,
           CASE WHEN a.dias_atras <= 5 THEN NULL ELSE a.clasif_base END AS clasificacion,
           -- Verificar a un renuente o esporádico toma más llamadas a otros clubes
           MAKE_INTERVAL(hours => CASE a.clasif_base WHEN 'PAGADOR' THEN 4 + (a.g * 11) % 30
                                                     ELSE 20 + (a.g * 13) % 50 END) AS horas_verificacion,
           MAKE_INTERVAL(hours => 6 + (a.g * 17) % 90) AS horas_resolucion
    FROM (
        SELECT g,
               (ARRAY['Carlos','Lucía','Jorge','María','Andrés','Valeria','Ricardo','Daniela','Fernando','Camila',
                      'Miguel','Sofía','Luis','Gabriela','Pedro','Alejandra','Héctor','Paola','Raúl','Elena',
                      'Martín','Natalia','Óscar','Rosa','Iván','Patricia','Diego','Carmen','Javier','Silvia'])[1 + (g * 7) % 30] AS nombre,
               (ARRAY['Mendoza','Paredes','Salazar','Quispe','Torres','Gutiérrez','Flores','Rojas','Castillo','Vargas',
                      'Herrera','Morales','Ramírez','Núñez','Aguilar','Silva','Cárdenas','Espinoza','Navarro','Ponce'])[1 + (g * 3) % 20]
               || ' ' ||
               (ARRAY['Ríos','Soto','Vega','Huamán','Lazo','Pinto','Chávez','Medina','Ramos','León',
                      'Díaz','Cruz','Ortiz','Campos','Reyes','Romero','Loayza','Arias','Salas','Villanueva'])[1 + (g * 11) % 20] AS apellido,
               -- Tres postulantes no aptos vuelven a postular con el mismo DNI: alerta de doble inscripción
               CASE WHEN g IN (47, 97, 147) THEN CAST(41000000 + ((g - 30) * 104729) % 8999999 AS text)
                    ELSE CAST(41000000 + (g * 104729) % 8999999 AS text) END AS dni,
               DATE '1958-01-01' + (g * 2917) % 16000 AS fecha_nacimiento,
               (ARRAY['Av. La Marina','Jr. Los Pinos','Calle Las Gaviotas','Av. Costanera','Jr. Bolognesi','Av. Brasil'])[1 + g % 6]
               || ' ' || (100 + (g * 37) % 900) || ', ' ||
               (ARRAY['San Miguel','Miraflores','La Punta','Barranco','Chorrillos','San Isidro','Magdalena','Surco'])[1 + (g * 5) % 8]
               || ', Lima' AS direccion,
               -- Los postulantes de más edad suelen tener más embarcaciones
               CASE WHEN g % 4 = 0 THEN 0
                    ELSE 1 + (2026 - (1958 + ((g * 2917) % 16000) / 365)) / 18 + g % 2 END AS embarcaciones,
               CASE WHEN g % 10 IN (7, 8) THEN 'PAGADOR_ESPORADICO'
                    WHEN g % 10 = 9 OR g % 13 = 0 THEN 'RENUENTE'
                    ELSE 'PAGADOR' END AS clasif_base,
               CASE WHEN g IN (47, 97, 147) THEN g % 3 ELSE (g * 37) % 120 END AS dias_atras,
               -- Fecha y hora de registro: más solicitudes en horario de oficina
               LEAST(CAST(CURRENT_DATE - CASE WHEN g IN (47, 97, 147) THEN g % 3 ELSE (g * 37) % 120 END AS timestamp)
                   + MAKE_INTERVAL(hours => (ARRAY[8,9,9,10,10,10,11,11,12,13,14,15,15,16,16,17,18,19])[1 + (g * 5 + g / 4) % 18],
                                   mins  => (g * 13) % 60), LOCALTIMESTAMP) AS fecha_solicitud
        FROM generate_series(1, 180) AS g
    ) a
) b
WHERE NOT EXISTS (SELECT 1 FROM solicitudes_socio s WHERE s.correo LIKE '%@demo.poseidon.pe');

-- Datos de ejemplo del sprint 3: se reemplazan nombres de clubes reales por un texto genérico
UPDATE solicitudes_socio
SET resultado_verificacion = CASE clasificacion
        WHEN 'PAGADOR'            THEN 'Los clubes consultados confirman pagos puntuales de cuotas.'
        WHEN 'PAGADOR_ESPORADICO' THEN 'Un club consultado reporta pagos con atrasos frecuentes.'
        ELSE 'Un club consultado reporta deuda impaga de más de 6 meses.'
    END
WHERE resultado_verificacion LIKE '%Club Regatas Lima%'
   OR resultado_verificacion LIKE '%Club Náutico Ancón%';

