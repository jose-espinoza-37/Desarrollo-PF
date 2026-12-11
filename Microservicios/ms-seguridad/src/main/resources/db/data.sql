-- ============================================================
--  DATOS INICIALES - NauticaApi (Club Náutico Poseidón)
--  Spring Boot ejecuta este script al iniciar, después de que
--  Hibernate crea las tablas (spring.sql.init.mode=always).
--  Todas las sentencias son idempotentes: se pueden ejecutar
--  muchas veces sin duplicar registros.
-- ============================================================

-- ------------------------------------------------------------
-- 3. Módulos del menú dinámico
-- ------------------------------------------------------------
INSERT INTO modulos (codigo, nombre, ruta, icono, orden, activo) VALUES
    ('DASHBOARD',             'Dashboard',             '/panel/dashboard',             'bi-graph-up',        1, TRUE),
    ('SOLICITUDES_VERIFICAR', 'Verificar solicitudes', '/panel/solicitudes/verificar', 'bi-clipboard-check', 2, TRUE),
    ('SOLICITUDES_APROBAR',   'Aprobar solicitudes',   '/panel/solicitudes/aprobar',   'bi-check2-circle',   3, TRUE),
    ('AUDITORIA',             'Auditoría',             '/panel/auditoria',             'bi-shield-check',    4, TRUE),
    ('MIS_EMBARCACIONES',     'Mis embarcaciones',     '/panel/mis-embarcaciones',     'bi-water',           5, TRUE),
    ('EMBARCACIONES_VERIFICAR','Verificar embarcaciones','/panel/embarcaciones/verificar','bi-patch-check',   6, TRUE),
    ('RADAS',                 'Asignar radas',         '/panel/radas',                 'bi-signpost-split',  7, TRUE),
    ('PERFIL',                'Mi perfil',             '/panel/perfil',                'bi-person-circle',   9, TRUE)
ON CONFLICT (codigo) DO NOTHING;

-- ------------------------------------------------------------
-- 4. Roles (perfiles de usuario)
-- ------------------------------------------------------------
INSERT INTO roles (codigo, nombre, activo) VALUES
    ('GERENTE',            'Gerente General',     TRUE),
    ('ATENCION_CLIENTE',   'Atención al Cliente', TRUE),
    ('SERVICIOS_NAVIEROS', 'Servicios Navieros',  TRUE),
    ('ADMINISTRACION',     'Administración',      TRUE),
    ('SOCIO',              'Socio',               TRUE)
ON CONFLICT (codigo) DO NOTHING;

-- ------------------------------------------------------------
-- 5. Módulos asignados a cada rol
-- ------------------------------------------------------------
INSERT INTO rol_modulo (rol_id, modulo_id)
SELECT r.id, m.id
FROM (VALUES
        ('GERENTE', 'DASHBOARD'), ('GERENTE', 'SOLICITUDES_VERIFICAR'), ('GERENTE', 'SOLICITUDES_APROBAR'),
        ('GERENTE', 'AUDITORIA'), ('GERENTE', 'PERFIL'),
        ('ATENCION_CLIENTE', 'SOLICITUDES_VERIFICAR'), ('ATENCION_CLIENTE', 'SOLICITUDES_APROBAR'),
        ('ATENCION_CLIENTE', 'PERFIL'),
        ('GERENTE', 'EMBARCACIONES_VERIFICAR'), ('GERENTE', 'RADAS'),
        ('SERVICIOS_NAVIEROS', 'EMBARCACIONES_VERIFICAR'), ('SERVICIOS_NAVIEROS', 'RADAS'),
        ('SERVICIOS_NAVIEROS', 'PERFIL'),
        ('ADMINISTRACION', 'DASHBOARD'), ('ADMINISTRACION', 'PERFIL'),
        ('SOCIO', 'MIS_EMBARCACIONES'), ('SOCIO', 'PERFIL')
     ) AS v (rol, modulo)
JOIN roles r ON r.codigo = v.rol
JOIN modulos m ON m.codigo = v.modulo
WHERE NOT EXISTS (SELECT 1 FROM rol_modulo x WHERE x.rol_id = r.id AND x.modulo_id = m.id);

-- ------------------------------------------------------------
-- 6. Usuarios de prueba (contraseña: Poseidon2026, encriptada con BCrypt)
-- ------------------------------------------------------------
INSERT INTO usuarios (nombres, apellidos, correo, password, rol_id, activo, fecha_creacion)
SELECT v.nombres, v.apellidos, v.correo,
       '$2a$10$B0jA6.CLeBQj3x3RLqeXXOpR6sslfQAs/sfccYt6Ms1EtbR9DeZxW',
       r.id, TRUE, NOW()
FROM (VALUES
        ('Gerente',   'General',        'gerente@poseidon.pe',        'GERENTE'),
        ('Atención',  'Cliente',        'atencion@poseidon.pe',       'ATENCION_CLIENTE'),
        ('Servicios', 'Navieros',       'navieros@poseidon.pe',       'SERVICIOS_NAVIEROS'),
        ('Personal',  'Administración', 'administracion@poseidon.pe', 'ADMINISTRACION'),
        ('Socio',     'De Prueba',      'socio@poseidon.pe',          'SOCIO')
     ) AS v (nombres, apellidos, correo, rol)
JOIN roles r ON r.codigo = v.rol
WHERE NOT EXISTS (SELECT 1 FROM usuarios u WHERE u.correo = v.correo);

