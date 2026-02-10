# 📊 DOCUMENTACIÓN DEL ESQUEMA DE BASE DE DATOS - PHARMA SUITE

**Proyecto:** Pharma Suite - Sistema Farmacéutico Empresarial  
**Base de Datos:** Oracle 19c / PostgreSQL  
**Versión:** 1.0  
**Fecha:** 2026-02-08  
**Arquitectura:** Clean Architecture + DDD + CQRS

---

## 📋 RESUMEN EJECUTIVO

Este documento describe el esquema de base de datos del **Módulo de Seguridad y Control de Acceso** para Pharma Suite, diseñado por un DBA Senior siguiendo las mejores prácticas de la industria farmacéutica.

### Características Principales:
- ✅ **Control de Acceso Basado en Roles (RBAC)** - Seguridad granular
- ✅ **Multi-Sucursal** - Soporte para múltiples establecimientos farmacéuticos
- ✅ **Auditoría Completa** - Registro de eventos de autenticación
- ✅ **Vigencia Temporal** - Roles y sucursales con fechas de validez
- ✅ **Jerarquía de Roles** - Soporte para roles padre-hijo
- ✅ **Optimistic Locking** - Control de concurrencia con versioning
- ✅ **Cumplimiento Normativo** - IPRESS, DIGEMID, MINSA

---

## 🗂️ ESTRUCTURA DEL ESQUEMA

### Tablas Implementadas (8 tablas principales)

| Tabla              | Tipo      | Descripción                                    | Registros |
|--------------------|-----------|------------------------------------------------|-----------|
| `USERS`            | Principal | Usuarios del sistema                           | Auditable |
| `ROLES`            | Principal | Roles con jerarquía                            | Auditable |
| `USER_ROLE`        | Relación  | Asignación usuarios-roles                      | Temporal  |
| `PERMISOS`         | Principal | Permisos granulares (módulo.recurso.acción)   | Auditable |
| `ROLE_PERMISO`     | Relación  | Asignación roles-permisos                      | -         |
| `SUCURSALES`       | Principal | Establecimientos farmacéuticos                 | Auditable |
| `USER_SUCURSAL`    | Relación  | Asignación usuarios-sucursales                 | Temporal  |
| `AUDITORIA_LOGIN`  | Auditoría | Registro de eventos de autenticación           | -         |

---

## 📊 DIAGRAMA ENTIDAD-RELACIÓN (Conceptual)

```
┌─────────────┐           ┌──────────────┐           ┌─────────────┐
│    USERS    │───────────│  USER_ROLE   │───────────│    ROLES    │
│             │ 1      N  │              │ N      1  │             │
│ • user_id   │           │ • user_id    │           │ • role_id   │
│ • username  │           │ • role_id    │           │ • codigo    │
│ • email     │           │ • vigencia   │           │ • jerarquia │
│ • estado    │           └──────────────┘           │ • padre_id  │
└──────┬──────┘                                       └──────┬──────┘
       │                                                     │
       │ 1                                                 N │
       │                                                     │
       │           ┌──────────────────┐                     │
       │           │  USER_SUCURSAL   │                     │
       ├───────────│                  │                     │
       │ 1      N  │ • user_id        │                     │
       │           │ • sucursal_id    │                     │
       │           │ • es_defecto     │                     │
       │           │ • vigencia       │                     │
       │           └────────┬─────────┘                     │
       │                    │                               │
       │                  N │ 1                             │
       │           ┌────────▼─────────┐                     │
       │           │   SUCURSALES     │                     │
       │           │                  │                     │
       │           │ • sucursal_id    │                     │
       │           │ • codigo         │                     │
       │           │ • tipo           │           ┌─────────▼────────┐
       │           │ • codigo_ipress  │           │  ROLE_PERMISO    │
       │           │ • es_principal   │           │                  │
       │           └──────────────────┘           │ • role_id        │
       │                                          │ • permiso_id     │
       │                                          │ • es_concedido   │
       │                                          └─────────┬────────┘
       │                                                    │ N
       │                                                  1 │
       │                                          ┌─────────▼────────┐
       │                                          │    PERMISOS      │
       │                                          │                  │
       │                                          │ • permiso_id     │
       │                                          │ • codigo         │
       │                                          │ • modulo         │
       │                                          │ • recurso        │
       │                                          │ • accion         │
       │                                          └──────────────────┘
       │
       │ 1
       │ N
┌──────▼────────────┐
│ AUDITORIA_LOGIN   │
│                   │
│ • user_id         │
│ • ip_address      │
│ • tipo_evento     │
│ • exitoso         │
│ • fecha_hora      │
└───────────────────┘
```

---

## 📑 DETALLE DE TABLAS

### 1️⃣ TABLA: USERS

**Descripción:** Almacena información completa de los usuarios del sistema con control de seguridad.

#### Columnas Principales:

| Columna              | Tipo          | Descripción                                  | Constraints       |
|----------------------|---------------|----------------------------------------------|-------------------|
| `user_id`            | VARCHAR2(36)  | ID único (UUID)                              | PK                |
| `username`           | VARCHAR2(50)  | Nombre de usuario único                      | NOT NULL, UNIQUE  |
| `email`              | VARCHAR2(100) | Correo electrónico único                     | NOT NULL, UNIQUE  |
| `password_hash`      | VARCHAR2(255) | Hash de contraseña (BCrypt)                  | NOT NULL          |
| `nombres`            | VARCHAR2(100) | Nombres completos                            | NOT NULL          |
| `apellido_paterno`   | VARCHAR2(50)  | Apellido paterno                             | NOT NULL          |
| `apellido_materno`   | VARCHAR2(50)  | Apellido materno                             | -                 |
| `tipo_documento`     | VARCHAR2(3)   | DNI, CE, PAS, RUC                            | NOT NULL, CHECK   |
| `numero_documento`   | VARCHAR2(20)  | Número de documento único                    | NOT NULL, UNIQUE  |
| `estado`             | VARCHAR2(20)  | ACTIVO, INACTIVO, BLOQUEADO, SUSPENDIDO      | NOT NULL, CHECK   |
| `email_verificado`   | CHAR(1)       | '0' o '1'                                    | CHECK             |
| `intentos_fallidos`  | NUMBER(2)     | Contador de intentos de login fallidos       | DEFAULT 0         |
| `fecha_ultimo_acceso`| TIMESTAMP     | Última fecha/hora de acceso exitoso          | -                 |
| `version`            | NUMBER(10)    | Control de concurrencia optimista            | NOT NULL          |

#### Características de Seguridad:
- ✅ **Bloqueo automático**: Basado en `intentos_fallidos`
- ✅ **Recuperación de contraseña**: `token_recuperacion` + `token_expiracion`
- ✅ **Cambio forzado de contraseña**: `requiere_cambio_pwd`
- ✅ **Expiración de contraseña**: `fecha_expiracion_pwd`
- ✅ **Verificación de email**: `email_verificado`

#### Índices:
```sql
idx_users_username       ON users(username)
idx_users_email          ON users(email)
idx_users_documento      ON users(tipo_documento, numero_documento)
idx_users_estado         ON users(estado)
idx_users_created_at     ON users(created_at)
```

---

### 2️⃣ TABLA: ROLES

**Descripción:** Define roles del sistema con soporte de jerarquía y herencia.

#### Columnas Principales:

| Columna           | Tipo          | Descripción                              | Constraints    |
|-------------------|---------------|------------------------------------------|----------------|
| `role_id`         | VARCHAR2(36)  | ID único del rol                         | PK             |
| `codigo`          | VARCHAR2(50)  | Código único (ej: SUPER_ADMIN)           | NOT NULL, UQ   |
| `nombre`          | VARCHAR2(100) | Nombre descriptivo                       | NOT NULL       |
| `nivel_jerarquia` | NUMBER(2)     | Nivel jerárquico (1=más alto, 10=bajo)   | NOT NULL, CHK  |
| `role_padre_id`   | VARCHAR2(36)  | ID del rol padre (jerarquía)             | FK (self)      |
| `es_sistema`      | CHAR(1)       | '1' si es rol predefinido del sistema    | CHECK          |
| `estado`          | VARCHAR2(20)  | ACTIVO, INACTIVO                         | NOT NULL, CHK  |

#### Roles Predefinidos:

| Código              | Nivel | Descripción                      |
|---------------------|-------|----------------------------------|
| `SUPER_ADMIN`       | 1     | Acceso total al sistema          |
| `ADMIN`             | 2     | Administrador general            |
| `DIRECTOR_TECNICO`  | 3     | Director Técnico Farmacéutico    |
| `FARMACEUTICO`      | 4     | Químico Farmacéutico             |
| `TECNICO_FARMACIA`  | 5     | Técnico en Farmacia              |
| `VENDEDOR`          | 6     | Vendedor de mostrador            |
| `CAJERO`            | 6     | Cajero de farmacia               |
| `ALMACENERO`        | 6     | Encargado de almacén             |
| `COMPRADOR`         | 5     | Encargado de compras             |
| `AUDITOR`           | 3     | Auditor del sistema              |

#### Características:
- ✅ **Jerarquía**: Roles padre-hijo con `role_padre_id`
- ✅ **Herencia**: Los roles heredan permisos del padre
- ✅ **Nivel jerárquico**: Control de precedencia

---

### 3️⃣ TABLA: USER_ROLE

**Descripción:** Relación muchos a muchos entre usuarios y roles con vigencia temporal.

#### Columnas Principales:

| Columna                  | Tipo          | Descripción                          | Constraints   |
|--------------------------|---------------|--------------------------------------|---------------|
| `user_role_id`           | VARCHAR2(36)  | ID único de la asignación            | PK            |
| `user_id`                | VARCHAR2(36)  | ID del usuario                       | FK, NOT NULL  |
| `role_id`                | VARCHAR2(36)  | ID del rol                           | FK, NOT NULL  |
| `fecha_vigencia_desde`   | DATE          | Fecha inicio de vigencia             | NOT NULL      |
| `fecha_vigencia_hasta`   | DATE          | Fecha fin de vigencia (NULL=∞)       | -             |
| `estado`                 | VARCHAR2(20)  | ACTIVO, INACTIVO, VENCIDO            | NOT NULL, CHK |
| `asignado_por`           | VARCHAR2(36)  | Usuario que asignó el rol            | FK, NOT NULL  |

#### Características:
- ✅ **Vigencia temporal**: Roles válidos por periodo
- ✅ **Auditoría**: Quién y cuándo asignó el rol
- ✅ **Multi-rol**: Un usuario puede tener múltiples roles
- ✅ **Restricción única**: Un usuario no puede tener el mismo rol dos veces activo

#### Constraint Único:
```sql
CONSTRAINT uq_user_role UNIQUE (user_id, role_id)
```

---

### 4️⃣ TABLA: PERMISOS

**Descripción:** Permisos granulares basados en el patrón **Módulo.Recurso.Acción**.

#### Columnas Principales:

| Columna      | Tipo          | Descripción                                  | Constraints   |
|--------------|---------------|----------------------------------------------|---------------|
| `permiso_id` | VARCHAR2(36)  | ID único del permiso                         | PK            |
| `codigo`     | VARCHAR2(100) | Código único (ej: VENTAS.RECETA.CREAR)       | NOT NULL, UQ  |
| `modulo`     | VARCHAR2(50)  | Módulo del sistema                           | NOT NULL      |
| `recurso`    | VARCHAR2(100) | Recurso sobre el que actúa                   | NOT NULL      |
| `accion`     | VARCHAR2(50)  | Acción permitida                             | NOT NULL, CHK |

#### Acciones Permitidas:
```
CREAR, LEER, ACTUALIZAR, ELIMINAR, EJECUTAR, 
APROBAR, ANULAR, IMPRIMIR, EXPORTAR
```

#### Módulos del Sistema:

| Módulo        | Descripción                      | Ejemplos de Recursos                |
|---------------|----------------------------------|-------------------------------------|
| `SEGURIDAD`   | Gestión de usuarios y roles      | USUARIO, ROLE, PERMISO              |
| `VENTAS`      | Operaciones de venta             | RECETA, VENTA, FACTURA, BOLETA      |
| `INVENTARIO`  | Gestión de productos y stock     | PRODUCTO, STOCK, CATEGORIA, LOTE    |
| `COMPRAS`     | Gestión de compras               | ORDEN_COMPRA, PROVEEDOR, INGRESO    |
| `FINANZAS`    | Operaciones financieras          | CAJA, BANCO, GASTO, INGRESO         |
| `CLIENTES`    | Gestión de clientes              | CLIENTE, ASEGURADO, ATENCION        |
| `REPORTES`    | Reportes del sistema             | VENTAS_REPORT, STOCK_REPORT         |

#### Ejemplos de Permisos:

| Código                         | Módulo      | Recurso    | Acción       |
|--------------------------------|-------------|------------|--------------|
| `SEGURIDAD.USUARIO.CREAR`      | SEGURIDAD   | USUARIO    | CREAR        |
| `VENTAS.RECETA.CREAR`          | VENTAS      | RECETA     | CREAR        |
| `INVENTARIO.PRODUCTO.LEER`     | INVENTARIO  | PRODUCTO   | LEER         |
| `COMPRAS.ORDEN_COMPRA.APROBAR` | COMPRAS     | ORDEN_COMPRA | APROBAR    |
| `REPORTES.VENTAS.EXPORTAR`     | REPORTES    | VENTAS     | EXPORTAR     |

---

### 5️⃣ TABLA: ROLE_PERMISO

**Descripción:** Asignación de permisos a roles (muchos a muchos).

#### Columnas Principales:

| Columna           | Tipo          | Descripción                              | Constraints   |
|-------------------|---------------|------------------------------------------|---------------|
| `role_permiso_id` | VARCHAR2(36)  | ID único de la asignación                | PK            |
| `role_id`         | VARCHAR2(36)  | ID del rol                               | FK, NOT NULL  |
| `permiso_id`      | VARCHAR2(36)  | ID del permiso                           | FK, NOT NULL  |
| `es_concedido`    | CHAR(1)       | '1' concedido, '0' denegado explícito    | CHECK         |
| `asignado_por`    | VARCHAR2(36)  | Usuario que asignó el permiso            | FK, NOT NULL  |

#### Características:
- ✅ **Concesión explícita**: `es_concedido = '1'`
- ✅ **Denegación explícita**: `es_concedido = '0'` (override)
- ✅ **Auditoría**: Registro de quién asignó el permiso
- ✅ **Restricción única**: Un rol no puede tener el mismo permiso duplicado

---

### 6️⃣ TABLA: SUCURSALES

**Descripción:** Establecimientos farmacéuticos (farmacias, boticas, almacenes).

#### Columnas Principales:

| Columna                    | Tipo          | Descripción                              | Constraints   |
|----------------------------|---------------|------------------------------------------|---------------|
| `sucursal_id`              | VARCHAR2(36)  | ID único de la sucursal                  | PK            |
| `codigo`                   | VARCHAR2(20)  | Código único de sucursal                 | NOT NULL, UQ  |
| `nombre`                   | VARCHAR2(200) | Nombre oficial de la sucursal            | NOT NULL      |
| `tipo_establecimiento`     | VARCHAR2(50)  | FARMACIA, BOTICA, DROGUERIA, ALMACEN     | NOT NULL, CHK |
| `ruc`                      | VARCHAR2(11)  | RUC del establecimiento                  | NOT NULL      |
| `direccion`                | VARCHAR2(500) | Dirección completa                       | NOT NULL      |
| `ubigeo`                   | VARCHAR2(6)   | Código UBIGEO (INEI)                     | NOT NULL      |
| `codigo_ipress`            | VARCHAR2(20)  | Código IPRESS (MINSA)                    | -             |
| `categoria_ipress`         | VARCHAR2(50)  | Categoría IPRESS                         | -             |
| `director_tecnico`         | VARCHAR2(200) | Nombre del Director Técnico Q.F.         | -             |
| `colegiatura_director`     | VARCHAR2(20)  | Nº Colegiatura del Q.F.                  | -             |
| `licencia_funcionamiento`  | VARCHAR2(50)  | Nº Licencia de funcionamiento            | -             |
| `fecha_licencia`           | DATE          | Fecha de emisión de licencia             | -             |
| `fecha_vencimiento_lic`    | DATE          | Fecha de vencimiento de licencia         | -             |
| `es_principal`             | CHAR(1)       | '1' si es sucursal principal/matriz      | CHECK         |
| `es_almacen`               | CHAR(1)       | '1' si funciona como almacén central     | CHECK         |
| `latitud`                  | NUMBER(10,7)  | Coordenada GPS (latitud)                 | -             |
| `longitud`                 | NUMBER(10,7)  | Coordenada GPS (longitud)                | -             |
| `estado`                   | VARCHAR2(20)  | ACTIVO, INACTIVO, CERRADO, SUSPENDIDO    | NOT NULL, CHK |

#### Tipos de Establecimiento:

| Tipo                      | Descripción                                          |
|---------------------------|------------------------------------------------------|
| `FARMACIA`                | Establecimiento farmacéutico con atención al público |
| `BOTICA`                  | Establecimiento menor con venta de medicamentos      |
| `DROGUERIA`               | Venta al por mayor de medicamentos                   |
| `ALMACEN`                 | Almacén central (sin venta directa)                  |
| `OFICINA_ADMINISTRATIVA`  | Oficina administrativa sin venta                     |

#### Características:
- ✅ **Cumplimiento normativo**: IPRESS (MINSA), DIGEMID
- ✅ **Geolocalización**: Coordenadas GPS para mapas
- ✅ **Control de licencias**: Fecha de vencimiento
- ✅ **Sucursal principal**: Identificación de matriz
- ✅ **Multi-sede**: Soporte para cadenas farmacéuticas

---

### 7️⃣ TABLA: USER_SUCURSAL

**Descripción:** Asignación de usuarios a sucursales (acceso multi-sucursal).

#### Columnas Principales:

| Columna                  | Tipo          | Descripción                              | Constraints   |
|--------------------------|---------------|------------------------------------------|---------------|
| `user_sucursal_id`       | VARCHAR2(36)  | ID único de la asignación                | PK            |
| `user_id`                | VARCHAR2(36)  | ID del usuario                           | FK, NOT NULL  |
| `sucursal_id`            | VARCHAR2(36)  | ID de la sucursal                        | FK, NOT NULL  |
| `es_sucursal_defecto`    | CHAR(1)       | '1' si es sucursal por defecto al login  | CHECK         |
| `fecha_vigencia_desde`   | DATE          | Fecha inicio de vigencia                 | NOT NULL      |
| `fecha_vigencia_hasta`   | DATE          | Fecha fin de vigencia (NULL=∞)           | -             |
| `estado`                 | VARCHAR2(20)  | ACTIVO, INACTIVO, VENCIDO                | NOT NULL, CHK |
| `asignado_por`           | VARCHAR2(36)  | Usuario que asignó la sucursal           | FK, NOT NULL  |

#### Características:
- ✅ **Multi-sucursal**: Un usuario puede acceder a múltiples sucursales
- ✅ **Sucursal por defecto**: Al iniciar sesión, se usa esta sucursal
- ✅ **Vigencia temporal**: Acceso con fecha de inicio y fin
- ✅ **Restricción única**: Un usuario no puede tener duplicada la misma sucursal

---

### 8️⃣ TABLA: AUDITORIA_LOGIN

**Descripción:** Auditoría completa de eventos de autenticación y seguridad.

#### Columnas Principales:

| Columna         | Tipo          | Descripción                              | Constraints   |
|-----------------|---------------|------------------------------------------|---------------|
| `auditoria_id`  | VARCHAR2(36)  | ID único del registro                    | PK            |
| `user_id`       | VARCHAR2(36)  | ID del usuario (puede ser NULL)          | FK            |
| `username`      | VARCHAR2(50)  | Username intentado                       | NOT NULL      |
| `ip_address`    | VARCHAR2(50)  | Dirección IP del cliente                 | NOT NULL      |
| `user_agent`    | VARCHAR2(500) | User agent del navegador                 | -             |
| `tipo_evento`   | VARCHAR2(20)  | LOGIN, LOGOUT, CAMBIO_PASSWORD, etc.     | NOT NULL, CHK |
| `exitoso`       | CHAR(1)       | '1' exitoso, '0' fallido                 | NOT NULL, CHK |
| `motivo_fallo`  | VARCHAR2(500) | Razón del fallo (si aplica)              | -             |
| `sucursal_id`   | VARCHAR2(36)  | Sucursal seleccionada en login           | FK            |
| `fecha_hora`    | TIMESTAMP     | Fecha y hora del evento                  | NOT NULL      |

#### Tipos de Eventos:

| Tipo Evento              | Descripción                              |
|--------------------------|------------------------------------------|
| `LOGIN`                  | Intento de login (exitoso o fallido)     |
| `LOGOUT`                 | Cierre de sesión                         |
| `CAMBIO_PASSWORD`        | Cambio de contraseña                     |
| `RECUPERACION_PASSWORD`  | Solicitud de recuperación de contraseña  |
| `BLOQUEO`                | Bloqueo de cuenta por intentos fallidos  |
| `DESBLOQUEO`             | Desbloqueo manual de cuenta              |

#### Características:
- ✅ **Auditoría completa**: Todos los intentos de acceso
- ✅ **Trazabilidad**: IP, user agent, fecha/hora
- ✅ **Análisis de seguridad**: Detección de ataques
- ✅ **Cumplimiento normativo**: Registro de accesos (RGPD, SOX)

---

## 🔒 SEGURIDAD Y MEJORES PRÁCTICAS

### 1. Control de Acceso Basado en Roles (RBAC)

```
Usuario → Roles → Permisos → Recursos
```

**Ventajas:**
- Gestión centralizada de permisos
- Facilita auditorías
- Simplifica asignación de accesos
- Escalable para grandes organizaciones

### 2. Jerarquía de Roles

```
SUPER_ADMIN (nivel 1)
    ↓
ADMIN (nivel 2)
    ↓
DIRECTOR_TECNICO (nivel 3)
    ↓
FARMACEUTICO (nivel 4)
    ↓
TECNICO_FARMACIA (nivel 5)
    ↓
VENDEDOR / CAJERO (nivel 6)
```

**Características:**
- Los roles de nivel superior heredan permisos de niveles inferiores
- `role_padre_id` establece la relación jerárquica
- Facilita la gestión de permisos cascada

### 3. Permisos Granulares

**Formato:** `MODULO.RECURSO.ACCION`

**Ejemplos:**
```sql
VENTAS.RECETA.CREAR           -- Permite dispensar recetas
INVENTARIO.PRODUCTO.LEER      -- Permite consultar productos
COMPRAS.ORDEN_COMPRA.APROBAR  -- Permite aprobar órdenes de compra
FINANZAS.CAJA.CERRAR          -- Permite cerrar caja
```

### 4. Auditoría y Trazabilidad

Todas las tablas incluyen:
```sql
created_by    VARCHAR2(36)  -- Quién creó el registro
created_at    TIMESTAMP     -- Cuándo se creó
updated_by    VARCHAR2(36)  -- Quién modificó
updated_at    TIMESTAMP     -- Cuándo se modificó
version       NUMBER(10)    -- Control de concurrencia optimista
```

### 5. Control de Concurrencia Optimista

El campo `version` permite detectar conflictos:

```java
// Pseudocódigo
UPDATE users 
SET email = 'nuevo@email.com', 
    version = version + 1
WHERE user_id = 'UUID-123' 
  AND version = 5;  // Versión actual esperada
```

Si el UPDATE afecta 0 filas → Conflicto de concurrencia

---

## 📊 ÍNDICES Y OPTIMIZACIÓN

### Índices Implementados:

#### Tabla USERS (5 índices)
```sql
idx_users_username       -- Búsqueda por username (LOGIN)
idx_users_email          -- Búsqueda por email
idx_users_documento      -- Búsqueda por tipo + número documento
idx_users_estado         -- Filtrado por estado
idx_users_created_at     -- Ordenamiento temporal
```

#### Tabla ROLES (4 índices)
```sql
idx_roles_codigo         -- Búsqueda por código
idx_roles_estado         -- Filtrado por estado
idx_roles_padre          -- Navegación de jerarquía
idx_roles_jerarquia      -- Ordenamiento por nivel
```

#### Tabla USER_ROLE (4 índices)
```sql
idx_user_role_user       -- Consulta: roles de un usuario
idx_user_role_role       -- Consulta: usuarios con un rol
idx_user_role_estado     -- Filtrado por estado
idx_user_role_vigencia   -- Rango de fechas de vigencia
```

#### Tabla PERMISOS (4 índices)
```sql
idx_permisos_codigo      -- Búsqueda por código único
idx_permisos_modulo      -- Filtrado por módulo
idx_permisos_recurso     -- Búsqueda por recurso + acción
idx_permisos_estado      -- Filtrado por estado
```

#### Tabla SUCURSALES (7 índices)
```sql
idx_sucursales_codigo    -- Búsqueda por código
idx_sucursales_ruc       -- Búsqueda por RUC
idx_sucursales_ubigeo    -- Filtrado geográfico
idx_sucursales_estado    -- Filtrado por estado
idx_sucursales_tipo      -- Filtrado por tipo
idx_sucursales_ipress    -- Búsqueda por código IPRESS
idx_sucursales_principal -- Identificación rápida de matriz
```

#### Tabla AUDITORIA_LOGIN (4 índices)
```sql
idx_audit_login_user     -- Historial de un usuario
idx_audit_login_fecha    -- Búsqueda temporal
idx_audit_login_exitoso  -- Filtrado exitosos/fallidos
idx_audit_login_ip       -- Búsqueda por IP (seguridad)
```

### Estrategia de Optimización:

1. **Índices en Foreign Keys**: Mejoran JOIN performance
2. **Índices compuestos**: Para búsquedas frecuentes combinadas
3. **Índices en campos de filtrado**: estado, tipo, fecha
4. **Índices en campos de orden**: created_at, nivel_jerarquia

---

## 🗃️ DATOS INICIALES (SEED DATA)

### Usuario Administrador:
```sql
Username: admin
Email:    admin@pharmasuite.com
Password: Admin123! (hash BCrypt)
Rol:      SUPER_ADMIN
Estado:   ACTIVO
```

### 10 Roles Predefinidos:
1. SUPER_ADMIN
2. ADMIN
3. DIRECTOR_TECNICO
4. FARMACEUTICO
5. TECNICO_FARMACIA
6. VENDEDOR
7. CAJERO
8. ALMACENERO
9. COMPRADOR
10. AUDITOR

### 8 Permisos de Ejemplo:
- SEGURIDAD.USUARIO.CREAR
- SEGURIDAD.USUARIO.LEER
- SEGURIDAD.USUARIO.ACTUALIZAR
- SEGURIDAD.USUARIO.ELIMINAR
- SEGURIDAD.ROLE.CREAR
- VENTAS.RECETA.CREAR
- VENTAS.VENTA.CREAR
- INVENTARIO.PRODUCTO.LEER

### Sucursal Principal:
- Código: SUC-001
- Nombre: Farmacia Central - Sede Principal
- Tipo: FARMACIA
- Estado: ACTIVO

---

## 🔧 COMANDOS ÚTILES

### Consultar roles de un usuario:
```sql
SELECT r.codigo, r.nombre, ur.estado, ur.fecha_vigencia_desde, ur.fecha_vigencia_hasta
FROM user_role ur
JOIN roles r ON ur.role_id = r.role_id
WHERE ur.user_id = 'UUID-USER'
  AND ur.estado = 'ACTIVO'
  AND ur.fecha_vigencia_desde <= CURRENT_DATE
  AND (ur.fecha_vigencia_hasta IS NULL OR ur.fecha_vigencia_hasta >= CURRENT_DATE);
```

### Consultar permisos de un usuario:
```sql
SELECT DISTINCT p.codigo, p.modulo, p.recurso, p.accion
FROM user_role ur
JOIN role_permiso rp ON ur.role_id = rp.role_id
JOIN permisos p ON rp.permiso_id = p.permiso_id
WHERE ur.user_id = 'UUID-USER'
  AND ur.estado = 'ACTIVO'
  AND rp.es_concedido = '1'
  AND p.estado = 'ACTIVO';
```

### Consultar sucursales de un usuario:
```sql
SELECT s.codigo, s.nombre, us.es_sucursal_defecto, us.estado
FROM user_sucursal us
JOIN sucursales s ON us.sucursal_id = s.sucursal_id
WHERE us.user_id = 'UUID-USER'
  AND us.estado = 'ACTIVO'
  AND us.fecha_vigencia_desde <= CURRENT_DATE
  AND (us.fecha_vigencia_hasta IS NULL OR us.fecha_vigencia_hasta >= CURRENT_DATE);
```

### Auditoría de intentos fallidos de login:
```sql
SELECT username, ip_address, motivo_fallo, fecha_hora
FROM auditoria_login
WHERE exitoso = '0'
  AND tipo_evento = 'LOGIN'
  AND fecha_hora >= CURRENT_TIMESTAMP - INTERVAL '24' HOUR
ORDER BY fecha_hora DESC;
```

---

## 📋 CHECKLIST DE IMPLEMENTACIÓN

### Fase 1: Creación del Esquema
- [x] ✅ Crear tablas principales (USERS, ROLES, PERMISOS, SUCURSALES)
- [x] ✅ Crear tablas de relación (USER_ROLE, ROLE_PERMISO, USER_SUCURSAL)
- [x] ✅ Crear tabla de auditoría (AUDITORIA_LOGIN)
- [x] ✅ Crear índices de optimización
- [x] ✅ Crear constraints (FK, CHECK, UNIQUE)
- [x] ✅ Insertar datos iniciales (SEED DATA)

### Fase 2: Validación
- [ ] 🚧 Probar creación de usuarios
- [ ] 🚧 Probar asignación de roles
- [ ] 🚧 Probar asignación de permisos
- [ ] 🚧 Probar asignación de sucursales
- [ ] 🚧 Validar constraints
- [ ] 🚧 Validar performance de consultas

### Fase 3: Mapeo a Entidades JPA
- [ ] 🚧 Crear entidad UserEntity
- [ ] 🚧 Crear entidad RoleEntity
- [ ] 🚧 Crear entidad PermisoEntity
- [ ] 🚧 Crear entidad SucursalEntity
- [ ] 🚧 Configurar relaciones JPA
- [ ] 🚧 Configurar auditoría JPA (@EntityListeners)

---

## 🎯 PRÓXIMOS PASOS

1. **Validar el esquema** en base de datos Oracle/PostgreSQL
2. **Crear entidades JPA** en `infrastructure/persistence/write/entity/`
3. **Implementar repositorios** en `infrastructure/persistence/write/repository/`
4. **Crear proyecciones de lectura** en `infrastructure/persistence/read/projection/`
5. **Implementar casos de uso** de autenticación y autorización
6. **Crear endpoints REST** para gestión de usuarios y roles

---

## 📞 INFORMACIÓN TÉCNICA

**Archivo:** `schema.sql`  
**Ubicación:** `docs/sql/`  
**Total Líneas:** 493  
**Total Tablas:** 8  
**Total Índices:** 32  
**Datos Iniciales:** Usuario admin + 10 roles + 8 permisos + 1 sucursal

**Generado por:** DBA Senior  
**Fecha:** 2026-02-08  
**Versión:** 1.0  
**Estado:** ✅ COMPLETO Y LISTO PARA EJECUCIÓN

---

🎉 **¡Esquema de Base de Datos Implementado con Éxito!** 🎉

