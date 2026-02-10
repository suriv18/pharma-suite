i-- ===============================================================================
-- PHARMA SUITE - SCRIPT DE VALIDACIÓN DEL ESQUEMA
-- Descripción: Pruebas y validaciones del esquema de base de datos
-- Base de Datos: Oracle 19c / PostgreSQL
-- Versión: 1.0
-- Fecha: 2026-02-08
-- ===============================================================================

-- ===============================================================================
-- SECCIÓN 1: VALIDACIÓN DE TABLAS
-- Descripción: Verificar que todas las tablas fueron creadas correctamente
-- ===============================================================================

-- Listar todas las tablas creadas
SELECT table_name, num_rows
FROM user_tables
WHERE table_name IN (
    'USERS', 'ROLES', 'USER_ROLE', 'PERMISOS', 'ROLE_PERMISO',
    'SUCURSALES', 'USER_SUCURSAL', 'AUDITORIA_LOGIN'
)
ORDER BY table_name;

-- Verificar constraints por tabla
SELECT table_name, constraint_name, constraint_type, status
FROM user_constraints
WHERE table_name IN (
    'USERS', 'ROLES', 'USER_ROLE', 'PERMISOS', 'ROLE_PERMISO',
    'SUCURSALES', 'USER_SUCURSAL', 'AUDITORIA_LOGIN'
)
ORDER BY table_name, constraint_type;

-- Verificar índices creados
SELECT table_name, index_name, uniqueness, status
FROM user_indexes
WHERE table_name IN (
    'USERS', 'ROLES', 'USER_ROLE', 'PERMISOS', 'ROLE_PERMISO',
    'SUCURSALES', 'USER_SUCURSAL', 'AUDITORIA_LOGIN'
)
ORDER BY table_name, index_name;

-- ===============================================================================
-- SECCIÓN 2: VALIDACIÓN DE DATOS INICIALES
-- Descripción: Verificar que los datos iniciales fueron insertados correctamente
-- ===============================================================================

-- Verificar usuario administrador
SELECT user_id, username, email, estado, email_verificado
FROM users
WHERE username = 'admin';

-- Verificar roles del sistema
SELECT role_id, codigo, nombre, nivel_jerarquia, es_sistema, estado
FROM roles
ORDER BY nivel_jerarquia;

-- Verificar asignación de rol al admin
SELECT ur.user_role_id, u.username, r.codigo, ur.estado, ur.fecha_vigencia_desde
FROM user_role ur
JOIN users u ON ur.user_id = u.user_id
JOIN roles r ON ur.role_id = r.role_id
WHERE u.username = 'admin';

-- Verificar permisos creados
SELECT permiso_id, codigo, modulo, recurso, accion, estado
FROM permisos
ORDER BY modulo, recurso, accion;

-- Verificar asignación de permisos al rol SUPER_ADMIN
SELECT r.codigo AS rol, p.codigo AS permiso, rp.es_concedido
FROM role_permiso rp
JOIN roles r ON rp.role_id = r.role_id
JOIN permisos p ON rp.permiso_id = p.permiso_id
WHERE r.codigo = 'SUPER_ADMIN';

-- Verificar sucursal principal
SELECT sucursal_id, codigo, nombre, tipo_establecimiento, es_principal, estado
FROM sucursales
WHERE codigo = 'SUC-001';

-- Verificar asignación de sucursal al admin
SELECT us.user_sucursal_id, u.username, s.codigo, s.nombre, us.es_sucursal_defecto, us.estado
FROM user_sucursal us
JOIN users u ON us.user_id = u.user_id
JOIN sucursales s ON us.sucursal_id = s.sucursal_id
WHERE u.username = 'admin';

-- ===============================================================================
-- SECCIÓN 3: PRUEBAS DE CONSULTAS COMUNES
-- Descripción: Probar las consultas más comunes del sistema
-- ===============================================================================

-- PRUEBA 1: Obtener todos los roles de un usuario con vigencia activa
SELECT
    u.username,
    r.codigo AS rol_codigo,
    r.nombre AS rol_nombre,
    ur.estado,
    ur.fecha_vigencia_desde,
    ur.fecha_vigencia_hasta
FROM users u
JOIN user_role ur ON u.user_id = ur.user_id
JOIN roles r ON ur.role_id = r.role_id
WHERE u.username = 'admin'
  AND ur.estado = 'ACTIVO'
  AND ur.fecha_vigencia_desde <= CURRENT_DATE
  AND (ur.fecha_vigencia_hasta IS NULL OR ur.fecha_vigencia_hasta >= CURRENT_DATE);

-- PRUEBA 2: Obtener todos los permisos de un usuario
SELECT DISTINCT
    u.username,
    p.codigo AS permiso_codigo,
    p.modulo,
    p.recurso,
    p.accion,
    r.codigo AS rol_codigo
FROM users u
JOIN user_role ur ON u.user_id = ur.user_id
JOIN roles r ON ur.role_id = r.role_id
JOIN role_permiso rp ON r.role_id = rp.role_id
JOIN permisos p ON rp.permiso_id = p.permiso_id
WHERE u.username = 'admin'
  AND ur.estado = 'ACTIVO'
  AND rp.es_concedido = '1'
  AND p.estado = 'ACTIVO'
ORDER BY p.modulo, p.recurso, p.accion;

-- PRUEBA 3: Obtener sucursales asignadas a un usuario
SELECT
    u.username,
    s.codigo AS sucursal_codigo,
    s.nombre AS sucursal_nombre,
    s.tipo_establecimiento,
    us.es_sucursal_defecto,
    us.estado
FROM users u
JOIN user_sucursal us ON u.user_id = us.user_id
JOIN sucursales s ON us.sucursal_id = s.sucursal_id
WHERE u.username = 'admin'
  AND us.estado = 'ACTIVO'
  AND us.fecha_vigencia_desde <= CURRENT_DATE
  AND (us.fecha_vigencia_hasta IS NULL OR us.fecha_vigencia_hasta >= CURRENT_DATE);

-- PRUEBA 4: Verificar jerarquía de roles
SELECT
    r.codigo,
    r.nombre,
    r.nivel_jerarquia,
    rp.codigo AS rol_padre_codigo,
    rp.nombre AS rol_padre_nombre
FROM roles r
LEFT JOIN roles rp ON r.role_padre_id = rp.role_id
WHERE r.estado = 'ACTIVO'
ORDER BY r.nivel_jerarquia;

-- PRUEBA 5: Contar usuarios por estado
SELECT estado, COUNT(*) AS total_usuarios
FROM users
GROUP BY estado
ORDER BY total_usuarios DESC;

-- PRUEBA 6: Contar roles asignados por usuario
SELECT
    u.username,
    u.nombres || ' ' || u.apellido_paterno AS nombre_completo,
    COUNT(ur.role_id) AS total_roles
FROM users u
LEFT JOIN user_role ur ON u.user_id = ur.user_id AND ur.estado = 'ACTIVO'
WHERE u.estado = 'ACTIVO'
GROUP BY u.username, u.nombres, u.apellido_paterno
ORDER BY total_roles DESC;

-- PRUEBA 7: Listar permisos por módulo
SELECT
    modulo,
    COUNT(*) AS total_permisos,
    COUNT(DISTINCT recurso) AS total_recursos
FROM permisos
WHERE estado = 'ACTIVO'
GROUP BY modulo
ORDER BY modulo;

-- PRUEBA 8: Sucursales activas por tipo
SELECT
    tipo_establecimiento,
    COUNT(*) AS total_sucursales,
    SUM(CASE WHEN es_principal = '1' THEN 1 ELSE 0 END) AS total_principales
FROM sucursales
WHERE estado = 'ACTIVO'
GROUP BY tipo_establecimiento
ORDER BY total_sucursales DESC;

-- ===============================================================================
-- SECCIÓN 4: PRUEBAS DE INTEGRIDAD REFERENCIAL
-- Descripción: Verificar que las foreign keys funcionan correctamente
-- ===============================================================================

-- Intentar insertar user_role con user_id inexistente (debe fallar)
-- Este comando debe fallar con error de integridad referencial
-- INSERT INTO user_role (user_role_id, user_id, role_id, fecha_vigencia_desde, estado, asignado_por)
-- VALUES ('TEST-001', 'USER-INEXISTENTE', 'ROLE-001', CURRENT_DATE, 'ACTIVO', 'SYSTEM-ADMIN-UUID-001');

-- Verificar que no se puedan duplicar usuarios con mismo username
-- Este comando debe fallar con error de unique constraint
-- INSERT INTO users (user_id, username, email, password_hash, nombres, apellido_paterno, tipo_documento, numero_documento, estado, created_by)
-- VALUES ('TEST-002', 'admin', 'otro@email.com', 'hash', 'Test', 'Usuario', 'DNI', '99999999', 'ACTIVO', 'SYSTEM-ADMIN-UUID-001');

-- Verificar que no se puedan duplicar roles con mismo código
-- Este comando debe fallar con error de unique constraint
-- INSERT INTO roles (role_id, codigo, nombre, nivel_jerarquia, estado, created_by)
-- VALUES ('TEST-003', 'SUPER_ADMIN', 'Otro Super Admin', 1, 'ACTIVO', 'SYSTEM-ADMIN-UUID-001');

-- ===============================================================================
-- SECCIÓN 5: PRUEBAS DE CONSTRAINTS CHECK
-- Descripción: Verificar que los constraints check funcionan correctamente
-- ===============================================================================

-- Intentar insertar usuario con estado inválido (debe fallar)
-- INSERT INTO users (user_id, username, email, password_hash, nombres, apellido_paterno, tipo_documento, numero_documento, estado, created_by)
-- VALUES ('TEST-004', 'test1', 'test1@email.com', 'hash', 'Test', 'Usuario', 'DNI', '88888888', 'ESTADO_INVALIDO', 'SYSTEM-ADMIN-UUID-001');

-- Intentar insertar rol con nivel de jerarquía inválido (debe fallar)
-- INSERT INTO roles (role_id, codigo, nombre, nivel_jerarquia, estado, created_by)
-- VALUES ('TEST-005', 'TEST_ROLE', 'Rol de Prueba', 99, 'ACTIVO', 'SYSTEM-ADMIN-UUID-001');

-- Intentar insertar permiso con acción inválida (debe fallar)
-- INSERT INTO permisos (permiso_id, codigo, nombre, modulo, recurso, accion, created_by)
-- VALUES ('TEST-006', 'TEST.PERMISO.ACCION', 'Test Permiso', 'TEST', 'RECURSO', 'ACCION_INVALIDA', 'SYSTEM-ADMIN-UUID-001');

-- ===============================================================================
-- SECCIÓN 6: PRUEBAS DE PERFORMANCE
-- Descripción: Verificar que los índices están mejorando el performance
-- ===============================================================================

-- Analizar plan de ejecución para búsqueda de usuario por username
EXPLAIN PLAN FOR
SELECT * FROM users WHERE username = 'admin';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Analizar plan de ejecución para búsqueda de permisos de usuario
EXPLAIN PLAN FOR
SELECT DISTINCT p.*
FROM users u
JOIN user_role ur ON u.user_id = ur.user_id
JOIN role_permiso rp ON ur.role_id = rp.role_id
JOIN permisos p ON rp.permiso_id = p.permiso_id
WHERE u.username = 'admin'
  AND ur.estado = 'ACTIVO'
  AND rp.es_concedido = '1';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- ===============================================================================
-- SECCIÓN 7: ESTADÍSTICAS GENERALES
-- Descripción: Resumen general del estado del esquema
-- ===============================================================================

-- Resumen de tablas y registros
SELECT
    'USERS' AS tabla, COUNT(*) AS total_registros FROM users
UNION ALL
SELECT 'ROLES', COUNT(*) FROM roles
UNION ALL
SELECT 'USER_ROLE', COUNT(*) FROM user_role
UNION ALL
SELECT 'PERMISOS', COUNT(*) FROM permisos
UNION ALL
SELECT 'ROLE_PERMISO', COUNT(*) FROM role_permiso
UNION ALL
SELECT 'SUCURSALES', COUNT(*) FROM sucursales
UNION ALL
SELECT 'USER_SUCURSAL', COUNT(*) FROM user_sucursal
UNION ALL
SELECT 'AUDITORIA_LOGIN', COUNT(*) FROM auditoria_login
ORDER BY tabla;

-- Resumen de constraints por tipo
SELECT
    constraint_type,
    COUNT(*) AS total_constraints
FROM user_constraints
WHERE table_name IN (
    'USERS', 'ROLES', 'USER_ROLE', 'PERMISOS', 'ROLE_PERMISO',
    'SUCURSALES', 'USER_SUCURSAL', 'AUDITORIA_LOGIN'
)
GROUP BY constraint_type
ORDER BY total_constraints DESC;

-- Resumen de índices
SELECT
    COUNT(*) AS total_indices,
    SUM(CASE WHEN uniqueness = 'UNIQUE' THEN 1 ELSE 0 END) AS indices_unicos,
    SUM(CASE WHEN uniqueness = 'NONUNIQUE' THEN 1 ELSE 0 END) AS indices_no_unicos
FROM user_indexes
WHERE table_name IN (
    'USERS', 'ROLES', 'USER_ROLE', 'PERMISOS', 'ROLE_PERMISO',
    'SUCURSALES', 'USER_SUCURSAL', 'AUDITORIA_LOGIN'
);

-- ===============================================================================
-- SECCIÓN 8: CONSULTAS DE SEGURIDAD
-- Descripción: Consultas útiles para auditoría y seguridad
-- ===============================================================================

-- Usuarios bloqueados o suspendidos
SELECT
    username,
    email,
    estado,
    intentos_fallidos,
    fecha_ultimo_acceso
FROM users
WHERE estado IN ('BLOQUEADO', 'SUSPENDIDO')
ORDER BY fecha_ultimo_acceso DESC;

-- Usuarios con email no verificado
SELECT
    username,
    email,
    email_verificado,
    created_at
FROM users
WHERE email_verificado = '0'
  AND estado = 'ACTIVO'
ORDER BY created_at DESC;

-- Roles sin permisos asignados
SELECT
    r.codigo,
    r.nombre,
    COUNT(rp.permiso_id) AS total_permisos
FROM roles r
LEFT JOIN role_permiso rp ON r.role_id = rp.role_id AND rp.es_concedido = '1'
WHERE r.estado = 'ACTIVO'
GROUP BY r.codigo, r.nombre
HAVING COUNT(rp.permiso_id) = 0
ORDER BY r.codigo;

-- Usuarios sin roles asignados
SELECT
    u.username,
    u.email,
    u.estado,
    COUNT(ur.role_id) AS total_roles
FROM users u
LEFT JOIN user_role ur ON u.user_id = ur.user_id AND ur.estado = 'ACTIVO'
WHERE u.estado = 'ACTIVO'
GROUP BY u.username, u.email, u.estado
HAVING COUNT(ur.role_id) = 0
ORDER BY u.username;

-- Usuarios sin sucursales asignadas
SELECT
    u.username,
    u.email,
    u.estado,
    COUNT(us.sucursal_id) AS total_sucursales
FROM users u
LEFT JOIN user_sucursal us ON u.user_id = us.user_id AND us.estado = 'ACTIVO'
WHERE u.estado = 'ACTIVO'
GROUP BY u.username, u.email, u.estado
HAVING COUNT(us.sucursal_id) = 0
ORDER BY u.username;

-- ===============================================================================
-- SECCIÓN 9: MANTENIMIENTO Y LIMPIEZA
-- Descripción: Scripts útiles para mantenimiento
-- ===============================================================================

-- Actualizar estadísticas de las tablas
BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'USERS');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'ROLES');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'USER_ROLE');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'PERMISOS');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'ROLE_PERMISO');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'SUCURSALES');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'USER_SUCURSAL');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'AUDITORIA_LOGIN');
END;
/

-- Rebuild de índices (si es necesario)
-- ALTER INDEX idx_users_username REBUILD;
-- ALTER INDEX idx_users_email REBUILD;

-- ===============================================================================
-- FIN DEL SCRIPT DE VALIDACIÓN
-- ===============================================================================

-- Mensaje final
SELECT
    '✅ VALIDACIÓN COMPLETADA' AS estado,
    CURRENT_TIMESTAMP AS fecha_validacion,
    USER AS usuario_validador
FROM DUAL;

