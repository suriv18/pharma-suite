# Pharma Suite - Arquitectura Clean + DDD + Hexagonal + CQRS

## 🏗️ Arquitectura del Proyecto

Este proyecto implementa una arquitectura empresarial siguiendo los principios de:

- **Clean Architecture** (Robert C. Martin)
- **Domain-Driven Design - DDD** (Eric Evans)
- **Ports & Adapters / Hexagonal Architecture** (Alistair Cockburn)
- **CQRS** (Command Query Responsibility Segregation)
- **SOLID Principles**
- **Java 21** con características modernas

## 📦 Estructura de Capas

```
org.softprimesolutions.pharma/
│
├── domain/                      [CAPA 1: DOMINIO - Framework Free]
│   ├── enums/                   Enumeraciones de negocio
│   ├── event/                   Eventos de dominio
│   ├── exception/               Excepciones de dominio
│   ├── model/                   Entidades y Agregados
│   ├── vo/                      Value Objects
│   ├── policy/                  Políticas de negocio
│   └── shared/                  Componentes compartidos
│
├── application/                 [CAPA 2: APLICACIÓN - Casos de Uso]
│   ├── dto/
│   │   ├── command/             DTOs de comandos (escritura)
│   │   ├── query/               DTOs de queries (lectura)
│   │   └── result/              DTOs de resultados
│   ├── port/
│   │   ├── in/                  Puertos de entrada (Use Cases)
│   │   └── out/                 Puertos de salida (SPI)
│   │       ├── persistence/     Contratos de persistencia
│   │       ├── client/          Contratos de clientes externos
│   │       ├── security/        Contratos de seguridad
│   │       ├── messaging/       Contratos de mensajería
│   │       └── storage/         Contratos de almacenamiento
│   ├── usecase/
│   │   ├── command/             Casos de uso de escritura
│   │   └── query/               Casos de uso de lectura
│   └── mapper/                  Mappers entre capas
│
├── infrastructure/              [CAPA 3: INFRAESTRUCTURA - Adaptadores]
│   ├── config/                  Configuraciones Spring
│   ├── persistence/
│   │   ├── write/               Persistencia de escritura (CQRS)
│   │   │   ├── entity/          Entidades JPA
│   │   │   ├── repository/      Repositorios JPA
│   │   │   ├── mapper/          Mappers JPA ↔ Domain
│   │   │   └── adapter/         Implementaciones de Ports
│   │   └── read/                Persistencia de lectura (CQRS)
│   │       ├── projection/      Proyecciones optimizadas
│   │       ├── repository/      Repositorios de lectura
│   │       └── adapter/         Implementaciones de lectura
│   ├── client/                  Clientes HTTP externos (ACL)
│   │   ├── asegurado/           Microservicio Asegurado
│   │   ├── maestros/            Microservicio Maestros
│   │   ├── ipress/              Microservicio Ipress
│   │   ├── reniec/              Servicio Reniec
│   │   └── sunat/               Servicio Sunat
│   │       ├── adapter/         Implementación del Port
│   │       ├── http/            Cliente HTTP (Feign/WebClient)
│   │       ├── dto/             DTOs externos
│   │       ├── mapper/          ACL Mapper
│   │       ├── error/           Manejo de errores
│   │       └── config/          Configuración
│   ├── messaging/               Adaptadores de mensajería
│   ├── storage/                 Adaptadores de almacenamiento
│   └── security/                Seguridad (obtención de usuario)
│
└── web/                         [CAPA 4: WEB - API REST]
    ├── controller/              Controladores REST
    ├── dto/
    │   ├── request/             DTOs de entrada HTTP
    │   └── response/            DTOs de salida HTTP
    ├── mapper/                  Mappers HTTP ↔ Application
    ├── exception/               Manejadores de excepciones
    └── security/                Seguridad JWT
        ├── JwtAuthFilter.java
        ├── JwtUtil.java
        └── SecurityConfig.java
```

## 🎯 Reglas de Arquitectura

### 1. Dependency Rule (Regla de Dependencias)

```
domain         ← NO DEPENDE DE NADIE
   ↑
application    ← Depende SOLO de domain
   ↑
infrastructure ← Depende de application + domain
   
web            ← Depende SOLO de application (NUNCA de infrastructure)
```

### 2. Framework-Free Domain

El dominio NO debe contener:
- ❌ Anotaciones de Spring (`@Component`, `@Service`, etc.)
- ❌ Anotaciones de JPA (`@Entity`, `@Table`, etc.)
- ❌ Dependencias de frameworks externos
- ✅ Solo Java estándar + lógica de negocio pura

### 3. CQRS - Commands vs Queries

**Commands (Escritura):**
- Modifican el estado
- Son transaccionales
- Usan persistencia de escritura
- Ejecutan lógica de dominio

**Queries (Lectura):**
- Solo consultan datos
- No modifican estado
- Usan persistencia optimizada de lectura
- Retornan proyecciones

### 4. Ports & Adapters

**Ports (Contratos):**
- Definidos en `application/port/`
- Son interfaces
- No dependen de tecnología

**Adapters (Implementaciones):**
- Implementados en `infrastructure/`
- Usan tecnologías concretas (JPA, Feign, Kafka)
- Traducen entre el mundo externo y el dominio

### 5. Anti-Corruption Layer (ACL)

Para cada cliente externo:
- DTOs externos confinados en `infrastructure/client/<proveedor>/dto/`
- Mapper ACL traduce externo ↔ interno
- Errores externos traducidos a excepciones internas
- El dominio nunca conoce estructuras externas

## 🔒 Seguridad

### Inbound (Entrada)
- **Ubicación:** `web/security/`
- **Responsabilidad:** Autenticación JWT, filtros
- **Tecnología:** Spring Security

### Outbound (Salida)
- **Ubicación:** `infrastructure/security/outbound/`
- **Responsabilidad:** Obtener usuario actual desde SecurityContext
- **Implementa:** Port definido en `application/port/out/security/`

## 📊 Stack Tecnológico

- **Java:** 21 (LTS)
- **Spring Boot:** 4.x
- **Spring Framework:** 7.x
- **Base de Datos:** Oracle 19c / PostgreSQL
- **ORM:** JPA / Hibernate
- **HTTP Client:** Spring WebClient / OpenFeign
- **Mensajería:** Kafka / RabbitMQ
- **Seguridad:** Spring Security + JWT
- **Testing:** JUnit 5, Mockito, TestContainers

## 🧪 Testing Strategy

### Por Capa

1. **Domain Tests** - Test unitarios puros (sin Spring)
2. **Application Tests** - Test con mocks de Ports
3. **Infrastructure Tests** - Tests de integración (TestContainers)
4. **Web Tests** - Tests con MockMvc / WebTestClient

## 📝 Convenciones de Código

### DTOs
- Usar `record` de Java 21 para DTOs inmutables
- Nombrar claramente: `<Entidad><Accion>Command/Query/Result`

### Optional
- ✅ Usar para retornos de Ports de consulta
- ❌ No usar como campos de entidades

### Streams & Lambdas
- ✅ Usar para transformaciones claras
- ❌ Evitar pipelines complejos e ilegibles

### Excepciones
- Usar excepciones tipadas por capa
- Códigos de error consistentes
- Mensajes descriptivos

## 📚 Referencias

- [Clean Architecture - Uncle Bob](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Domain-Driven Design - Eric Evans](https://www.domainlanguage.com/ddd/)
- [Hexagonal Architecture - Alistair Cockburn](https://alistair.cockburn.us/hexagonal-architecture/)
- [CQRS Pattern](https://martinfowler.com/bliki/CQRS.html)

---

**Generado:** 2026-02-08  
**Arquitectura Base:** promp-maestro-arquitectura-v2.txt

