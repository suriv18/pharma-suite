# Estructura de Paquetes - Service Carta Garantía

## Arquitectura: Clean Architecture + DDD + Ports & Adapters + CQRS

```
pe.gob.saludpol.servicecartagarantia
├── ServiceCartaGarantiaApplication.java
│
├── domain/                             # CAPA DOMAIN (Core del negocio - Framework Free)
│   ├── model/                          # Aggregates y Entities
│   ├── vo/                             # Value Objects (inmutables)
│   ├── event/                          # Domain Events puros
│   ├── exception/                      # BusinessRuleException, DomainException
│   ├── enums/                          # Enumeraciones del dominio
│   ├── policy/                         # Políticas y reglas de negocio
│   └── shared/                         # Componentes compartidos del dominio
│
├── application/                        # CAPA APPLICATION (Use Cases + CQRS)
│   ├── dto/
│   │   ├── command/                    # DTOs de entrada para commands
│   │   ├── query/                      # DTOs de entrada para queries
│   │   └── result/                     # DTOs de salida (resultados)
│   ├── mapper/                         # Mappers Application
│   ├── port/
│   │   ├── in/                         # Interfaces de entrada (UseCase API)
│   │   └── out/
│   │       ├── persistence/            # Puertos hacia repositorios
│   │       ├── client/                 # Puertos hacia servicios externos
│   │       ├── security/               # Puertos de seguridad
│   │       ├── messaging/              # Puertos de mensajería
│   │       └── storage/                # Puertos de almacenamiento
│   └── usecase/
│       ├── command/                    # Casos de uso de escritura
│       └── query/                      # Casos de uso de lectura
│
├── infrastructure/                     # CAPA INFRASTRUCTURE (Adapters)
│   ├── config/                         # Configuraciones (DataSource, JPA, etc.)
│   ├── persistence/
│   │   ├── write/                      # CQRS - Escritura
│   │   │   ├── entity/                 # JPA Entities
│   │   │   ├── repository/             # JpaRepository (write)
│   │   │   ├── mapper/                 # Entity <-> Domain mappers
│   │   │   └── adapter/                # Implementa puertos de escritura
│   │   └── read/                       # CQRS - Lectura
│   │       ├── projection/             # Proyecciones/DTOs de lectura
│   │       ├── repository/             # Repos optimizados (readOnly)
│   │       └── adapter/                # Implementa puertos de lectura
│   ├── client/                         # Clients externos (ACL)
│   │   ├── asegurado/
│   │   │   ├── adapter/
│   │   │   ├── http/
│   │   │   ├── dto/
│   │   │   │   ├── request/
│   │   │   │   └── response/
│   │   │   ├── mapper/
│   │   │   ├── error/
│   │   │   └── config/
│   │   ├── maestros/
│   │   │   ├── adapter/
│   │   │   ├── http/
│   │   │   ├── dto/
│   │   │   │   ├── request/
│   │   │   │   └── response/
│   │   │   ├── mapper/
│   │   │   ├── error/
│   │   │   └── config/
│   │   ├── ipress/
│   │   │   ├── adapter/
│   │   │   ├── http/
│   │   │   ├── dto/
│   │   │   │   ├── request/
│   │   │   │   └── response/
│   │   │   ├── mapper/
│   │   │   ├── error/
│   │   │   └── config/
│   │   ├── reniec/
│   │   │   ├── adapter/
│   │   │   ├── http/
│   │   │   ├── dto/
│   │   │   │   ├── request/
│   │   │   │   └── response/
│   │   │   ├── mapper/
│   │   │   ├── error/
│   │   │   └── config/
│   │   └── sunat/
│   │       ├── adapter/
│   │       ├── http/
│   │       ├── dto/
│   │       │   ├── request/
│   │       │   └── response/
│   │       ├── mapper/
│   │       ├── error/
│   │       └── config/
│   ├── messaging/                      # Kafka/Rabbit publishers/consumers
│   ├── storage/
│   │   └── adapter/                    # File storage (S3, NFS, local)
│   └── security/
│       └── outbound/                   # Outbound security (tokens salientes)
│
└── web/                                # CAPA WEB (Adapter HTTP/API)
    ├── controller/                     # REST Controllers
    ├── dto/
    │   ├── request/                    # DTOs de entrada HTTP
    │   └── response/                   # DTOs de salida HTTP
    ├── mapper/                         # WebDTO <-> ApplicationDTO
    ├── exception/                      # GlobalExceptionHandler
    └── security/                       # Inbound security (JWT filters)
```

## Dependency Rule (Regla de Dependencias)

```
           ┌─────────────────────────────────────────────────────┐
           │                       WEB                           │
           │  (controllers, request/response DTOs, security)     │
           └─────────────────────────────────────────────────────┘
                                    │
                                    ▼ depends on
           ┌─────────────────────────────────────────────────────┐
           │                   APPLICATION                        │
           │  (use cases, commands, queries, ports)              │
           └─────────────────────────────────────────────────────┘
                     │                            ▲
          depends on ▼                            │ implements
           ┌─────────────────────────────────────────────────────┐
           │                      DOMAIN                          │
           │  (aggregates, entities, VOs, events, exceptions)    │
           └─────────────────────────────────────────────────────┘
                                    ▲
                                    │ depends on
           ┌─────────────────────────────────────────────────────┐
           │                  INFRASTRUCTURE                      │
           │  (persistence, clients, messaging, storage)         │
           └─────────────────────────────────────────────────────┘
```

## Reglas No Negociables

### R1) Dependency Rule
- `domain` NO depende de nadie
- `application` depende SOLO de `domain`
- `infrastructure` depende de `application` + `domain`
- `web` depende de `application` (NUNCA de `infrastructure`)

### R2) Dominio Framework-Free
- Prohibido en domain: Spring/JPA/Feign/WebClient/KafkaTemplate/anotaciones
- Permitido: Java estándar + código propio

### R3) Ports & Adapters
- Ports en `application/port/out`
- Infra implementa ports
- Web solo llama usecases (application)

### R4) CQRS Explícito
- Commands (write): transaccionales, mutan estado, ejecutan dominio
- Queries (read): solo lectura, read models/projections optimizados
- Persistencia separada: `infrastructure/persistence/read` vs `write`

### R5) DTOs por Capa
- Web request/response ≠ Application DTO ≠ Domain ≠ DTO externo (client)

### R6) Clients con ACL (Anti-Corruption Layer)
- DTO externo confinado en `infrastructure/client/<proveedor>/dto`
- Mapper ACL externo<->interno
- Error translation: proveedor -> TechnicalException interna

## Flujo CQRS

### Command (Write)
```
HTTP Request → Controller → CommandUseCase → Domain Aggregate → WriteAdapter → JPA Repository → DB
                              (transactional)   (invariants)     (mapper)
```

### Query (Read)
```
HTTP Request → Controller → QueryUseCase → ReadAdapter → ReadRepository → DB
                              (read-only)    (projection)
```

## Convenciones de Nomenclatura

| Capa          | Tipo                  | Patrón                          | Ejemplo                         |
|---------------|----------------------|--------------------------------|--------------------------------|
| Domain        | Aggregate            | {Entidad}                       | `CartaGarantia`                |
| Domain        | Value Object         | {Concepto}                      | `MontoGarantia`, `NumeroSolicitud` |
| Domain        | Domain Event         | {Entidad}{Accion}Event          | `CartaGarantiaCreatedEvent`    |
| Domain        | Exception            | {Tipo}Exception                 | `BusinessRuleException`        |
| Application   | Command DTO          | {Accion}{Entidad}Command        | `CreateCartaGarantiaCommand`   |
| Application   | Query DTO            | {Entidad}{Criterio}Query        | `FindCartaGarantiaByIdQuery`   |
| Application   | Result DTO           | {Entidad}Result                 | `CartaGarantiaResult`          |
| Application   | Port In              | {Accion}{Entidad}UseCase        | `CreateCartaGarantiaUseCase`   |
| Application   | Port Out             | {Entidad}Repository             | `CartaGarantiaRepository`      |
| Application   | Command Handler      | {Accion}{Entidad}Handler        | `CreateCartaGarantiaHandler`   |
| Application   | Query Handler        | {Entidad}{Criterio}Handler      | `FindCartaGarantiaByIdHandler` |
| Infrastructure| JPA Entity           | {Entidad}Entity                 | `CartaGarantiaEntity`          |
| Infrastructure| JPA Repository       | {Entidad}JpaRepository          | `CartaGarantiaJpaRepository`   |
| Infrastructure| Write Adapter        | {Entidad}WriteAdapter           | `CartaGarantiaWriteAdapter`    |
| Infrastructure| Read Adapter         | {Entidad}ReadAdapter            | `CartaGarantiaReadAdapter`     |
| Infrastructure| Projection           | {Entidad}Projection             | `CartaGarantiaProjection`      |
| Infrastructure| Feign Client         | {Servicio}FeignClient           | `AseguradoFeignClient`         |
| Web           | Controller           | {Entidad}Controller             | `CartaGarantiaController`      |
| Web           | Request DTO          | {Accion}{Entidad}Request        | `CreateCartaGarantiaRequest`   |
| Web           | Response DTO         | {Entidad}Response               | `CartaGarantiaResponse`        |

## Stack Tecnológico

- **Java**: 21
- **Spring Boot**: 4.0.1
- **Spring Cloud**: 2025.1.0
- **Base de Datos**: Oracle 19c (ojdbc11)
- **Dependencias**:
  - Spring Data JPA
  - Spring Security
  - Spring Validation
  - Spring WebMVC
  - OpenFeign
  - Eureka Client
  - Lombok

## Estilo de Código Moderno (Java 21)

### Uso Recomendado
- **Optional**: retornar desde ports de consulta (ej. `findById`)
- **Streams**: map/filter/collect para transformaciones claras
- **Lambdas**: estrategias/policies y validaciones simples
- **Records**: DTOs de application (command/query/result) y DTOs externos de clients
- **Sealed interfaces**: jerarquía de errores o estados limitados
- **Pattern matching / switch mejorado**: para mapeo de errores/estados

### Uso NO Recomendado
- Streams con side-effects (forEach mutando estado)
- `Optional.get()` sin `orElseThrow`
- "Mega pipelines" ilegibles
- Lógica de negocio en mappers/adapters
