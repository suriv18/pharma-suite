# 📋 PRODUCT BACKLOG - PHARMA SUITE
## Backlog Priorizado y Estimado
## Fecha: 2026-02-09

---

## 🎯 LEYENDA

### Prioridad:
- 🔴 **CRÍTICA** - Bloqueante para producción
- 🟠 **ALTA** - Importante para MVP
- 🟡 **MEDIA** - Deseable para MVP
- 🟢 **BAJA** - Post-MVP

### Story Points:
- **1-2 SP** - Muy simple (< 4 horas)
- **3-5 SP** - Simple (1-2 días)
- **8 SP** - Complejo (3-4 días)
- **13 SP** - Muy complejo (1 semana)
- **21+ SP** - Debe dividirse

---

# 📊 RESUMEN DEL BACKLOG

| Prioridad | Cantidad | Story Points |
|-----------|----------|--------------|
| 🔴 Crítica | 28 | 180 SP |
| 🟠 Alta | 10 | 80 SP |
| 🟡 Media | 5 | 41 SP |
| 🟢 Baja | 0 | 0 SP |
| **TOTAL** | **43** | **301 SP** |

---

# 🔴 ÉPICAS Y USER STORIES

## ÉPICA 1: SEGURIDAD Y AUTENTICACIÓN

### US-001: Gestión de Usuarios
**Prioridad:** 🔴 Crítica  
**Story Points:** 8 SP  
**Sprint:** 1

**Como** administrador  
**Quiero** gestionar usuarios del sistema  
**Para** controlar los accesos

**Criterios de Aceptación:**
- [ ] Crear usuario con validación de datos únicos (username, email, documento)
- [ ] Listar usuarios con paginación (25 registros por página)
- [ ] Filtrar por: nombre, email, estado, sucursal
- [ ] Actualizar datos de usuario (excepto username)
- [ ] Cambiar estado: Activar/Desactivar/Bloquear
- [ ] Validaciones:
  - Email formato válido
  - Username alfanumérico, 5-50 caracteres
  - Documento según tipo (DNI 8, RUC 11, etc.)
- [ ] Respuesta incluye roles y sucursales asignadas

**Tareas Técnicas:**
- [ ] Crear entidad JPA `UserEntity` (2h)
- [ ] Crear modelo dominio `User` con VOs (2h)
- [ ] Implementar `UserWriteRepository` (1h)
- [ ] Implementar `UserReadRepository` (1h)
- [ ] Crear `CreateUserCommand` y `CreateUserUseCase` (3h)
- [ ] Crear `UpdateUserCommand` y `UpdateUserUseCase` (2h)
- [ ] Crear `GetUserByIdQuery` y handler (1h)
- [ ] Crear `ListUsersQuery` con filters y handler (2h)
- [ ] Crear DTOs: `CreateUserRequest`, `UpdateUserRequest`, `UserResponse` (1h)
- [ ] Crear Mappers con MapStruct (1h)
- [ ] Crear `UserController` con validaciones (2h)
- [ ] Tests unitarios use cases (3h)
- [ ] Tests integración controller (2h)
- [ ] Documentación OpenAPI (1h)

**Endpoints:**
```
POST   /api/v1/users
GET    /api/v1/users?page=0&size=25&search=&estado=
GET    /api/v1/users/{id}
PUT    /api/v1/users/{id}
PATCH  /api/v1/users/{id}/status
```

**Definición de Hecho:**
- [x] Código en rama feature/US-001
- [x] Code review aprobado
- [x] Tests pasando (>80% cobertura)
- [x] Documentado en Swagger
- [x] Demo al PO aprobada
- [x] Merged a develop

---

### US-002: Gestión de Roles y Permisos
**Prioridad:** 🔴 Crítica  
**Story Points:** 5 SP  
**Sprint:** 1

**Como** administrador  
**Quiero** gestionar roles y permisos  
**Para** definir niveles de acceso

**Criterios de Aceptación:**
- [ ] Crear rol con jerarquía (nivel 1-10)
- [ ] Roles de sistema no son editables
- [ ] Asignar/quitar permisos a rol
- [ ] Listar permisos agrupados por módulo
- [ ] Permisos siguen estructura: MODULO.RECURSO.ACCION
- [ ] Herencia de permisos desde rol padre (opcional)

**Tareas Técnicas:** (22h total)
- [ ] Crear entidades JPA (3h)
- [ ] Modelos dominio (2h)
- [ ] Repositorios (2h)
- [ ] Commands y Use Cases (4h)
- [ ] Queries y Handlers (3h)
- [ ] DTOs y Mappers (2h)
- [ ] Controller (2h)
- [ ] Tests (3h)
- [ ] Documentación (1h)

**Endpoints:**
```
POST   /api/v1/roles
GET    /api/v1/roles
GET    /api/v1/roles/{id}
PUT    /api/v1/roles/{id}
POST   /api/v1/roles/{id}/permissions
DELETE /api/v1/roles/{id}/permissions/{permissionId}
GET    /api/v1/permissions?groupBy=module
```

---

### US-003: Autenticación JWT
**Prioridad:** 🔴 Crítica  
**Story Points:** 5 SP  
**Sprint:** 1

**Como** usuario  
**Quiero** iniciar sesión con usuario y contraseña  
**Para** acceder al sistema de forma segura

**Criterios de Aceptación:**
- [ ] Login con username/email + password
- [ ] Generar JWT con expiración 8 horas
- [ ] Refresh token con expiración 30 días
- [ ] Incluir en token: userId, username, roles, sucursales
- [ ] Registro en tabla `auditoria_login` (éxito y fallos)
- [ ] Bloquear cuenta tras 5 intentos fallidos consecutivos
- [ ] Desbloqueo manual o automático tras 30 minutos
- [ ] Password encriptado con BCrypt (strength 10)

**Tareas Técnicas:**
- [ ] Implementar `AuthenticationUseCase` (3h)
- [ ] Crear `JwtTokenService` (util) (2h)
- [ ] Configurar `SecurityConfig` Spring Security (3h)
- [ ] Crear `JwtAuthenticationFilter` (2h)
- [ ] Implementar `RefreshTokenUseCase` (2h)
- [ ] Registrar auditoría de login (1h)
- [ ] Lógica de bloqueo de cuenta (2h)
- [ ] `AuthController` (2h)
- [ ] Tests de seguridad (4h)
- [ ] Documentación (1h)

**Endpoints:**
```
POST /api/v1/auth/login
POST /api/v1/auth/refresh
POST /api/v1/auth/logout
POST /api/v1/auth/change-password
POST /api/v1/auth/forgot-password
POST /api/v1/auth/reset-password
```

**Ejemplo Request Login:**
```json
{
  "username": "admin",
  "password": "Admin123!"
}
```

**Ejemplo Response:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIs...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIs...",
  "expiresIn": 28800,
  "user": {
    "id": 1,
    "username": "admin",
    "email": "admin@pharmasuite.com",
    "roles": ["SUPER_ADMIN"],
    "sucursales": [1, 2]
  }
}
```

---

### US-004: Gestión de Sucursales
**Prioridad:** 🔴 Crítica  
**Story Points:** 8 SP  
**Sprint:** 2

**Como** administrador  
**Quiero** gestionar las sucursales (farmacias/boticas)  
**Para** controlar las ubicaciones de operación

**Criterios de Aceptación:**
- [ ] CRUD completo de sucursales
- [ ] Validar RUC (11 dígitos numéricos)
- [ ] Validar ubigeo (6 dígitos - formato INEI)
- [ ] Solo una sucursal puede ser principal
- [ ] Tipo establecimiento: FARMACIA, BOTICA, DROGUERIA, ALMACEN
- [ ] Datos del director técnico con número de colegiatura
- [ ] Fechas de licencia de funcionamiento con alertas
- [ ] Coordenadas GPS (latitud/longitud) para mapas
- [ ] Horario de atención en texto libre
- [ ] No eliminar sucursales con movimientos

**Endpoints:**
```
POST   /api/v1/sucursales
GET    /api/v1/sucursales?tipo=FARMACIA&estado=1
GET    /api/v1/sucursales/{id}
PUT    /api/v1/sucursales/{id}
PATCH  /api/v1/sucursales/{id}/close
GET    /api/v1/sucursales/principal
```

---

## ÉPICA 2: GESTIÓN DE PERSONAS

### US-008: Gestión de Clientes
**Prioridad:** 🔴 Crítica  
**Story Points:** 10 SP  
**Sprint:** 3

**Como** vendedor  
**Quiero** registrar y consultar clientes  
**Para** realizar ventas y mantener historial

**Criterios de Aceptación:**
- [ ] Registrar persona natural: DNI, CE, Pasaporte
- [ ] Registrar persona jurídica: RUC
- [ ] Validación de documento único en BD
- [ ] Integración con RENIEC para validar DNI
- [ ] Integración con SUNAT para validar RUC
- [ ] Datos de asegurado: código, tipo seguro, empresa
- [ ] Búsqueda por: nombre, apellido, documento, código asegurado
- [ ] Búsqueda con autocompletado (>= 3 caracteres)
- [ ] Ver historial de compras del cliente
- [ ] Exportar listado a Excel

**Validaciones Especiales:**
- DNI: 8 dígitos numéricos
- RUC: 11 dígitos, empieza con 10/15/17/20
- Email: formato válido
- Celular: 9 dígitos, empieza con 9

**Endpoints:**
```
POST   /api/v1/clientes
GET    /api/v1/clientes?search=&tipo=&estado=
GET    /api/v1/clientes/{id}
PUT    /api/v1/clientes/{id}
GET    /api/v1/clientes/documento/{tipo}/{numero}
POST   /api/v1/clientes/validate-reniec
POST   /api/v1/clientes/validate-sunat
GET    /api/v1/clientes/{id}/historial-compras
GET    /api/v1/clientes/export/excel
```

**Integración RENIEC (Mock o Real):**
```json
POST /api/v1/clientes/validate-reniec
{
  "numeroDocumento": "12345678"
}

Response:
{
  "success": true,
  "data": {
    "nombres": "JUAN CARLOS",
    "apellidoPaterno": "PEREZ",
    "apellidoMaterno": "GARCIA",
    "fechaNacimiento": "1990-05-15",
    "sexo": "M"
  }
}
```

---

### US-009: Gestión de Empleados
**Prioridad:** 🔴 Crítica  
**Story Points:** 10 SP  
**Sprint:** 3

**Como** administrador de RRHH  
**Quiero** gestionar los empleados  
**Para** controlar el personal de la farmacia

**Criterios de Aceptación:**
- [ ] Registrar empleado con datos personales y laborales
- [ ] Tipos de empleado: Farmacéutico, Técnico, Vendedor, Cajero, Almacenero, Administrativo
- [ ] Tipos de contrato: Indefinido, Plazo Fijo, Part-time, Prácticas
- [ ] Profesionales de salud requieren número de colegiatura
- [ ] Validar vigencia de colegiatura (fecha vencimiento)
- [ ] Vincular con usuario del sistema (opcional)
- [ ] Asignar a sucursal de trabajo
- [ ] Registrar fecha de ingreso/cese
- [ ] Datos de emergencia (contacto, grupo sanguíneo, alergias)
- [ ] Datos bancarios para pagos
- [ ] Alertas de vencimiento de colegiatura (30 días antes)

**Endpoints:**
```
POST   /api/v1/empleados
GET    /api/v1/empleados?sucursal=&tipo=&estado=
GET    /api/v1/empleados/{id}
PUT    /api/v1/empleados/{id}
POST   /api/v1/empleados/{id}/cese
GET    /api/v1/empleados/profesionales-salud
GET    /api/v1/empleados/colegiatura-por-vencer
```

---

## ÉPICA 3: CATÁLOGO DE PRODUCTOS

### US-011: Gestión de Categorías
**Prioridad:** 🔴 Crítica  
**Story Points:** 5 SP  
**Sprint:** 4

**Como** administrador  
**Quiero** gestionar categorías de productos  
**Para** organizar el inventario

**Criterios de Aceptación:**
- [ ] CRUD de categorías
- [ ] Jerarquía padre-hijo hasta 5 niveles
- [ ] Ruta jerárquica calculada automáticamente
- [ ] Tipo de producto: Medicamento, Insumo, Cuidado Personal, Juguete, Ropa, Alimento, Suplemento
- [ ] Atributos por categoría: aplica_receta, es_controlado, requiere_refrigeracion
- [ ] Orden de visualización personalizable
- [ ] Icono y color para UI
- [ ] No eliminar categorías con productos asociados
- [ ] Árbol jerárquico completo en una consulta

**Endpoints:**
```
POST   /api/v1/categorias
GET    /api/v1/categorias?tipo=01&nivel=1
GET    /api/v1/categorias/{id}
PUT    /api/v1/categorias/{id}
DELETE /api/v1/categorias/{id}
GET    /api/v1/categorias/tree
GET    /api/v1/categorias/tipo/{tipoProducto}
```

---

### US-012: Gestión de Productos - Parte 1
**Prioridad:** 🔴 Crítica  
**Story Points:** 12 SP  
**Sprint:** 4

**Como** farmacéutico  
**Quiero** registrar productos en el catálogo  
**Para** mantener el inventario actualizado

**Criterios de Aceptación:**
- [ ] Registrar medicamentos con datos farmacéuticos completos
- [ ] Registrar insumos médicos con registro sanitario
- [ ] Registrar productos de cuidado personal
- [ ] Registrar juguetes con edad recomendada y certificaciones
- [ ] Registrar ropa con tallas, colores, materiales, género
- [ ] Registrar alimentos con datos nutricionales
- [ ] Validaciones según tipo de producto:
  - Medicamentos: registro sanitario, principio activo obligatorios
  - Insumos: registro sanitario obligatorio
  - Juguetes: edad mínima obligatoria
  - Ropa: talla obligatoria
- [ ] Múltiples códigos: principal, barras (EAN-13), alterno
- [ ] Código de barras único en el sistema
- [ ] Datos de stock: mínimo, máximo, punto de reorden
- [ ] Precios: compra, venta, venta mínimo
- [ ] Margen de utilidad calculado automáticamente
- [ ] Indicaciones, contraindicaciones, dosis (medicamentos)
- [ ] Imágenes (URL) y ficha técnica (URL)
- [ ] Datos físicos: peso, volumen, dimensiones
- [ ] Control de medicamentos refrigerados (temperatura min/max)
- [ ] Medicamentos controlados (tipo I, II, III, IV, V)
- [ ] Productos fraccionables (unidades sueltas)

**Validaciones Críticas:**
```javascript
// Medicamento (tipo_producto = 01)
if (categoria.tipo_producto === '01') {
  required: [
    'registro_sanitario',
    'principio_activo',
    'concentracion',
    'forma_farmaceutica',
    'via_administracion'
  ]
}

// Juguete (tipo_producto = 04)
if (categoria.tipo_producto === '04') {
  required: ['edad_minima']
  recommended: ['certificaciones', 'material']
}

// Ropa (tipo_producto = 05)
if (categoria.tipo_producto === '05') {
  required: ['talla']
  recommended: ['color', 'material', 'genero']
}
```

**Endpoints:**
```
POST   /api/v1/productos
GET    /api/v1/productos?search=&categoria=&tipo=&page=0
GET    /api/v1/productos/{id}
PUT    /api/v1/productos/{id}
DELETE /api/v1/productos/{id}
GET    /api/v1/productos/codigo-barras/{codigo}
GET    /api/v1/productos/codigo/{codigo}
PATCH  /api/v1/productos/{id}/discontinue
```

---

[CONTINÚA CON TODAS LAS USER STORIES...]

---

# 📊 PLANTILLA DE USER STORY

```markdown
### US-XXX: [Título]
**Prioridad:** 🔴/🟠/🟡/🟢  
**Story Points:** X SP  
**Sprint:** X

**Como** [rol]  
**Quiero** [funcionalidad]  
**Para** [beneficio]

**Criterios de Aceptación:**
- [ ] Criterio 1
- [ ] Criterio 2
- [ ] Criterio N

**Tareas Técnicas:**
- [ ] Tarea 1 (Xh)
- [ ] Tarea 2 (Xh)
- [ ] Total: XXh

**Endpoints:**
```
METHOD /api/v1/resource
```

**Definición de Hecho:**
- [ ] Código en rama feature/US-XXX
- [ ] Code review aprobado
- [ ] Tests pasando (>80% cobertura)
- [ ] Documentado en Swagger
- [ ] Demo al PO aprobada
- [ ] Merged a develop

**Notas:**
[Notas adicionales]
```

---

# 📋 PLANTILLA DE SPRINT PLANNING

## Sprint X Planning
**Fecha:** YYYY-MM-DD  
**Duración:** 2 semanas  
**Capacidad del Equipo:** XX SP  
**Objetivo del Sprint:** [Descripción]

### User Stories Seleccionadas:

| ID | Título | Prioridad | SP | Responsable |
|----|--------|-----------|----|----- |
| US-XXX | [Título] | 🔴 | X | [Nombre] |

### Tareas del Sprint:
- [ ] Tarea 1
- [ ] Tarea 2

### Impedimentos Identificados:
- Ninguno / [Descripción]

### Definition of Done del Sprint:
- [ ] Todas las US completadas
- [ ] Code review aprobado
- [ ] Tests >80% cobertura
- [ ] Demo exitosa
- [ ] Documentación actualizada

---

# 📊 PLANTILLA DE DAILY STANDUP

**Fecha:** YYYY-MM-DD  
**Participantes:** [Lista]

### [Nombre Desarrollador 1]
- ✅ **Ayer:** [Lo que hizo]
- 🎯 **Hoy:** [Lo que hará]
- ⚠️ **Impedimentos:** [Ninguno / Descripción]

### [Nombre Desarrollador 2]
- ✅ **Ayer:** 
- 🎯 **Hoy:** 
- ⚠️ **Impedimentos:** 

---

# 📈 PLANTILLA DE SPRINT REVIEW

## Sprint X Review
**Fecha:** YYYY-MM-DD  
**Participantes:** [Equipo + Stakeholders]

### User Stories Completadas:
- ✅ US-XXX: [Título] - [Demo]
- ✅ US-YYY: [Título] - [Demo]

### User Stories No Completadas:
- ❌ US-ZZZ: [Título] - [Razón]

### Velocity del Sprint:
- **Planificado:** XX SP
- **Completado:** YY SP
- **Velocity:** YY/XX = ZZ%

### Feedback de Stakeholders:
- [Comentario 1]
- [Comentario 2]

### Próximos Pasos:
- [Acción 1]
- [Acción 2]

---

# 🔄 PLANTILLA DE SPRINT RETROSPECTIVE

## Sprint X Retrospective
**Fecha:** YYYY-MM-DD  
**Facilitador:** [Scrum Master]

### ✅ ¿Qué fue bien?
- [Punto 1]
- [Punto 2]

### ⚠️ ¿Qué se puede mejorar?
- [Punto 1]
- [Punto 2]

### 💡 Acciones de Mejora:
| Acción | Responsable | Fecha Límite |
|--------|-------------|--------------|
| [Acción 1] | [Nombre] | [Fecha] |

### 📊 Métricas del Sprint:
- **Velocity:** XX SP
- **Bugs encontrados:** X
- **Cobertura tests:** XX%
- **Code review time:** X horas promedio

---

**Elaborado por:** Product Owner + Scrum Master  
**Fecha:** 2026-02-09  
**Versión:** 1.0

