-- ============================================================
--  DATOS INICIALES - NauticaApi (Club Náutico Poseidón)
--  Spring Boot ejecuta este script al iniciar, después de que
--  Hibernate crea las tablas (spring.sql.init.mode=always).
--  Todas las sentencias son idempotentes: se pueden ejecutar
--  muchas veces sin duplicar registros.
-- ============================================================

-- ============================================================
--  SPRINT 4: EMBARCACIONES Y RADAS (HU11, HU12, HU13)
-- ============================================================

-- ------------------------------------------------------------
-- 8. Catálogos de embarcaciones
-- ------------------------------------------------------------
INSERT INTO tipo_embarcacion (codigo, descripcion, orden) VALUES
    ('MOTO_ACUATICA', 'Moto acuática', 1),
    ('BOTE',          'Bote',          2),
    ('LANCHA',        'Lancha',        3),
    ('VELERO',        'Velero',        4),
    ('CATAMARAN',     'Catamarán',     5),
    ('YATE',          'Yate',          6)
ON CONFLICT (codigo) DO UPDATE SET descripcion = EXCLUDED.descripcion, orden = EXCLUDED.orden;

INSERT INTO estado_embarcacion (codigo, descripcion, orden) VALUES
    ('PENDIENTE',  'Pendiente de verificación', 1),
    ('VERIFICADA', 'Verificada',                2),
    ('OBSERVADA',  'Observada',                 3)
ON CONFLICT (codigo) DO UPDATE SET descripcion = EXCLUDED.descripcion, orden = EXCLUDED.orden;

ALTER TABLE embarcaciones DROP CONSTRAINT IF EXISTS fk_embarcacion_tipo;
ALTER TABLE embarcaciones ADD CONSTRAINT fk_embarcacion_tipo
    FOREIGN KEY (tipo) REFERENCES tipo_embarcacion (codigo);
ALTER TABLE embarcaciones DROP CONSTRAINT IF EXISTS fk_embarcacion_estado;
ALTER TABLE embarcaciones ADD CONSTRAINT fk_embarcacion_estado
    FOREIGN KEY (estado) REFERENCES estado_embarcacion (codigo);

-- ------------------------------------------------------------
-- 9. Radas: muelle A (naves pequeñas), B (medianas) y C (grandes)
-- ------------------------------------------------------------
INSERT INTO radas (codigo, muelle, eslora_max, manga_max, calado_max, tarifa_mensual, estado)
SELECT 'A-' || LPAD(CAST(n AS text), 2, '0'), 'A',
       CASE WHEN n <= 5 THEN 8.00 ELSE 6.00 END,
       CASE WHEN n <= 5 THEN 3.00 ELSE 2.50 END,
       1.50,
       CASE WHEN n <= 5 THEN 380.00 ELSE 300.00 END,
       'LIBRE'
FROM generate_series(1, 10) AS n
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO radas (codigo, muelle, eslora_max, manga_max, calado_max, tarifa_mensual, estado)
SELECT 'B-' || LPAD(CAST(n AS text), 2, '0'), 'B',
       CASE WHEN n <= 4 THEN 15.00 ELSE 12.00 END,
       CASE WHEN n <= 4 THEN 5.00 ELSE 4.20 END,
       2.50,
       CASE WHEN n <= 4 THEN 820.00 ELSE 680.00 END,
       'LIBRE'
FROM generate_series(1, 10) AS n
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO radas (codigo, muelle, eslora_max, manga_max, calado_max, tarifa_mensual, estado)
SELECT 'C-' || LPAD(CAST(n AS text), 2, '0'), 'C',
       CASE WHEN n <= 2 THEN 30.00 ELSE 22.00 END,
       CASE WHEN n <= 2 THEN 8.00 ELSE 7.00 END,
       CASE WHEN n <= 2 THEN 4.00 ELSE 3.20 END,
       CASE WHEN n <= 2 THEN 1650.00 ELSE 1250.00 END,
       'LIBRE'
FROM generate_series(1, 6) AS n
ON CONFLICT (codigo) DO NOTHING;

-- ------------------------------------------------------------
-- 10. Embarcaciones de ejemplo (matrícula terminada en -DM). Se insertan una sola vez.
-- ------------------------------------------------------------
-- ------------------------------------------------------------
-- 10. Embarcaciones de ejemplo (matrícula terminada en -DM). Se insertan una sola vez.
--     Los datos del socio se guardan en la misma tabla (socio_id, socio_correo, ...):
--     cada microservicio tiene su propia base, por eso no hay llave foránea a usuarios.
-- ------------------------------------------------------------
-- Tres naves del socio de prueba (socio@poseidon.pe): verificada, observada y pendiente
INSERT INTO embarcaciones (socio_id, socio_correo, socio_nombres, socio_apellidos, nombre, matricula, tipo,
                           eslora, manga, calado, anio_fabricacion, estado, observaciones,
                           fecha_registro, fecha_verificacion, verificado_por)
SELECT 5, 'socio@poseidon.pe', 'Socio', 'De Prueba',
       v.nombre, v.matricula, v.tipo, v.eslora, v.manga, v.calado, v.anio, v.estado, v.observaciones,
       LOCALTIMESTAMP - MAKE_INTERVAL(days => v.dias),
       CASE WHEN v.estado <> 'PENDIENTE' THEN LOCALTIMESTAMP - MAKE_INTERVAL(days => v.dias - 1) END,
       CASE WHEN v.estado <> 'PENDIENTE' THEN 'navieros@poseidon.pe' END
FROM (VALUES
        ('Gaviota II',   'CO-48213-DM', 'VELERO', 11.40, 3.80, 1.90, 2015, 'VERIFICADA', NULL, 20),
        ('Brisa Marina', 'CO-50921-DM', 'LANCHA',  7.60, 2.80, 0.90, 2019, 'OBSERVADA',
         'La matrícula registrada en Capitanías termina en -RE. Adjunta el certificado de matrícula vigente.', 6),
        ('Delfín',       'CO-51377-DM', 'BOTE',    5.20, 2.10, 0.60, 2021, 'PENDIENTE', NULL, 1)
     ) AS v (nombre, matricula, tipo, eslora, manga, calado, anio, estado, observaciones, dias)
WHERE NOT EXISTS (SELECT 1 FROM embarcaciones e WHERE e.matricula LIKE 'CO-%-DM');

-- 45 naves de socios de ejemplo (para el plano de radas y la bandeja de verificación)
INSERT INTO embarcaciones (socio_id, socio_correo, socio_nombres, socio_apellidos, nombre, matricula, tipo,
                           eslora, manga, calado, anio_fabricacion, estado, observaciones,
                           fecha_registro, fecha_verificacion, verificado_por)
SELECT 1000 + b.rn,
       'socio' || LPAD(CAST(b.rn AS text), 3, '0') || '@demo.poseidon.pe',
       (ARRAY['Carlos','María','José','Lucía','Jorge','Ana','Luis','Rosa','Miguel','Carmen','Pedro','Elena','Raúl','Sofía','Diego'])[1 + b.rn % 15],
       (ARRAY['Quispe','Flores','Rojas','Torres','Vargas','Castillo','Ramos','Mendoza','Chávez','Herrera'])[1 + (b.rn * 7) % 10],
       (ARRAY['Albatros','Pelícano','Neptuno','Marea Alta','Estrella del Sur','Coral','Tritón','Poseidón Jr',
              'Ola Azul','Cormorán','Viento Norte','Lobo de Mar','Andrea','Sirena','Ancla Dorada'])[1 + b.rn % 15]
           || ' ' || (ARRAY['I','II','III'])[1 + (b.rn / 15) % 3],
       'PL-' || LPAD(CAST(30000 + b.rn * 457 AS text), 5, '0') || '-DM',
       b.tipo, b.eslora, b.manga, b.calado,
       2000 + b.rn % 24,
       b.estado,
       CASE WHEN b.estado = 'OBSERVADA' THEN
           (ARRAY['El certificado de navegabilidad está vencido. Adjunta el certificado renovado.',
                  'La eslora declarada no coincide con el registro de Capitanías. Corrige la medida.'])[1 + b.rn % 2]
       END,
       b.fecha_registro,
       CASE WHEN b.estado <> 'PENDIENTE' THEN b.fecha_registro + MAKE_INTERVAL(hours => CAST(12 + b.rn % 30 AS integer)) END,
       CASE WHEN b.estado <> 'PENDIENTE' THEN 'navieros@poseidon.pe' END
FROM (
    SELECT a.*,
           CASE a.tipo WHEN 'MOTO_ACUATICA' THEN 3.20 WHEN 'BOTE' THEN 5.40 WHEN 'LANCHA' THEN 7.50
                       WHEN 'VELERO' THEN 11.20 WHEN 'CATAMARAN' THEN 12.40 ELSE 18.60 END + (a.rn % 3) * 0.10 AS eslora,
           CASE a.tipo WHEN 'MOTO_ACUATICA' THEN 1.20 WHEN 'BOTE' THEN 2.10 WHEN 'LANCHA' THEN 2.70
                       WHEN 'VELERO' THEN 3.70 WHEN 'CATAMARAN' THEN 6.20 ELSE 5.40 END AS manga,
           CASE a.tipo WHEN 'MOTO_ACUATICA' THEN 0.40 WHEN 'BOTE' THEN 0.60 WHEN 'LANCHA' THEN 0.90
                       WHEN 'VELERO' THEN 1.90 WHEN 'CATAMARAN' THEN 1.20 ELSE 2.40 END AS calado,
           CASE WHEN a.rn % 7 = 0 THEN 'OBSERVADA'
                WHEN a.rn % 7 IN (1, 2) THEN 'PENDIENTE'
                ELSE 'VERIFICADA' END AS estado
    FROM (
        SELECT g AS rn,
               LOCALTIMESTAMP - MAKE_INTERVAL(days => 100 - g * 2) AS fecha_registro,
               (ARRAY['MOTO_ACUATICA','BOTE','LANCHA','LANCHA','VELERO','VELERO','CATAMARAN','YATE'])[1 + g % 8] AS tipo
        FROM generate_series(1, 45) AS g
    ) a
) b
WHERE NOT EXISTS (SELECT 1 FROM embarcaciones e WHERE e.matricula LIKE 'PL-%-DM');

-- Asignación inicial: la nave verificada más grande va a la rada más grande de su muelle donde quepa.
-- Una de cada cinco naves verificadas queda "por asignar" para la demostración de HU13.
WITH naves AS (
    SELECT e.id, e.eslora, e.manga, e.calado,
           CASE WHEN e.eslora <= 8 AND e.manga <= 3 AND e.calado <= 1.5 THEN 'A'
                WHEN e.eslora <= 15 AND e.manga <= 5 AND e.calado <= 2.5 THEN 'B'
                ELSE 'C' END AS muelle,
           ROW_NUMBER() OVER (ORDER BY e.id) AS orden
    FROM embarcaciones e
    WHERE e.estado = 'VERIFICADA' AND e.rada_id IS NULL AND e.matricula LIKE '%-DM'
), candidatas AS (
    SELECT n.*, ROW_NUMBER() OVER (PARTITION BY n.muelle ORDER BY n.eslora DESC, n.id) AS puesto
    FROM naves n
    WHERE n.orden % 5 <> 0
), radas_libres AS (
    SELECT r.*, ROW_NUMBER() OVER (PARTITION BY r.muelle ORDER BY r.eslora_max DESC, r.codigo) AS puesto
    FROM radas r
    WHERE r.estado = 'LIBRE'
)
INSERT INTO asignaciones_rada (rada_id, embarcacion_id, fecha_asignacion, asignado_por, activa)
SELECT r.id, c.id, LOCALTIMESTAMP - MAKE_INTERVAL(days => CAST(10 + c.id % 40 AS integer)), 'navieros@poseidon.pe', TRUE
FROM candidatas c
JOIN radas_libres r ON r.muelle = c.muelle AND r.puesto = c.puesto
WHERE r.eslora_max >= c.eslora AND r.manga_max >= c.manga AND r.calado_max >= c.calado
  AND NOT EXISTS (SELECT 1 FROM asignaciones_rada);

UPDATE embarcaciones e
SET rada_id = a.rada_id
FROM asignaciones_rada a
WHERE a.embarcacion_id = e.id AND a.activa AND e.rada_id IS NULL;

UPDATE radas r
SET estado = 'OCUPADA'
WHERE EXISTS (SELECT 1 FROM asignaciones_rada a WHERE a.rada_id = r.id AND a.activa)
  AND r.estado <> 'OCUPADA';
