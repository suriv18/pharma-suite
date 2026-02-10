# 📚 DOCUMENTACIÓN DE ARQUITECTURA - SERVICE USERS

> **Arquitectura Enterprise**: Clean Architecture + DDD + Ports & Adapters + CQRS + ACL  
> **Tecnologías**: Java 21 | Spring Boot 4.x | Oracle 19c / PostgreSQL  
> **Estado**: ✅ Estructura base completada (2026-01-23)

---

## 🎯 INICIO RÁPIDO

### 👤 Soy nuevo en el proyecto
👉 **Empezar aquí**: [`INDICE-DOCUMENTACION.md`](./INDICE-DOCUMENTACION.md)

### 🏗️ Necesito entender la arquitectura
👉 **Ver diagramas**: [`DIAGRAMA-ARQUITECTURA.txt`](./DIAGRAMA-ARQUITECTURA.txt)

### 📦 ¿Dónde pongo mi código?
👉 **Consultar**: [`ESTRUCTURA-PAQUETES-CREADA.md`](./ESTRUCTURA-PAQUETES-CREADA.md)

### 📋 Resumen ejecutivo
👉 **Ver**: [`RESUMEN-ESTRUCTURA-CREADA.md`](./RESUMEN-ESTRUCTURA-CREADA.md)

### 📖 Guía completa del arquitecto
👉 **Leer**: [`promp-maestro-arquitectura-v2.txt`](./promp-maestro-arquitectura-v2.txt)

---

## 📂 DOCUMENTOS DISPONIBLES

| # | Documento | Descripción | Audiencia |
|---|-----------|-------------|-----------|
| 0️⃣ | **INDICE-DOCUMENTACION.md** | 📌 Índice maestro (empezar aquí) | Todos |
| 1️⃣ | **promp-maestro-arquitectura-v2.txt** | Guía completa del arquitecto | Arquitectos, Tech Leads |
| 2️⃣ | **DIAGRAMA-ARQUITECTURA.txt** | Diagramas y flujos visuales | Todos |
| 3️⃣ | **ESTRUCTURA-PAQUETES-CREADA.md** | Detalle de 70+ paquetes | Desarrolladores |
| 4️⃣ | **RESUMEN-ESTRUCTURA-CREADA.md** | Resumen ejecutivo y próximos pasos | PMs, Tech Leads |
| 5️⃣ | **TREE-ESTRUCTURA.txt** | Árbol visual de directorios | Desarrolladores |

---

## 🏛️ ARQUITECTURA EN NÚMEROS

```
📊 ESTRUCTURA CREADA
├─ 70+ paquetes organizados
├─ 4 capas principales (Domain, Application, Infrastructure, Web)
├─ 5 clientes externos con ACL (Asegurado, Maestros, Ipress, Reniec, Sunat)
├─ CQRS implementado (Read/Write separados)
├─ 100% Dependency Rule compliance
└─ Framework-free domain layer
```

---

## 🎨 CAPAS DE LA ARQUITECTURA

```
┌─────────────────────────────────────────┐
│           WEB (API REST)                │  ← HTTP, Controllers, JWT
├─────────────────────────────────────────┤
│        APPLICATION (UseCases)           │  ← CQRS, Ports, Commands/Queries
├─────────────────────────────────────────┤
│      DOMAIN (Business Logic)            │  ← Framework-Free, Pure Java
├─────────────────────────────────────────┤
│    INFRASTRUCTURE (Tech Details)        │  ← JPA, Clients, Adapters, ACL
└─────────────────────────────────────────┘
```

---

## 📖 GUÍA DE LECTURA POR ROL

### 👨‍💼 Product Manager / Stakeholder
1. **RESUMEN-ESTRUCTURA-CREADA.md** → Visión general y beneficios
2. **DIAGRAMA-ARQUITECTURA.txt** → Patrones aplicados

### 👨‍💻 Desarrollador Backend
1. **INDICE-DOCUMENTACION.md** → Punto de entrada
2. **ESTRUCTURA-PAQUETES-CREADA.md** → Dónde va cada cosa
3. **DIAGRAMA-ARQUITECTURA.txt** → Flujos de datos
4. **promp-maestro-arquitectura-v2.txt** → Reglas y convenciones

### 🏗️ Arquitecto / Tech Lead
1. **promp-maestro-arquitectura-v2.txt** → Guía completa
2. **DIAGRAMA-ARQUITECTURA.txt** → Validación de arquitectura
3. **ESTRUCTURA-PAQUETES-CREADA.md** → Implementación detallada

### 🧪 QA / Tester
1. **RESUMEN-ESTRUCTURA-CREADA.md** → Próximos pasos (Fase 5: Testing)
2. **ESTRUCTURA-PAQUETES-CREADA.md** → Entender capas a testear

---

## ✅ PRINCIPIOS ARQUITECTÓNICOS

### 🎯 Clean Architecture
- ✅ Separación en capas concéntricas
- ✅ Dependency Rule (hacia adentro)
- ✅ Domain en el núcleo

### 🎯 Domain-Driven Design
- ✅ Dominio rico con lógica de negocio
- ✅ Ubiquitous Language
- ✅ Value Objects, Entities, Aggregates

### 🎯 Ports & Adapters (Hexagonal)
- ✅ Ports = Interfaces (application)
- ✅ Adapters = Implementaciones (infrastructure)
- ✅ Domain aislado de frameworks

### 🎯 CQRS
- ✅ Commands (Write) vs Queries (Read)
- ✅ Modelos separados
- ✅ Optimización independiente

### 🎯 ACL (Anti-Corruption Layer)
- ✅ DTOs externos confinados
- ✅ Mappers de traducción
- ✅ Protección del dominio

---

## 🚀 PRÓXIMOS PASOS

### Fase 1: Domain Layer ⏳
```
□ Value Objects (Email, DocumentNumber, etc.)
□ Entities (User, Profile, etc.)
□ Domain Exceptions
□ Enumerations
□ Policies
```

### Fase 2: Application Layer ⏳
```
□ Commands & Queries (DTOs)
□ Ports (interfaces)
□ UseCases (implementations)
□ Mappers
```

### Fase 3: Infrastructure Layer ⏳
```
□ JPA Entities & Repositories
□ Adapters (Persistence, Clients)
□ ACL Mappers
□ Security Adapters
```

### Fase 4: Web Layer ⏳
```
□ Controllers
□ Request/Response DTOs
□ Security (JWT)
□ Exception Handlers
```

### Fase 5: Testing ⏳
```
□ Unit Tests (Domain)
□ Integration Tests (Application)
□ Infrastructure Tests
□ E2E Tests (Web)
```

---

## 📋 REGLAS DE ORO

### ❌ PROHIBIDO
```
1. Spring/JPA annotations en domain/
2. Usar entidades JPA como DTOs en web
3. Pasar DTOs externos directamente a domain
4. Web dependiendo de infrastructure
5. Ignorar la Dependency Rule
```

### ✅ OBLIGATORIO
```
1. Domain framework-free
2. Ports en application, Adapters en infrastructure
3. ACL para todos los clientes externos
4. Separación CQRS (Command/Query)
5. DTOs diferentes por capa
6. Mappers entre capas
```

---

## 🔍 BÚSQUEDA RÁPIDA

### Conceptos Clave
- **Clean Architecture** → Ver `promp-maestro-arquitectura-v2.txt`
- **Dependency Rule** → Ver `DIAGRAMA-ARQUITECTURA.txt` línea 189
- **CQRS Flows** → Ver `DIAGRAMA-ARQUITECTURA.txt` líneas 100-140
- **ACL Pattern** → Ver `DIAGRAMA-ARQUITECTURA.txt` línea 150
- **Package Structure** → Ver `ESTRUCTURA-PAQUETES-CREADA.md`

### ¿Dónde va mi clase?
- **Domain Entity** → `domain/model/`
- **Value Object** → `domain/vo/`
- **Command DTO** → `application/dto/command/`
- **Query DTO** → `application/dto/query/`
- **UseCase** → `application/usecase/command/` o `/query/`
- **JPA Entity** → `infrastructure/persistence/write/entity/`
- **Controller** → `web/controller/`

---

## 📞 SOPORTE Y CONTRIBUCIÓN

### ❓ Tengo dudas
1. Revisar **INDICE-DOCUMENTACION.md**
2. Buscar en documento específico
3. Consultar al Tech Lead

### 📝 Quiero contribuir
- Seguir las reglas de `promp-maestro-arquitectura-v2.txt`
- Validar con `DIAGRAMA-ARQUITECTURA.txt`
- Ubicar correctamente según `ESTRUCTURA-PAQUETES-CREADA.md`

### 🐛 Encontré un error
- Validar contra la arquitectura definida
- Reportar con referencia al documento correspondiente

---

## 📚 RECURSOS ADICIONALES

### Libros Recomendados
- **Clean Architecture** - Robert C. Martin
- **Domain-Driven Design** - Eric Evans
- **Implementing Domain-Driven Design** - Vaughn Vernon
- **Patterns of Enterprise Application Architecture** - Martin Fowler

### Artículos
- [The Clean Architecture (Uncle Bob)](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Hexagonal Architecture](https://alistair.cockburn.us/hexagonal-architecture/)
- [CQRS Pattern](https://martinfowler.com/bliki/CQRS.html)

---

## 📊 ESTADO DEL PROYECTO

| Componente | Estado | Fecha |
|------------|--------|-------|
| 📁 Estructura de Paquetes | ✅ Completado | 2026-01-23 |
| 📖 Documentación | ✅ Completado | 2026-01-23 |
| 🏗️ Domain Layer | ⏳ Pendiente | - |
| 🎯 Application Layer | ⏳ Pendiente | - |
| 🔧 Infrastructure Layer | ⏳ Pendiente | - |
| 🌐 Web Layer | ⏳ Pendiente | - |
| 🧪 Tests | ⏳ Pendiente | - |

---

## 🏆 OBJETIVOS LOGRADOS

✅ Estructura de paquetes enterprise completa  
✅ 70+ paquetes organizados por responsabilidad  
✅ Dependency Rule implementada  
✅ CQRS separado (Read/Write)  
✅ ACL para 5 clientes externos  
✅ Documentación completa y detallada  
✅ Guías para desarrolladores  
✅ Diagramas y flujos visuales  
✅ Framework-free domain preparado  
✅ Preparado para Java 21 moderno  

---

## 📅 ÚLTIMA ACTUALIZACIÓN

**Fecha**: 2026-01-23  
**Versión**: 1.0  
**Estado**: ✅ Estructura base completada y documentada  
**Próximo hito**: Implementación de Domain Layer  

---

## 🎓 MENSAJE PARA EL EQUIPO

> Esta arquitectura ha sido diseñada pensando en la **escalabilidad**, **mantenibilidad** y **testabilidad** a largo plazo. Cada decisión arquitectónica tiene un propósito claro documentado.
>
> Sigamos los principios establecidos y construyamos un sistema del que podamos estar orgullosos. 💪
>
> — El Equipo de Arquitectura

---

**📌 PUNTO DE ENTRADA**: [`INDICE-DOCUMENTACION.md`](./INDICE-DOCUMENTACION.md)

---

*Generado automáticamente por el Arquitecto Senior del proyecto*  
*service-users | APP-POTATOS | 2026*
