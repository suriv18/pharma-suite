# 📅 PLAN DE IMPLEMENTACIÓN - PHARMA SUITE
## Roadmap de Desarrollo en Sprints
## Fecha Inicio: 2026-02-10
## Metodología: Scrum - Sprints de 2 semanas

---

## 🎯 OBJETIVO GENERAL

Desarrollar e implementar el sistema Pharma-Suite siguiendo arquitectura Clean Architecture + DDD + Hexagonal + CQRS, con enfoque incremental y entregas de valor continuo.

---

## 📊 RESUMEN EJECUTIVO

| Métrica | Valor |
|---------|-------|
| **Duración Total** | 24 semanas (6 meses) |
| **Total Sprints** | 12 sprints de 2 semanas |
| **Tablas a Implementar** | 63 tablas |
| **Módulos Principales** | 8 módulos |
| **Equipo Recomendado** | 5-7 personas |
| **Ceremonias Scrum** | Planning, Daily, Review, Retro |

---

## 👥 ROLES DEL EQUIPO

### Core Team:
- **1 Product Owner** - Define prioridades y valida entregas
- **1 Scrum Master** - Facilita ceremonias y elimina impedimentos
- **1 Arquitecto/Tech Lead** - Guía técnica y revisión de código
- **2-3 Backend Developers (Java/Spring)** - Desarrollo de APIs
- **1 Frontend Developer** - Interfaces de usuario
- **1 QA Engineer** - Testing y automatización

### Apoyo:
- **1 DBA** - Gestión de base de datos (part-time)
- **1 DevOps** - CI/CD y despliegues (part-time)

---

## 🎯 DEFINITION OF DONE (DoD)

### Por Sprint:
- ✅ Código desarrollado siguiendo Clean Architecture
- ✅ Entidades JPA creadas y mapeadas
- ✅ Repositorios (write/read) implementados
- ✅ Casos de uso (commands/queries) implementados
- ✅ DTOs y Mappers creados
- ✅ Controllers REST documentados (OpenAPI)
- ✅ Tests unitarios (>80% cobertura)
- ✅ Tests de integración para casos críticos
- ✅ Code review aprobado
- ✅ Documentación técnica actualizada
- ✅ Demo funcional al Product Owner
- ✅ Desplegado en ambiente de desarrollo

---

## 📈 VELOCITY ESPERADA

- **Sprint 0:** Setup (velocidad = 0 story points)
- **Sprint 1-2:** Velocidad baja (15-20 SP) - Curva de aprendizaje
- **Sprint 3-8:** Velocidad estable (25-30 SP) - Equipo maduro
- **Sprint 9-12:** Velocidad alta (30-35 SP) - Optimización

---

# 🚀 DETALLE DE SPRINTS

---

## 📦 SPRINT 0: SETUP Y FUNDAMENTOS
**Duración:** 1 semana (2026-02-10 al 2026-02-14)
**Objetivo:** Preparar infraestructura y configuración inicial

### 🎯 Objetivos:
- Configurar entorno de desarrollo
- Setup de base de datos PostgreSQL
- Configurar CI/CD pipeline
- Establecer estándares de código

### 📋 Tareas:

#### 1. Infraestructura (8h)
- [ ] Instalar PostgreSQL 16
- [ ] Crear base de datos `pharma_suite_dev`
- [ ] Ejecutar `schema.sql` completo
- [ ] Verificar 63 tablas creadas
- [ ] Configurar usuarios y permisos

#### 2. Proyecto Base (8h)
- [ ] Clonar/crear proyecto Spring Boot 3.2
- [ ] Configurar `application.yaml` (dev, test, prod)
- [ ] Configurar DataSource y JPA
- [ ] Setup de Flyway/Liquibase para migraciones
- [ ] Configurar logs (Logback)

#### 3. Estructura de Paquetes (4h)
- [ ] Crear estructura Clean Architecture:
  ```
  org.softprimesolutions.pharma/
  ├── domain/
  ├── application/
  ├── infrastructure/
  └── web/
  ```

#### 4. Dependencias Maven (4h)
- [ ] Spring Boot Starter Web
- [ ] Spring Boot Starter Data JPA
- [ ] PostgreSQL Driver
- [ ] Lombok
- [ ] MapStruct
- [ ] Validation API
- [ ] SpringDoc OpenAPI
- [ ] JUnit 5 + Mockito

#### 5. CI/CD (8h)
- [ ] Configurar GitHub Actions / Jenkins
- [ ] Pipeline: Build → Test → Deploy
- [ ] SonarQube para calidad de código
- [ ] Configurar ambientes (dev, qa, prod)

#### 6. Documentación (4h)
- [ ] README.md con instrucciones
- [ ] Guía de contribución
- [ ] Estándares de código
- [ ] Convenciones de nombres

**Entregables:**
- ✅ Proyecto base funcionando
- ✅ Base de datos operativa
- ✅ CI/CD configurado
- ✅ Documentación inicial

---

## 🔐 SPRINT 1: MÓDULO SEGURIDAD - PARTE 1
**Duración:** 2026-02-17 al 2026-02-28
**Story Points:** 18 SP

### 🎯 Objetivo:
Implementar autenticación, autorización y gestión de usuarios básica.

### 📋 User Stories:

#### US-001: Gestión de Usuarios (8 SP)
**Como** administrador  
**Quiero** gestionar usuarios del sistema  
**Para** controlar los accesos

**Criterios de Aceptación:**
- Crear usuario con datos completos
- Listar usuarios con paginación y filtros
- Actualizar datos de usuario
- Activar/Desactivar usuario
- Validación de email único
- Validación de username único
- Validación de documento único

**Tareas Técnicas:**
- [ ] Crear entidad JPA `UserEntity`
- [ ] Crear modelo dominio `User`
- [ ] Crear value objects: `UserId`, `Email`, `Username`
- [ ] Implementar `UserWriteRepository` (JPA)
- [ ] Implementar `UserReadRepository` (Query)
- [ ] Crear commands: `CreateUserCommand`, `UpdateUserCommand`
- [ ] Crear queries: `GetUserByIdQuery`, `ListUsersQuery`
- [ ] Implementar use cases: `CreateUserUseCase`, `UpdateUserUseCase`
- [ ] Implementar query handlers
- [ ] Crear DTOs: `CreateUserRequest`, `UserResponse`
- [ ] Crear mappers con MapStruct
- [ ] Crear `UserController` REST
- [ ] Tests unitarios (use cases)
- [ ] Tests de integración (controller)

**Endpoints:**
- `POST /api/v1/users` - Crear usuario
- `GET /api/v1/users` - Listar usuarios
- `GET /api/v1/users/{id}` - Obtener usuario
- `PUT /api/v1/users/{id}` - Actualizar usuario
- `PATCH /api/v1/users/{id}/status` - Cambiar estado

---

#### US-002: Gestión de Roles (5 SP)
**Como** administrador  
**Quiero** gestionar roles y permisos  
**Para** definir niveles de acceso

**Criterios de Aceptación:**
- Crear roles con jerarquía
- Asignar permisos a roles
- Listar roles con permisos
- Roles de sistema no editables

**Tareas Técnicas:**
- [ ] Crear entidades: `RoleEntity`, `PermissionEntity`, `RolePermissionEntity`
- [ ] Crear modelos dominio: `Role`, `Permission`
- [ ] Implementar repositorios (write/read)
- [ ] Crear commands: `CreateRoleCommand`, `AssignPermissionCommand`
- [ ] Crear queries: `GetRoleByIdQuery`, `ListRolesQuery`
- [ ] Implementar use cases
- [ ] Crear DTOs y mappers
- [ ] Crear `RoleController`
- [ ] Tests completos

**Endpoints:**
- `POST /api/v1/roles` - Crear rol
- `GET /api/v1/roles` - Listar roles
- `GET /api/v1/roles/{id}` - Obtener rol
- `POST /api/v1/roles/{id}/permissions` - Asignar permiso
- `DELETE /api/v1/roles/{id}/permissions/{permissionId}` - Quitar permiso

---

#### US-003: Autenticación JWT (5 SP)
**Como** usuario  
**Quiero** iniciar sesión con usuario y contraseña  
**Para** acceder al sistema

**Criterios de Aceptación:**
- Login con username/password
- Generar JWT token válido por 8 horas
- Refresh token válido por 30 días
- Registro de auditoría de login
- Bloqueo después de 5 intentos fallidos

**Tareas Técnicas:**
- [ ] Implementar `AuthenticationUseCase`
- [ ] Crear `JwtTokenService`
- [ ] Implementar `SecurityConfig` (Spring Security)
- [ ] Crear `JwtAuthenticationFilter`
- [ ] Implementar `RefreshTokenUseCase`
- [ ] Crear auditoría en `AuditLoginEntity`
- [ ] Encriptar contraseñas con BCrypt
- [ ] Crear `AuthController`
- [ ] Tests de seguridad

**Endpoints:**
- `POST /api/v1/auth/login` - Iniciar sesión
- `POST /api/v1/auth/refresh` - Refrescar token
- `POST /api/v1/auth/logout` - Cerrar sesión
- `POST /api/v1/auth/change-password` - Cambiar contraseña

---

**Entregables Sprint 1:**
- ✅ Módulo de usuarios funcionando
- ✅ Gestión de roles y permisos
- ✅ Autenticación JWT implementada
- ✅ 15+ tests automatizados
- ✅ API documentada en Swagger

---

## 🔐 SPRINT 2: MÓDULO SEGURIDAD - PARTE 2
**Duración:** 2026-03-03 al 2026-03-14
**Story Points:** 20 SP

### 🎯 Objetivo:
Completar módulo de seguridad con sucursales y auditoría avanzada.

### 📋 User Stories:

#### US-004: Gestión de Sucursales (8 SP)
**Como** administrador  
**Quiero** gestionar las sucursales (farmacias/boticas)  
**Para** controlar las ubicaciones de operación

**Criterios de Aceptación:**
- CRUD completo de sucursales
- Validación de RUC (11 dígitos)
- Validación de ubigeo (6 dígitos)
- Marcador de sucursal principal
- Datos de director técnico con colegiatura
- Fechas de licencia de funcionamiento

**Tareas Técnicas:**
- [ ] Crear `SucursalEntity` con todos los campos
- [ ] Crear modelo dominio `Sucursal`
- [ ] Value objects: `SucursalId`, `RUC`, `Ubigeo`
- [ ] Implementar repositorios
- [ ] Commands: Create, Update, Close
- [ ] Queries: GetById, List, GetPrincipal
- [ ] Use cases completos
- [ ] DTOs y mappers
- [ ] `SucursalController`
- [ ] Validaciones de negocio
- [ ] Tests

**Endpoints:**
- `POST /api/v1/sucursales` - Crear sucursal
- `GET /api/v1/sucursales` - Listar sucursales
- `GET /api/v1/sucursales/{id}` - Obtener sucursal
- `PUT /api/v1/sucursales/{id}` - Actualizar
- `PATCH /api/v1/sucursales/{id}/close` - Cerrar sucursal

---

#### US-005: Asignación de Roles a Usuarios (5 SP)
**Como** administrador  
**Quiero** asignar roles a usuarios con vigencias  
**Para** controlar permisos temporales

**Criterios de Aceptación:**
- Asignar múltiples roles a un usuario
- Definir fecha de vigencia desde/hasta
- Rol activo solo dentro de vigencia
- Historial de asignaciones
- Notificación de expiración próxima

**Tareas Técnicas:**
- [ ] Crear `UserRoleEntity`
- [ ] Implementar `AssignRoleToUserCommand`
- [ ] Implementar `RemoveRoleFromUserCommand`
- [ ] Query: `GetUserRolesQuery`
- [ ] Lógica de validación de vigencias
- [ ] Scheduler para verificar expiraciones
- [ ] Tests

**Endpoints:**
- `POST /api/v1/users/{userId}/roles` - Asignar rol
- `GET /api/v1/users/{userId}/roles` - Roles del usuario
- `DELETE /api/v1/users/{userId}/roles/{roleId}` - Quitar rol

---

#### US-006: Asignación de Sucursales a Usuarios (4 SP)
**Como** administrador  
**Quiero** asignar usuarios a sucursales  
**Para** controlar acceso por ubicación

**Criterios de Aceptación:**
- Usuario puede tener múltiples sucursales
- Sucursal por defecto obligatoria
- Validación de vigencias
- Filtros de datos por sucursal asignada

**Tareas Técnicas:**
- [ ] Crear `UserSucursalEntity`
- [ ] Commands: Assign, Remove, SetDefault
- [ ] Queries: GetUserSucursales
- [ ] Use cases
- [ ] Tests

**Endpoints:**
- `POST /api/v1/users/{userId}/sucursales` - Asignar sucursal
- `GET /api/v1/users/{userId}/sucursales` - Sucursales del usuario

---

#### US-007: Auditoría de Accesos (3 SP)
**Como** auditor  
**Quiero** ver el historial de accesos al sistema  
**Para** detectar actividades sospechosas

**Criterios de Aceptación:**
- Registro de todos los login (exitosos y fallidos)
- Datos de IP, user agent, fecha/hora
- Filtros por usuario, fecha, resultado
- Exportación a CSV/Excel

**Tareas Técnicas:**
- [ ] Crear `AuditLoginEntity`
- [ ] Implementar listener de login
- [ ] Query: `GetAuditLoginQuery`
- [ ] Controller para consultas
- [ ] Exportación
- [ ] Tests

**Endpoints:**
- `GET /api/v1/audit/login` - Consultar auditoría

---

**Entregables Sprint 2:**
- ✅ Gestión de sucursales completa
- ✅ Asignación de roles con vigencias
- ✅ Asignación de sucursales a usuarios
- ✅ Auditoría de accesos
- ✅ Sistema de seguridad 100% operativo

---

## 👥 SPRINT 3: MÓDULO PERSONAS (CLIENTES Y EMPLEADOS)
**Duración:** 2026-03-17 al 2026-03-28
**Story Points:** 22 SP

### 🎯 Objetivo:
Implementar gestión de clientes y empleados.

### 📋 User Stories:

#### US-008: Gestión de Clientes (10 SP)
**Como** vendedor  
**Quiero** registrar y consultar clientes  
**Para** realizar ventas

**Criterios de Aceptación:**
- Registrar personas naturales (DNI, CE, Pasaporte)
- Registrar personas jurídicas (RUC)
- Validación de documento único
- Datos de asegurado (código, tipo seguro, EPS)
- Búsqueda por nombre, documento, código asegurado
- Historial de compras del cliente

**Tareas Técnicas:**
- [ ] Crear `ClienteEntity` con todos los campos
- [ ] Modelo dominio `Cliente`
- [ ] Value objects: `ClienteId`, `DocumentoIdentidad`
- [ ] Repositorios (write/read)
- [ ] Commands: Create, Update
- [ ] Queries: GetById, Search, GetByDocumento
- [ ] Use cases con validaciones
- [ ] Integración con RENIEC (API externa) - Client Adapter
- [ ] Integración con SUNAT (API externa) - Client Adapter
- [ ] DTOs y mappers
- [ ] `ClienteController`
- [ ] Tests + mocks de APIs externas

**Endpoints:**
- `POST /api/v1/clientes` - Registrar cliente
- `GET /api/v1/clientes` - Listar/buscar clientes
- `GET /api/v1/clientes/{id}` - Obtener cliente
- `PUT /api/v1/clientes/{id}` - Actualizar cliente
- `GET /api/v1/clientes/documento/{tipo}/{numero}` - Buscar por documento
- `POST /api/v1/clientes/validate-reniec` - Validar DNI en RENIEC
- `POST /api/v1/clientes/validate-sunat` - Validar RUC en SUNAT

---

#### US-009: Gestión de Empleados (10 SP)
**Como** administrador de RRHH  
**Quiero** gestionar los empleados  
**Para** controlar el personal de la farmacia

**Criterios de Aceptación:**
- Registrar empleados con datos laborales
- Datos de profesionales de salud (colegiatura)
- Vinculación con usuario del sistema
- Asignación a sucursal
- Control de fechas de ingreso/cese
- Alertas de vencimiento de colegiatura

**Tareas Técnicas:**
- [ ] Crear `EmpleadoEntity`
- [ ] Modelo dominio `Empleado`
- [ ] Value objects: `EmpleadoId`, `Colegiatura`
- [ ] Repositorios
- [ ] Commands: Create, Update, Terminate
- [ ] Queries: GetById, List, GetBySucursal
- [ ] Use cases
- [ ] Validación de colegiatura vigente
- [ ] DTOs y mappers
- [ ] `EmpleadoController`
- [ ] Tests

**Endpoints:**
- `POST /api/v1/empleados` - Registrar empleado
- `GET /api/v1/empleados` - Listar empleados
- `GET /api/v1/empleados/{id}` - Obtener empleado
- `PUT /api/v1/empleados/{id}` - Actualizar
- `POST /api/v1/empleados/{id}/cese` - Registrar cese

---

#### US-010: Validación con APIs Externas (2 SP)
**Como** sistema  
**Quiero** integrar con RENIEC y SUNAT  
**Para** validar documentos automáticamente

**Criterios de Aceptación:**
- Validar DNI en RENIEC (mock o API real)
- Validar RUC en SUNAT (mock o API real)
- Manejo de timeouts y errores
- Cache de consultas por 30 días
- ACL (Anti-Corruption Layer) implementado

**Tareas Técnicas:**
- [ ] Crear `ReniecClient` en infrastructure/client
- [ ] Crear `SunatClient` en infrastructure/client
- [ ] DTOs externos aislados
- [ ] Mappers ACL (externo → interno)
- [ ] Error handling y traducción
- [ ] Resilience4j para circuit breaker
- [ ] Cache con Spring Cache
- [ ] Tests con WireMock

---

**Entregables Sprint 3:**
- ✅ Gestión completa de clientes
- ✅ Gestión completa de empleados
- ✅ Integración con RENIEC y SUNAT
- ✅ ACL implementado correctamente

---

## 📦 SPRINT 4: MÓDULO PRODUCTOS - PARTE 1 (CATÁLOGO)
**Duración:** 2026-03-31 al 2026-04-11
**Story Points:** 25 SP

### 🎯 Objetivo:
Implementar catálogo de productos con categorías y atributos.

### 📋 User Stories:

#### US-011: Gestión de Categorías (5 SP)
**Como** administrador  
**Quiero** gestionar categorías de productos  
**Para** organizar el inventario

**Criterios de Aceptación:**
- CRUD de categorías
- Jerarquía de hasta 5 niveles
- Clasificación por tipo de producto (medicamento, insumo, juguete, ropa, etc.)
- Atributos específicos por tipo
- No eliminar categorías con productos

**Tareas Técnicas:**
- [ ] Crear `CategoriaEntity`
- [ ] Modelo dominio `Categoria`
- [ ] Repositorios
- [ ] Commands: Create, Update
- [ ] Queries: GetById, GetTree, GetByTipo
- [ ] Use cases
- [ ] DTOs y mappers
- [ ] `CategoriaController`
- [ ] Tests

**Endpoints:**
- `POST /api/v1/categorias` - Crear categoría
- `GET /api/v1/categorias` - Listar categorías
- `GET /api/v1/categorias/tree` - Árbol jerárquico
- `GET /api/v1/categorias/{id}` - Obtener categoría

---

#### US-012: Gestión de Productos - Parte 1 (12 SP)
**Como** farmacéutico  
**Quiero** registrar productos en el catálogo  
**Para** mantener el inventario actualizado

**Criterios de Aceptación:**
- Registrar medicamentos con datos farmacéuticos completos
- Registrar insumos médicos
- Registrar productos de cuidado personal
- Registrar juguetes con edad recomendada
- Registrar ropa con tallas y colores
- Validaciones según tipo de producto
- Múltiples códigos: principal, barras, alterno
- Registro sanitario para productos regulados

**Tareas Técnicas:**
- [ ] Crear `ProductoEntity` (84 campos)
- [ ] Modelo dominio `Producto`
- [ ] Value objects: `ProductoId`, `CodigoBarras`, `RegistroSanitario`
- [ ] Repositorios (write/read)
- [ ] Commands: CreateProducto, UpdateProducto
- [ ] Queries: GetById, Search, GetByCategoria
- [ ] Use cases con validaciones por tipo
- [ ] Políticas de dominio para validación
- [ ] DTOs específicos por tipo de producto
- [ ] Mappers
- [ ] `ProductoController`
- [ ] Tests exhaustivos

**Endpoints:**
- `POST /api/v1/productos` - Registrar producto
- `GET /api/v1/productos` - Listar/buscar productos
- `GET /api/v1/productos/{id}` - Obtener producto
- `PUT /api/v1/productos/{id}` - Actualizar producto
- `GET /api/v1/productos/codigo-barras/{codigo}` - Buscar por código de barras

---

#### US-013: Atributos Dinámicos de Productos (5 SP)
**Como** administrador  
**Quiero** definir atributos personalizados por producto  
**Para** manejar características específicas

**Criterios de Aceptación:**
- Agregar atributos clave-valor
- Tipos de dato: STRING, NUMBER, BOOLEAN, DATE
- Atributos filtrables en búsquedas
- Orden de visualización

**Tareas Técnicas:**
- [ ] Crear `ProductoAtributoEntity`
- [ ] Repositorio
- [ ] Commands: AddAttribute, UpdateAttribute, RemoveAttribute
- [ ] Queries: GetProductAttributes
- [ ] Use cases
- [ ] Tests

**Endpoints:**
- `POST /api/v1/productos/{id}/atributos` - Agregar atributo
- `GET /api/v1/productos/{id}/atributos` - Listar atributos

---

#### US-014: Búsqueda Avanzada de Productos (3 SP)
**Como** usuario  
**Quiero** buscar productos con múltiples filtros  
**Para** encontrar rápidamente lo que necesito

**Criterios de Aceptación:**
- Búsqueda por nombre, código, código de barras
- Filtros: categoría, tipo, laboratorio, principio activo
- Filtros específicos: talla, color, edad (según tipo)
- Paginación y ordenamiento
- Búsqueda con texto completo

**Tareas Técnicas:**
- [ ] Implementar Specification Pattern
- [ ] Query: `SearchProductosQuery` con filtros dinámicos
- [ ] Read model optimizado
- [ ] Índices en BD verificados
- [ ] Tests de performance

**Endpoints:**
- `GET /api/v1/productos/search` - Búsqueda avanzada

---

**Entregables Sprint 4:**
- ✅ Catálogo de productos completo
- ✅ Soporte para 7 tipos de productos
- ✅ Atributos dinámicos funcionando
- ✅ Búsqueda avanzada optimizada

---

## 📦 SPRINT 5: MÓDULO PRODUCTOS - PARTE 2 (PRECIOS Y PROVEEDORES)
**Duración:** 2026-04-14 al 2026-04-25
**Story Points:** 25 SP

### 🎯 Objetivo:
Implementar gestión de precios, listas y proveedores.

### 📋 User Stories:

#### US-015: Gestión de Proveedores (8 SP)
**Como** comprador  
**Quiero** gestionar proveedores  
**Para** realizar compras

**Criterios de Aceptación:**
- CRUD de proveedores
- Datos comerciales: condiciones, crédito, cuenta bancaria
- Calificación de proveedores
- Datos de contacto principal
- Validación de RUC

**Tareas Técnicas:**
- [ ] Crear `ProveedorEntity`
- [ ] Modelo dominio `Proveedor`
- [ ] Repositorios
- [ ] Commands y Queries
- [ ] Use cases
- [ ] DTOs y mappers
- [ ] `ProveedorController`
- [ ] Tests

**Endpoints:**
- `POST /api/v1/proveedores`
- `GET /api/v1/proveedores`
- `GET /api/v1/proveedores/{id}`
- `PUT /api/v1/proveedores/{id}`

---

#### US-016: Listas de Precios (8 SP)
**Como** gerente comercial  
**Quiero** gestionar múltiples listas de precios  
**Para** aplicar precios diferenciados

**Criterios de Aceptación:**
- Crear listas de precios con vigencias
- Asignar precios por producto y lista
- Precios por sucursal (opcional)
- Lista de precio por defecto
- Historial de cambios de precio

**Tareas Técnicas:**
- [ ] Crear `ListaPrecioEntity`, `PrecioProductoEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands: CreateList, SetPrice
- [ ] Queries: GetActivePriceList, GetProductPrice
- [ ] Use cases con lógica de vigencias
- [ ] DTOs y mappers
- [ ] Controllers
- [ ] Tests

**Endpoints:**
- `POST /api/v1/listas-precios`
- `GET /api/v1/listas-precios`
- `POST /api/v1/listas-precios/{id}/productos/{productoId}/precio`
- `GET /api/v1/productos/{id}/precio` - Obtener precio vigente

---

#### US-017: Promociones (6 SP)
**Como** gerente de marketing  
**Quiero** crear promociones y descuentos  
**Para** impulsar ventas

**Criterios de Aceptación:**
- Crear promociones con vigencias
- Tipos: descuento %, monto fijo, 2x1, bonificación
- Aplicable a productos o categorías
- Aplicable a sucursales específicas
- Acumulable o no con otras promociones
- Código promocional opcional

**Tareas Técnicas:**
- [ ] Crear `PromocionEntity`, `PromocionDetalleEntity`, `PromocionSucursalEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands y Queries
- [ ] Use cases con reglas de negocio complejas
- [ ] Motor de cálculo de promociones
- [ ] DTOs y mappers
- [ ] Controllers
- [ ] Tests exhaustivos

**Endpoints:**
- `POST /api/v1/promociones`
- `GET /api/v1/promociones`
- `GET /api/v1/promociones/activas`
- `POST /api/v1/promociones/{id}/productos`

---

#### US-018: Tipos de Cambio (3 SP)
**Como** contador  
**Quiero** registrar tipos de cambio diarios  
**Para** operaciones en moneda extranjera

**Tareas Técnicas:**
- [ ] Crear `TipoCambioEntity`
- [ ] Repositorio
- [ ] Commands y Queries
- [ ] Integración con API externa (opcional)
- [ ] Controller
- [ ] Tests

**Endpoints:**
- `POST /api/v1/tipos-cambio`
- `GET /api/v1/tipos-cambio/fecha/{fecha}`

---

**Entregables Sprint 5:**
- ✅ Gestión de proveedores
- ✅ Listas de precios multi-nivel
- ✅ Sistema de promociones
- ✅ Tipos de cambio

---

## 📦 SPRINT 6: MÓDULO INVENTARIO - PARTE 1 (LOTES Y STOCK)
**Duración:** 2026-04-28 al 2026-05-09
**Story Points:** 28 SP

### 🎯 Objetivo:
Implementar control de lotes, stock y ubicaciones.

### 📋 User Stories:

#### US-019: Gestión de Lotes (8 SP)
**Como** almacenero  
**Quiero** registrar lotes de productos  
**Para** trazabilidad completa

**Criterios de Aceptación:**
- Registrar lotes con fechas de fabricación/vencimiento
- Registro sanitario por lote
- Control de cantidades inicial/disponible
- Alertas de vencimiento próximo
- Trazabilidad de proveedor

**Tareas Técnicas:**
- [ ] Crear `LoteEntity`
- [ ] Modelo dominio `Lote`
- [ ] Repositorios
- [ ] Commands y Queries
- [ ] Use cases
- [ ] Validaciones de fechas
- [ ] DTOs y mappers
- [ ] Controller
- [ ] Tests

**Endpoints:**
- `POST /api/v1/lotes`
- `GET /api/v1/lotes`
- `GET /api/v1/lotes/producto/{productoId}`
- `GET /api/v1/lotes/proximos-vencer`

---

#### US-020: Ubicaciones de Almacén (5 SP)
**Como** almacenero  
**Quiero** definir ubicaciones físicas en el almacén  
**Para** localizar productos rápidamente

**Criterios de Aceptación:**
- Definir pasillo-estante-nivel
- Zonas diferenciadas (refrigeración, controlados, etc.)
- Control de temperatura por zona
- Capacidad máxima

**Tareas Técnicas:**
- [ ] Crear `UbicacionAlmacenEntity`
- [ ] Modelo dominio
- [ ] Repositorios
- [ ] Commands y Queries
- [ ] Use cases
- [ ] Tests

**Endpoints:**
- `POST /api/v1/ubicaciones`
- `GET /api/v1/ubicaciones/sucursal/{sucursalId}`

---

#### US-021: Control de Stock (10 SP)
**Como** sistema  
**Quiero** mantener stock actualizado por producto-lote-sucursal  
**Para** control preciso del inventario

**Criterios de Aceptación:**
- Stock disponible, reservado, comprometido
- Stock físico = disponible + reservado + comprometido
- Stock mínimo y punto de reorden
- Alertas de stock bajo
- Kardex valorizado

**Tareas Técnicas:**
- [ ] Crear `StockProductoEntity`
- [ ] Modelo dominio `Stock`
- [ ] Repositorios
- [ ] Commands: AdjustStock, ReserveStock, ReleaseStock
- [ ] Queries: GetStock, GetStockBySucursal
- [ ] Use cases con validaciones críticas
- [ ] Eventos de dominio: StockBelowMinimum
- [ ] DTOs y mappers
- [ ] Controller
- [ ] Tests + tests de concurrencia

**Endpoints:**
- `GET /api/v1/stock/producto/{productoId}/sucursal/{sucursalId}`
- `GET /api/v1/stock/bajo-minimo`
- `POST /api/v1/stock/reservar`

---

#### US-022: Movimientos de Inventario (5 SP)
**Como** sistema  
**Quiero** registrar todos los movimientos de inventario  
**Para** trazabilidad y kardex

**Criterios de Aceptación:**
- Registrar: ingresos, salidas, ajustes, transferencias
- Datos completos: cantidad, costo, documento
- Kardex por producto
- Aprobación para ciertos tipos de movimiento

**Tareas Técnicas:**
- [ ] Crear `MovimientoInventarioEntity`
- [ ] Modelo dominio
- [ ] Repositorios
- [ ] Command: RegisterMovement
- [ ] Queries: GetKardex, GetMovements
- [ ] Use cases
- [ ] Tests

**Endpoints:**
- `POST /api/v1/movimientos-inventario`
- `GET /api/v1/movimientos-inventario/kardex/{productoId}`

---

**Entregables Sprint 6:**
- ✅ Control de lotes con trazabilidad
- ✅ Ubicaciones de almacén
- ✅ Stock multi-nivel funcionando
- ✅ Kardex completo

---

## 📦 SPRINT 7: MÓDULO INVENTARIO - PARTE 2 (AJUSTES Y TRANSFERENCIAS)
**Duración:** 2026-05-12 al 2026-05-23
**Story Points:** 25 SP

### 🎯 Objetivo:
Implementar ajustes de inventario y transferencias entre sucursales.

### 📋 User Stories:

#### US-023: Ajustes de Inventario (10 SP)
**Como** almacenero  
**Quiero** realizar ajustes de inventario  
**Para** corregir diferencias en el stock

**Criterios de Aceptación:**
- Crear ajuste con motivo
- Detalle por producto con diferencias
- Requiere autorización
- Workflow: Solicitado → Autorizado → Aplicado
- Impacto en stock y kardex

**Tareas Técnicas:**
- [ ] Crear `AjusteInventarioEntity`, `AjusteDetalleEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands: CreateAdjustment, AuthorizeAdjustment, ApplyAdjustment
- [ ] Queries
- [ ] Use cases con workflow
- [ ] Event sourcing (opcional)
- [ ] Tests

**Endpoints:**
- `POST /api/v1/ajustes-inventario`
- `GET /api/v1/ajustes-inventario`
- `POST /api/v1/ajustes-inventario/{id}/autorizar`
- `POST /api/v1/ajustes-inventario/{id}/aplicar`

---

#### US-024: Transferencias entre Sucursales (12 SP)
**Como** gerente  
**Quiero** transferir productos entre sucursales  
**Para** balancear inventarios

**Criterios de Aceptación:**
- Crear transferencia desde sucursal origen
- Workflow: Solicitada → Autorizada → Enviada → Recibida
- Diferencias en recepción
- Impacto en stock de ambas sucursales
- Guía de remisión

**Tareas Técnicas:**
- [ ] Crear `TransferenciaStockEntity`, `TransferenciaDetalleEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands: Request, Authorize, Send, Receive
- [ ] Queries
- [ ] Use cases con state machine
- [ ] Saga pattern para coordinación
- [ ] Tests + tests de transacciones

**Endpoints:**
- `POST /api/v1/transferencias`
- `GET /api/v1/transferencias`
- `POST /api/v1/transferencias/{id}/autorizar`
- `POST /api/v1/transferencias/{id}/enviar`
- `POST /api/v1/transferencias/{id}/recibir`

---

#### US-025: Alertas de Inventario (3 SP)
**Como** sistema  
**Quiero** generar alertas automáticas  
**Para** prevenir problemas

**Criterios de Aceptación:**
- Alerta de stock bajo mínimo
- Alerta de productos próximos a vencer (90, 60, 30 días)
- Alerta de productos vencidos
- Notificaciones por email/sistema

**Tareas Técnicas:**
- [ ] Crear `AlertaVencimientoEntity`, `AlertaStockMinimoEntity`
- [ ] Scheduled jobs
- [ ] Commands: GenerateAlerts
- [ ] Queries: GetPendingAlerts
- [ ] Event handlers
- [ ] Notification service
- [ ] Tests

**Endpoints:**
- `GET /api/v1/alertas/vencimientos`
- `GET /api/v1/alertas/stock-minimo`

---

**Entregables Sprint 7:**
- ✅ Ajustes de inventario con workflow
- ✅ Transferencias entre sucursales
- ✅ Sistema de alertas automáticas
- ✅ Módulo inventario completo

---

## 🛒 SPRINT 8: MÓDULO COMPRAS - PARTE 1
**Duración:** 2026-05-26 al 2026-06-06
**Story Points:** 28 SP

### 🎯 Objetivo:
Implementar órdenes de compra y recepción de mercadería.

### 📋 User Stories:

#### US-026: Órdenes de Compra (12 SP)
**Como** comprador  
**Quiero** generar órdenes de compra  
**Para** solicitar productos a proveedores

**Criterios de Aceptación:**
- Crear OC con productos y cantidades
- Cálculo de totales con IGV
- Multi-moneda con tipo de cambio
- Workflow: Borrador → Aprobada → Enviada → Recibida (parcial/total)
- Generar PDF

**Tareas Técnicas:**
- [ ] Crear `OrdenCompraEntity`, `OrdenCompraDetalleEntity`
- [ ] Modelos dominio con aggregate
- [ ] Repositorios
- [ ] Commands: Create, Approve, Send, Close
- [ ] Queries
- [ ] Use cases con cálculos
- [ ] PDF generation service
- [ ] Tests

**Endpoints:**
- `POST /api/v1/ordenes-compra`
- `GET /api/v1/ordenes-compra`
- `GET /api/v1/ordenes-compra/{id}`
- `POST /api/v1/ordenes-compra/{id}/aprobar`
- `GET /api/v1/ordenes-compra/{id}/pdf`

---

#### US-027: Recepción de Mercadería (13 SP)
**Como** almacenero  
**Quiero** recepcionar mercadería de proveedores  
**Para** ingresar al inventario

**Criterios de Aceptación:**
- Recepción con o sin OC
- Registro de lotes y vencimientos
- Diferencias entre OC y recibido
- Asignación a ubicaciones
- Generación de lotes automática
- Actualización de stock
- Validación de documentos (factura, guía)

**Tareas Técnicas:**
- [ ] Crear `RecepcionCompraEntity`, `RecepcionDetalleEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands: CreateRecepcion, ValidateRecepcion, ConfirmRecepcion
- [ ] Queries
- [ ] Use cases complejos
- [ ] Integración con Lotes y Stock
- [ ] Saga para transacción distribuida
- [ ] Tests exhaustivos

**Endpoints:**
- `POST /api/v1/recepciones-compra`
- `GET /api/v1/recepciones-compra`
- `POST /api/v1/recepciones-compra/{id}/confirmar`

---

#### US-028: Validación de Documentos (3 SP)
**Como** contador  
**Quiero** validar facturas y guías  
**Para** cumplir con normas contables

**Tareas Técnicas:**
- [ ] Validaciones de series y numeración
- [ ] Validación de RUC en SUNAT
- [ ] Detección de duplicados
- [ ] Tests

---

**Entregables Sprint 8:**
- ✅ Órdenes de compra completas
- ✅ Recepción de mercadería funcionando
- ✅ Integración con inventario

---

## 🛒 SPRINT 9: MÓDULO COMPRAS - PARTE 2 (CUENTAS POR PAGAR Y PAGOS)
**Duración:** 2026-06-09 al 2026-06-20
**Story Points:** 25 SP

### 📋 User Stories:

#### US-029: Cuentas por Pagar (10 SP)
**Como** contador  
**Quiero** controlar las deudas con proveedores  
**Para** gestionar pagos

**Criterios de Aceptación:**
- Generar cuenta por pagar desde recepción
- Cálculo de días vencidos
- Estados: Pendiente, Pagada Parcial, Pagada Total
- Consulta de deudas por proveedor
- Reporte de antigüedad de saldos

**Tareas Técnicas:**
- [ ] Crear `CuentaPorPagarEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands y Queries
- [ ] Use cases
- [ ] Scheduled job para calcular vencimientos
- [ ] Tests

**Endpoints:**
- `GET /api/v1/cuentas-por-pagar`
- `GET /api/v1/cuentas-por-pagar/proveedor/{proveedorId}`
- `GET /api/v1/cuentas-por-pagar/vencidas`

---

#### US-030: Pagos a Proveedores (12 SP)
**Como** tesorero  
**Quiero** registrar pagos a proveedores  
**Para** cancelar deudas

**Criterios de Aceptación:**
- Registrar pago aplicado a una o más facturas
- Múltiples medios de pago
- Multi-moneda
- Conciliación bancaria
- Generar comprobante de pago
- Actualización automática de saldos

**Tareas Técnicas:**
- [ ] Crear `PagoProveedorEntity`, `PagoProveedorDetalleEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands: RegisterPayment, ApplyPayment
- [ ] Queries
- [ ] Use cases con aplicación de pagos
- [ ] PDF generation
- [ ] Tests

**Endpoints:**
- `POST /api/v1/pagos-proveedores`
- `GET /api/v1/pagos-proveedores`
- `GET /api/v1/pagos-proveedores/{id}/pdf`

---

#### US-031: Reportes de Compras (3 SP)
**Como** gerente  
**Quiero** ver reportes de compras  
**Para** analizar el negocio

**Tareas Técnicas:**
- [ ] Query: ComprasPorPeriodo
- [ ] Query: ComprasPorProveedor
- [ ] Query: ComprasPorProducto
- [ ] Exportación a Excel
- [ ] Tests

**Endpoints:**
- `GET /api/v1/reportes/compras/periodo`
- `GET /api/v1/reportes/compras/proveedor`

---

**Entregables Sprint 9:**
- ✅ Cuentas por pagar
- ✅ Pagos a proveedores
- ✅ Reportes de compras
- ✅ Módulo compras completo

---

## 💰 SPRINT 10: MÓDULO VENTAS - PARTE 1 (POS Y CAJA)
**Duración:** 2026-06-23 al 2026-07-04
**Story Points:** 30 SP

### 🎯 Objetivo:
Implementar punto de venta y control de caja.

### 📋 User Stories:

#### US-032: Control de Caja (8 SP)
**Como** cajero  
**Quiero** aperturar y cerrar caja  
**Para** controlar el efectivo

**Criterios de Aceptación:**
- Apertura con monto inicial
- Cierre con arqueo y diferencias
- Estados: Abierta, Cerrada, Cuadrada
- Movimientos de caja (ingresos/egresos)
- Conciliación de medios de pago

**Tareas Técnicas:**
- [ ] Crear `CajaEntity`, `MovimientoCajaEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands: Open, Close, AddMovement
- [ ] Queries
- [ ] Use cases
- [ ] PDF de cierre de caja
- [ ] Tests

**Endpoints:**
- `POST /api/v1/cajas/aperturar`
- `POST /api/v1/cajas/{id}/cerrar`
- `GET /api/v1/cajas/activa`
- `POST /api/v1/cajas/{id}/movimientos`

---

#### US-033: Punto de Venta - Registro de Venta (15 SP)
**Como** vendedor  
**Quiero** registrar ventas de productos  
**Para** atender a clientes

**Criterios de Aceptación:**
- Buscar productos por código/nombre
- Agregar productos al carrito
- Aplicar descuentos por línea y globales
- Aplicar promociones automáticas
- Múltiples medios de pago
- Selección de cliente (opcional)
- Cálculo de IGV y totales
- Generación de comprobante
- Actualización de stock automática
- Impresión de ticket

**Tareas Técnicas:**
- [ ] Crear `VentaEntity`, `VentaDetalleEntity`, `VentaPagoEntity`
- [ ] Modelos dominio con aggregate complejo
- [ ] Repositorios
- [ ] Commands: CreateSale, AddItem, RemoveItem, ApplyDiscount, CompleteSale
- [ ] Motor de cálculo de precios y descuentos
- [ ] Motor de aplicación de promociones
- [ ] Integración con Stock (reserva)
- [ ] Use cases complejos
- [ ] Saga para venta completa
- [ ] Tests exhaustivos

**Endpoints:**
- `POST /api/v1/ventas`
- `POST /api/v1/ventas/{id}/items`
- `POST /api/v1/ventas/{id}/descuento`
- `POST /api/v1/ventas/{id}/completar`
- `GET /api/v1/ventas/{id}`

---

#### US-034: Generación de Series y Correlativos (3 SP)
**Como** sistema  
**Quiero** controlar series de comprobantes  
**Para** numeración secuencial

**Tareas Técnicas:**
- [ ] Crear `SerieDocumentoEntity`
- [ ] Repositorio
- [ ] Command: GetNextNumber (con lock)
- [ ] Tests de concurrencia

---

#### US-035: Búsqueda Rápida de Productos en POS (4 SP)
**Como** vendedor  
**Quiero** buscar productos rápidamente  
**Para** agilizar ventas

**Criterios de Aceptación:**
- Búsqueda por código de barras (con scanner)
- Búsqueda por nombre (autocompletado)
- Filtro por categoría
- Mostrar stock disponible
- Mostrar precio vigente
- Cache en frontend

**Tareas Técnicas:**
- [ ] Query optimizada con índices
- [ ] DTO ligero para POS
- [ ] Cache Redis
- [ ] Tests de performance

**Endpoints:**
- `GET /api/v1/pos/productos/search`
- `GET /api/v1/pos/productos/codigo-barras/{codigo}`

---

**Entregables Sprint 10:**
- ✅ Control de caja funcionando
- ✅ Punto de venta operativo
- ✅ Motor de promociones integrado
- ✅ Actualización de stock automática

---

## 💰 SPRINT 11: MÓDULO VENTAS - PARTE 2 (RECETAS Y FACTURACIÓN ELECTRÓNICA)
**Duración:** 2026-07-07 al 2026-07-18
**Story Points:** 30 SP

### 📋 User Stories:

#### US-036: Recetas Médicas (10 SP)
**Como** farmacéutico  
**Quiero** registrar y dispensar recetas médicas  
**Para** cumplir normativa DIGEMID

**Criterios de Aceptación:**
- Registrar receta con datos del médico
- Validación farmacéutica
- Dispensación con sustitución terapéutica
- Vinculación con venta
- Recetas controladas (libro de estupefacientes)

**Tareas Técnicas:**
- [ ] Crear `RecetaMedicaEntity`, `RecetaDetalleEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands: Register, Validate, Dispense
- [ ] Queries
- [ ] Use cases con validaciones
- [ ] Integración con libro estupefacientes
- [ ] Tests

**Endpoints:**
- `POST /api/v1/recetas`
- `GET /api/v1/recetas`
- `POST /api/v1/recetas/{id}/validar`
- `POST /api/v1/recetas/{id}/dispensar`

---

#### US-037: Facturación Electrónica SUNAT (15 SP)
**Como** sistema  
**Quiero** emitir comprobantes electrónicos  
**Para** cumplir con SUNAT

**Criterios de Aceptación:**
- Generar XML UBL 2.1
- Firmar digitalmente con certificado
- Enviar a OSE/SUNAT
- Recibir CDR (constancia)
- Almacenar XML y CDR
- Generar PDF con QR
- Reintentos automáticos en caso de falla
- Consulta de estado

**Tareas Técnicas:**
- [ ] Crear `ComprobanteElectronicoEntity`
- [ ] Servicio de generación XML (UBL 2.1)
- [ ] Servicio de firma digital
- [ ] Client para OSE/SUNAT
- [ ] Commands: Generate, Sign, Send, ProcessCDR
- [ ] Queries
- [ ] Use cases
- [ ] Scheduled job para reintentos
- [ ] PDF generation con QR
- [ ] Tests + mocks

**Endpoints:**
- `POST /api/v1/comprobantes-electronicos/{ventaId}/generar`
- `POST /api/v1/comprobantes-electronicos/{id}/enviar`
- `GET /api/v1/comprobantes-electronicos/{id}/pdf`
- `GET /api/v1/comprobantes-electronicos/{id}/xml`

---

#### US-038: Notas de Crédito (5 SP)
**Como** vendedor  
**Quiero** emitir notas de crédito  
**Para** anular/corregir ventas

**Criterios de Aceptación:**
- Motivos configurables
- Vinculación con comprobante afectado
- Anulación total o parcial
- Envío a SUNAT
- Actualización de stock

**Tareas Técnicas:**
- [ ] Crear `NotaCreditoEntity`, `NotaCreditoDetalleEntity`
- [ ] Modelos dominio
- [ ] Repositorios
- [ ] Commands: Create, Authorize, Send
- [ ] Queries
- [ ] Use cases
- [ ] Integración con facturación electrónica
- [ ] Tests

**Endpoints:**
- `POST /api/v1/notas-credito`
- `GET /api/v1/notas-credito`
- `POST /api/v1/notas-credito/{id}/enviar`

---

**Entregables Sprint 11:**
- ✅ Dispensación de recetas
- ✅ Facturación electrónica SUNAT
- ✅ Notas de crédito
- ✅ Módulo ventas completo

---

## 📊 SPRINT 12: REPORTES, AUDITORÍA Y CIERRE
**Duración:** 2026-07-21 al 2026-08-01
**Story Points:** 25 SP

### 🎯 Objetivo:
Completar reportes, auditoría y preparar para producción.

### 📋 User Stories:

#### US-039: Dashboard Gerencial (8 SP)
**Como** gerente  
**Quiero** ver indicadores clave  
**Para** tomar decisiones

**Criterios de Aceptación:**
- Ventas del día/mes/año
- Productos más vendidos
- Stock crítico
- Cuentas por cobrar/pagar
- Rentabilidad
- Gráficos interactivos

**Tareas Técnicas:**
- [ ] Queries agregadas optimizadas
- [ ] DTOs para dashboard
- [ ] Controller
- [ ] Cache en Redis
- [ ] Tests

**Endpoints:**
- `GET /api/v1/dashboard/ventas`
- `GET /api/v1/dashboard/productos-top`
- `GET /api/v1/dashboard/stock-critico`

---

#### US-040: Auditoría de Operaciones (5 SP)
**Como** auditor  
**Quiero** ver trazabilidad de operaciones  
**Para** control interno

**Criterios de Aceptación:**
- Registro automático de cambios (CRUD)
- Datos antes/después
- Usuario y fecha/hora
- IP del cliente
- Filtros avanzados

**Tareas Técnicas:**
- [ ] Crear `AuditoriaOperacionesEntity`
- [ ] Interceptor de Hibernate para audit
- [ ] Repositorio
- [ ] Queries
- [ ] Controller
- [ ] Tests

**Endpoints:**
- `GET /api/v1/auditoria/operaciones`

---

#### US-041: Parámetros del Sistema (3 SP)
**Como** administrador  
**Quiero** configurar parámetros  
**Para** personalizar el sistema

**Tareas Técnicas:**
- [ ] Crear `ParametroSistemaEntity`
- [ ] CRUD básico
- [ ] Cache de parámetros
- [ ] Tests

**Endpoints:**
- `GET /api/v1/parametros`
- `PUT /api/v1/parametros/{codigo}`

---

#### US-042: Exportación de Reportes (4 SP)
**Como** usuario  
**Quiero** exportar reportes a Excel/PDF  
**Para** análisis offline

**Tareas Técnicas:**
- [ ] Servicio de exportación Excel (Apache POI)
- [ ] Servicio de exportación PDF (iText)
- [ ] Endpoints genéricos
- [ ] Tests

---

#### US-043: Preparación para Producción (5 SP)
**Tareas:**
- [ ] Configuración de producción
- [ ] Scripts de migración
- [ ] Backup y restore procedures
- [ ] Monitoring con Actuator
- [ ] Healthchecks
- [ ] Documentation completa (OpenAPI)
- [ ] Guía de despliegue
- [ ] Capacitación a usuarios
- [ ] Plan de rollback

---

**Entregables Sprint 12:**
- ✅ Dashboard gerencial
- ✅ Auditoría completa
- ✅ Parámetros configurables
- ✅ Exportación de reportes
- ✅ Sistema listo para producción

---

# 📋 RESUMEN DE MÓDULOS POR SPRINT

| Sprint | Módulo | Story Points | Estado |
|--------|--------|--------------|--------|
| 0 | Setup e Infraestructura | - | ⏳ |
| 1 | Seguridad - Parte 1 | 18 | ⏳ |
| 2 | Seguridad - Parte 2 | 20 | ⏳ |
| 3 | Personas (Clientes/Empleados) | 22 | ⏳ |
| 4 | Productos - Parte 1 (Catálogo) | 25 | ⏳ |
| 5 | Productos - Parte 2 (Precios) | 25 | ⏳ |
| 6 | Inventario - Parte 1 (Stock) | 28 | ⏳ |
| 7 | Inventario - Parte 2 (Ajustes) | 25 | ⏳ |
| 8 | Compras - Parte 1 (OC y Recepción) | 28 | ⏳ |
| 9 | Compras - Parte 2 (Pagos) | 25 | ⏳ |
| 10 | Ventas - Parte 1 (POS) | 30 | ⏳ |
| 11 | Ventas - Parte 2 (FE SUNAT) | 30 | ⏳ |
| 12 | Reportes y Cierre | 25 | ⏳ |
| **TOTAL** | | **301 SP** | |

---

# 🎯 HITOS PRINCIPALES

| Hito | Fecha | Descripción |
|------|-------|-------------|
| **H1: Setup Completo** | 2026-02-14 | Infraestructura lista |
| **H2: Seguridad Completa** | 2026-03-14 | Autenticación y autorización |
| **H3: Catálogo de Productos** | 2026-04-25 | Productos, precios, proveedores |
| **H4: Inventario Completo** | 2026-05-23 | Control total de inventario |
| **H5: Compras Operativo** | 2026-06-20 | Módulo compras funcionando |
| **H6: Ventas Operativo** | 2026-07-18 | POS y facturación electrónica |
| **H7: Go-Live** | 2026-08-01 | Sistema en producción |

---

# 📈 MÉTRICAS DE ÉXITO

### Técnicas:
- ✅ Cobertura de tests > 80%
- ✅ 0 vulnerabilidades críticas (SonarQube)
- ✅ Code smells < 100
- ✅ Deuda técnica < 5 días
- ✅ Tiempo de respuesta API < 200ms (p95)
- ✅ Disponibilidad > 99%

### Funcionales:
- ✅ 43 User Stories completadas
- ✅ 63 tablas implementadas
- ✅ 100+ endpoints REST
- ✅ 8 módulos operativos
- ✅ 0 bugs críticos en producción

### Negocio:
- ✅ Sistema procesando ventas reales
- ✅ Usuarios capacitados
- ✅ Documentación completa
- ✅ Cumplimiento regulatorio (SUNAT, DIGEMID)

---

# 🚨 RIESGOS Y MITIGACIÓN

| Riesgo | Probabilidad | Impacto | Mitigación |
|--------|--------------|---------|------------|
| Integración SUNAT compleja | Alta | Alto | Usar OSE intermediario, mocks para testing |
| Performance en consultas | Media | Medio | Optimizar con índices, cache Redis |
| Cambios de alcance | Media | Alto | Definition of Done estricta, backlog priorizado |
| Rotación de equipo | Baja | Alto | Documentación continua, pair programming |
| Bugs en producción | Media | Alto | Testing exhaustivo, despliegue gradual |

---

# 📚 ENTREGABLES FINALES

1. ✅ Código fuente en GitHub
2. ✅ Base de datos con 63 tablas
3. ✅ API REST con 100+ endpoints
4. ✅ Documentación OpenAPI (Swagger)
5. ✅ Tests automatizados (>80% cobertura)
6. ✅ Pipeline CI/CD funcionando
7. ✅ Manual de usuario
8. ✅ Manual técnico
9. ✅ Guía de despliegue
10. ✅ Plan de capacitación

---

# 🎓 CAPACITACIÓN

### Sprint 11-12:
- **Usuarios finales** (8 horas):
  - Uso del POS
  - Gestión de inventario
  - Consultas y reportes

- **Administradores** (4 horas):
  - Configuración del sistema
  - Gestión de usuarios
  - Parámetros

- **Técnicos** (8 horas):
  - Arquitectura del sistema
  - Despliegue y mantenimiento
  - Troubleshooting

---

# 📞 CONTACTO Y SOPORTE

**Product Owner:** [Nombre]  
**Scrum Master:** [Nombre]  
**Tech Lead:** [Nombre]  
**Email:** pharma-suite@softprimesolutions.org  

---

**Elaborado por:** Arquitecto de Software Senior  
**Fecha:** 2026-02-09  
**Versión:** 1.0  
**Estado:** ✅ APROBADO PARA EJECUCIÓN  

---

🚀 **¡LISTOS PARA ARRANCAR EL PROYECTO!** 🚀

