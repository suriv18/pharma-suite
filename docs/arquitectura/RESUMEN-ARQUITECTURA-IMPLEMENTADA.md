# ESTRUCTURA DE ARQUITECTURA IMPLEMENTADA - PHARMA SUITE

**Fecha de Implementación:** 2026-02-08  
**Arquitectura:** Clean Architecture + DDD + Ports & Adapters + CQRS  
**Base:** promp-maestro-arquitectura-v2.txt  
**Package Root:** `org.softprimesolutions.pharma`

---

## 📋 RESUMEN EJECUTIVO

Se ha implementado la estructura completa de paquetes para el proyecto **Pharma Suite** siguiendo los principios de:

- ✅ **Clean Architecture** - Separación clara de capas con Dependency Rule
- ✅ **DDD (Domain-Driven Design)** - Dominio rico y expresivo, framework-free
- ✅ **Ports & Adapters (Hexagonal)** - Desacoplamiento de entrada/salida
- ✅ **CQRS** - Separación de Commands (escritura) y Queries (lectura)
- ✅ **SOLID Principles** - Alta cohesión, bajo acoplamiento
- ✅ **Java 21 Moderno** - Records, Optional, Streams, Sealed classes

---

## 🏗️ ESTRUCTURA DE CAPAS

### 1️⃣ DOMAIN (Capa de Dominio)
**Package:** `org.softprimesolutions.pharma.domain`

Núcleo del negocio, **framework-free** (sin Spring, JPA, etc.)

```
domain/
├── enums/              → Enumeraciones de negocio
├── event/              → Eventos de dominio (DDD)
├── exception/          → Excepciones de dominio
├── model/              → Entidades y Agregados (DDD)
├── vo/                 → Value Objects (inmutables)
├── policy/             → Políticas y reglas de negocio
└── shared/             → Componentes compartidos del dominio
```

**Responsabilidades:**
- Lógica de negocio pura
- Reglas de validación del dominio
- Entidades y Value Objects
- Eventos de dominio
- Políticas de negocio

**Restricciones:**
- ❌ NO depende de ninguna otra capa
- ❌ NO contiene anotaciones de Spring/JPA
- ✅ Solo Java estándar + código propio

---

### 2️⃣ APPLICATION (Capa de Aplicación)
**Package:** `org.softprimesolutions.pharma.application`

Orquesta casos de uso y define contratos (Ports)

```
application/
├── dto/
│   ├── command/        → DTOs para comandos (escritura)
│   ├── query/          → DTOs para consultas (lectura)
│   └── result/         → DTOs de respuesta de casos de uso
├── port/
│   ├── in/             → Puertos de entrada (interfaces de casos de uso)
│   └── out/            → Puertos de salida (interfaces que implementa infra)
│       ├── persistence/    → Repositorios
│       ├── client/         → Clientes externos (Asegurado, Maestros, etc.)
│       ├── security/       → Obtención de usuario actual
│       ├── messaging/      → Mensajería (Kafka, RabbitMQ)
│       └── storage/        → Almacenamiento (S3, Files)
├── usecase/
│   ├── command/        → Casos de uso de escritura (CQRS)
│   └── query/          → Casos de uso de lectura (CQRS)
└── mapper/             → Mappers entre capas (DTO ↔ Domain)
```

**Responsabilidades:**
- Definir casos de uso (Commands y Queries)
- Definir Ports (contratos de entrada y salida)
- Orquestar lógica de aplicación
- Transaccionalidad
- Validaciones de aplicación

**Restricciones:**
- ✅ Depende SOLO de domain
- ❌ NO depende de infrastructure
- ❌ NO depende de web

---

### 3️⃣ INFRASTRUCTURE (Capa de Infraestructura)
**Package:** `org.softprimesolutions.pharma.infrastructure`

Implementa los Ports definidos en application con tecnologías concretas

```
infrastructure/
├── config/                     → Configuraciones de Spring
├── persistence/
│   ├── write/                  → CQRS - Escritura
│   │   ├── entity/             → Entidades JPA
│   │   ├── repository/         → Repositorios JPA (Spring Data)
│   │   ├── mapper/             → Mappers JPA Entity ↔ Domain
│   │   └── adapter/            → Adaptadores que implementan Ports
│   └── read/                   → CQRS - Lectura
│       ├── projection/         → Proyecciones optimizadas para consultas
│       ├── repository/         → Repositorios de lectura (queries nativas)
│       └── adapter/            → Adaptadores de lectura
├── client/                     → Clientes HTTP externos (ACL)
│   ├── asegurado/              → Microservicio Asegurado
│   │   ├── adapter/            → Implementación del Port
│   │   ├── http/               → Cliente HTTP (Feign/WebClient)
│   │   ├── dto/
│   │   │   ├── request/        → DTOs de request externos
│   │   │   └── response/       → DTOs de response externos
│   │   ├── mapper/             → ACL Mapper (externo ↔ interno)
│   │   ├── error/              → Manejo de errores del proveedor
│   │   └── config/             → Configuración del cliente
│   ├── maestros/               → Microservicio Maestros
│   │   └── [misma estructura]
│   ├── ipress/                 → Microservicio Ipress
│   │   └── [misma estructura]
│   ├── reniec/                 → Servicio Reniec
│   │   └── [misma estructura]
│   └── sunat/                  → Servicio Sunat
│       └── [misma estructura]
├── messaging/                  → Mensajería (Kafka, RabbitMQ)
├── storage/
│   └── adapter/                → Almacenamiento (S3, Files)
└── security/
    └── outbound/               → Obtención de usuario desde SecurityContext
```

**Responsabilidades:**
- Implementar Ports de application
- Persistencia (JPA, JDBC)
- Clientes HTTP (Feign, WebClient)
- Mensajería (Kafka, RabbitMQ)
- Seguridad (obtención de usuario)
- ACL (Anti-Corruption Layer) para servicios externos

**Restricciones:**
- ✅ Depende de application y domain
- ✅ Puede usar Spring, JPA, Feign, etc.
- ❌ NO debe ser conocida por web

---

### 4️⃣ WEB (Capa de Presentación/API)
**Package:** `org.softprimesolutions.pharma.web`

Expone API REST y maneja seguridad de entrada (JWT)

```
web/
├── controller/         → Controladores REST (@RestController)
├── dto/
│   ├── request/        → DTOs de entrada (request HTTP)
│   └── response/       → DTOs de salida (response HTTP)
├── mapper/             → Mappers (HTTP DTO ↔ Application DTO)
├── exception/          → Exception Handlers (@ControllerAdvice)
└── security/           → Seguridad de entrada
    ├── JwtAuthFilter.java      → Filtro JWT
    ├── JwtUtil.java            → Utilidad JWT
    └── SecurityConfig.java     → Configuración Spring Security
```

**Responsabilidades:**
- Exponer endpoints REST
- Validar requests HTTP
- Autenticación/Autorización (JWT)
- Manejo de excepciones HTTP
- Mapeo HTTP ↔ Application

**Restricciones:**
- ✅ Depende SOLO de application
- ❌ NUNCA depende de infrastructure
- ❌ NO usa entidades JPA directamente
- ❌ NO usa DTOs externos de clients

---

## 🔄 FLUJO DE DEPENDENCIAS (Dependency Rule)

```
┌─────────────────────────────────────────────┐
│            WEB (API REST)                   │
│  - Controllers                              │
│  - Security (JWT)                           │
│  - Exception Handlers                       │
└──────────────────┬──────────────────────────┘
                   │ depende de
                   ↓
┌─────────────────────────────────────────────┐
│       APPLICATION (Use Cases)               │
│  - Commands / Queries                       │
│  - Ports (in/out)                          │
│  - DTOs                                     │
└──────────────────┬──────────────────────────┘
                   │ depende de
                   ↓
┌─────────────────────────────────────────────┐
│         DOMAIN (Negocio Puro)              │
│  - Entities                                 │
│  - Value Objects                            │
│  - Policies                                 │
│  - Events                                   │
└─────────────────────────────────────────────┘
                   ↑
                   │ implementa Ports
                   │
┌─────────────────────────────────────────────┐
│    INFRASTRUCTURE (Detalles técnicos)      │
│  - JPA / JDBC                              │
│  - HTTP Clients (Feign)                    │
│  - Kafka / RabbitMQ                        │
│  - S3 / Files                              │
└─────────────────────────────────────────────┘
```

**Regla de oro:** Las dependencias SIEMPRE apuntan hacia el dominio

---

## 🎯 CQRS - SEPARACIÓN COMMANDS vs QUERIES

### Commands (Escritura)
- **Ubicación:** `application/usecase/command/`
- **Persistencia:** `infrastructure/persistence/write/`
- **Propósito:** Mutaciones de estado, transaccionales
- **Ejemplo:** `CrearRecetaCommand`, `ActualizarStockCommand`

### Queries (Lectura)
- **Ubicación:** `application/usecase/query/`
- **Persistencia:** `infrastructure/persistence/read/`
- **Propósito:** Consultas optimizadas, proyecciones
- **Ejemplo:** `ObtenerRecetaPorIdQuery`, `ListarProductosQuery`

---

## 🔌 PORTS & ADAPTERS (ACL para Microservicios)

### Clientes Externos Configurados

1. **Asegurado** - `infrastructure/client/asegurado/`
2. **Maestros** - `infrastructure/client/maestros/`
3. **Ipress** - `infrastructure/client/ipress/`
4. **Reniec** - `infrastructure/client/reniec/`
5. **Sunat** - `infrastructure/client/sunat/`

Cada cliente tiene su propia estructura con:
- **adapter/** - Implementa el Port definido en application
- **http/** - Cliente HTTP (Feign/WebClient)
- **dto/** - DTOs externos (request/response)
- **mapper/** - ACL Mapper (convierte DTOs externos a objetos de dominio)
- **error/** - Traducción de errores externos
- **config/** - Configuración del cliente

---

## ✅ CHECKLIST DE CUMPLIMIENTO

- [x] ✅ Dependency Rule respetada
- [x] ✅ Domain framework-free (sin Spring/JPA)
- [x] ✅ CQRS implementado (command/query separados)
- [x] ✅ Ports & Adapters (definición vs implementación)
- [x] ✅ ACL para microservicios externos
- [x] ✅ Seguridad separada (inbound en web, outbound en infra)
- [x] ✅ DTOs por capa (web ≠ application ≠ domain ≠ external)
- [x] ✅ Persistencia separada (write/read)
- [x] ✅ Alta cohesión / bajo acoplamiento
- [x] ✅ Preparado para Java 21 moderno (records, Optional, streams)

---

## 🚀 PRÓXIMOS PASOS

1. **Implementar clases base del dominio:**
   - Entidades principales (Receta, Producto, Venta, etc.)
   - Value Objects (ProductoId, NumeroDocumento, etc.)
   - Enumeraciones (EstadoReceta, TipoDocumento, etc.)

2. **Definir Ports en application:**
   - Ports de entrada (casos de uso)
   - Ports de salida (repositorios, clients)

3. **Implementar casos de uso:**
   - Commands (escritura)
   - Queries (lectura)

4. **Configurar persistencia:**
   - Entidades JPA
   - Repositorios
   - Adapters

5. **Configurar clientes externos:**
   - DTOs externos
   - ACL Mappers
   - Adapters

6. **Exponer API REST:**
   - Controllers
   - Security (JWT)
   - Exception Handlers

---

## 📚 REFERENCIAS

- **Prompt Maestro:** `promp-maestro-arquitectura-v2.txt`
- **Clean Architecture:** Robert C. Martin
- **DDD:** Eric Evans
- **Hexagonal Architecture:** Alistair Cockburn
- **CQRS:** Greg Young

---

**Generado por:** Arquitecto Senior IA  
**Fecha:** 2026-02-08  
**Versión:** 1.0

