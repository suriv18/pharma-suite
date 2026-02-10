# 📖 ÍNDICE DE DOCUMENTACIÓN ARQUITECTÓNICA
## SERVICE-USERS - APP-POTATOS

**Proyecto**: service-users  
**Fecha**: 2026-01-23  
**Estado**: ✅ Estructura base completada  

---

## 📁 DOCUMENTOS DISPONIBLES

### 1. Documentos Maestros de Arquitectura

| Documento | Descripción | Última Actualización |
|-----------|-------------|---------------------|
| **promp-maestro-arquitectura-v2.txt** | Prompt maestro con lineamientos completos de arquitectura Clean + DDD + Ports & Adapters + CQRS | 2026-01-02 |
| **arquitectura.txt** | Documento de arquitectura general | - |
| **ESTRUCTURA-PAQUETES.md** | Estructura inicial de paquetes | - |

---

### 2. Documentación de Estructura Creada (NUEVA)

| Documento | Descripción | Estado |
|-----------|-------------|--------|
| **ESTRUCTURA-PAQUETES-CREADA.md** | Detalle completo de todos los paquetes creados con explicaciones | ✅ Completado |
| **DIAGRAMA-ARQUITECTURA.txt** | Diagramas ASCII con flujos de datos, CQRS, ACL, seguridad | ✅ Completado |
| **RESUMEN-ESTRUCTURA-CREADA.md** | Resumen ejecutivo con estadísticas y próximos pasos | ✅ Completado |
| **TREE-ESTRUCTURA.txt** | Árbol visual de la estructura de directorios | ✅ Completado |
| **INDICE-DOCUMENTACION.md** | Este índice (punto de entrada) | ✅ Completado |

---

## 🎯 GUÍA DE USO

### Para Arquitectos / Tech Leads
1. Leer: **promp-maestro-arquitectura-v2.txt**
2. Revisar: **DIAGRAMA-ARQUITECTURA.txt**
3. Validar: **ESTRUCTURA-PAQUETES-CREADA.md**

### Para Desarrolladores Nuevos
1. Empezar con: **RESUMEN-ESTRUCTURA-CREADA.md**
2. Entender flujos: **DIAGRAMA-ARQUITECTURA.txt**
3. Navegar estructura: **TREE-ESTRUCTURA.txt**
4. Profundizar: **promp-maestro-arquitectura-v2.txt**

### Para Code Review
1. Validar Dependency Rule según: **DIAGRAMA-ARQUITECTURA.txt**
2. Verificar ubicación de clases según: **ESTRUCTURA-PAQUETES-CREADA.md**
3. Chequear convenciones según: **promp-maestro-arquitectura-v2.txt**

---

## 📊 CONTENIDO POR DOCUMENTO

### 📘 ESTRUCTURA-PAQUETES-CREADA.md
**Contenido**:
- ✅ Resumen ejecutivo
- ✅ Arquitectura aplicada (Clean, DDD, Ports & Adapters, CQRS)
- ✅ Listado detallado de 70+ paquetes creados
- ✅ Explicación de cada paquete
- ✅ Flujos de seguridad (inbound/outbound)
- ✅ Flujo CQRS
- ✅ Flujo de integración con clientes
- ✅ Validación de arquitectura
- ✅ Métricas de calidad
- ✅ Próximos pasos por fase
- ✅ Referencias y convenciones

**Cuándo usar**: Cuando necesites entender QUÉ se creó y POR QUÉ

---

### 📘 DIAGRAMA-ARQUITECTURA.txt
**Contenido**:
- ✅ Diagrama completo de las 4 capas (Web, Application, Domain, Infrastructure)
- ✅ Flujo de datos - Commands (escritura)
- ✅ Flujo de datos - Queries (lectura)
- ✅ Flujo de integración con clientes externos (ACL)
- ✅ Flujo de seguridad (inbound/outbound)
- ✅ Diagrama Dependency Rule
- ✅ Patrones aplicados
- ✅ Principios SOLID

**Cuándo usar**: Cuando necesites entender CÓMO fluyen los datos

---

### 📘 RESUMEN-ESTRUCTURA-CREADA.md
**Contenido**:
- ✅ Resumen ejecutivo
- ✅ Tabla de arquitectura implementada
- ✅ Estadísticas por capa (70+ paquetes)
- ✅ Validación de principios
- ✅ Patrones de diseño aplicables
- ✅ Próximos pasos sugeridos (5 fases)
- ✅ Convenciones de nomenclatura
- ✅ Reglas arquitectónicas (prohibido/obligatorio)
- ✅ Checklist de calidad
- ✅ Resultado final

**Cuándo usar**: Cuando necesites una VISIÓN GENERAL rápida

---

### 📘 promp-maestro-arquitectura-v2.txt
**Contenido**:
- ✅ Instrucción principal
- ✅ Objetivo del prompt
- ✅ Principios de calidad (Q1-Q6)
- ✅ Estándar de código moderno (Java 21)
- ✅ Reglas no negociables (R1-R7)
- ✅ Estructura obligatoria del proyecto
- ✅ Formato de respuesta obligatorio
- ✅ Plantilla de entrada
- ✅ Nota final con validaciones

**Cuándo usar**: Como REFERENCIA MÁXIMA para cualquier decisión arquitectónica

---

### 📘 TREE-ESTRUCTURA.txt
**Contenido**:
- ✅ Árbol visual completo de directorios
- ✅ Estructura jerárquica con ASCII art
- ✅ Todos los paquetes y sub-paquetes

**Cuándo usar**: Para navegar visualmente la estructura

---

## 🏗️ CAPAS DE LA ARQUITECTURA

### Layer 1: DOMAIN (Framework-Free)
**Paquetes**: 7  
**Documentación**:
- Detalle completo en: `ESTRUCTURA-PAQUETES-CREADA.md` (sección 1️⃣)
- Flujos en: `DIAGRAMA-ARQUITECTURA.txt` (Domain Layer)
- Reglas en: `promp-maestro-arquitectura-v2.txt` (R2)

**Principio clave**: Sin dependencias de frameworks

---

### Layer 2: APPLICATION (Casos de Uso)
**Paquetes**: 12  
**Documentación**:
- Detalle completo en: `ESTRUCTURA-PAQUETES-CREADA.md` (sección 2️⃣)
- Flujos CQRS en: `DIAGRAMA-ARQUITECTURA.txt`
- Ports en: `promp-maestro-arquitectura-v2.txt` (R3)

**Principio clave**: Orquestación + Ports definition

---

### Layer 3: INFRASTRUCTURE (Implementaciones)
**Paquetes**: 45+  
**Documentación**:
- Detalle completo en: `ESTRUCTURA-PAQUETES-CREADA.md` (sección 3️⃣)
- Flujos ACL en: `DIAGRAMA-ARQUITECTURA.txt`
- Adapters en: `promp-maestro-arquitectura-v2.txt` (R3)

**Principio clave**: Implementación de Ports + ACL

---

### Layer 4: WEB (API REST)
**Paquetes**: 6  
**Documentación**:
- Detalle completo en: `ESTRUCTURA-PAQUETES-CREADA.md` (sección 4️⃣)
- Flujos HTTP en: `DIAGRAMA-ARQUITECTURA.txt`
- Security en: `promp-maestro-arquitectura-v2.txt` (R6)

**Principio clave**: Solo responsabilidad HTTP

---

## 🔍 BÚSQUEDA RÁPIDA

### ¿Dónde pongo mi clase?

| Tipo de Clase | Paquete | Documento |
|---------------|---------|-----------|
| Entidad de dominio | `domain/model` | ESTRUCTURA-PAQUETES-CREADA.md |
| Value Object | `domain/vo` | ESTRUCTURA-PAQUETES-CREADA.md |
| Excepción de negocio | `domain/exception` | ESTRUCTURA-PAQUETES-CREADA.md |
| Command DTO | `application/dto/command` | ESTRUCTURA-PAQUETES-CREADA.md |
| Query DTO | `application/dto/query` | ESTRUCTURA-PAQUETES-CREADA.md |
| Port de persistencia | `application/port/out/persistence` | ESTRUCTURA-PAQUETES-CREADA.md |
| UseCase Command | `application/usecase/command` | ESTRUCTURA-PAQUETES-CREADA.md |
| UseCase Query | `application/usecase/query` | ESTRUCTURA-PAQUETES-CREADA.md |
| Entidad JPA | `infrastructure/persistence/write/entity` | ESTRUCTURA-PAQUETES-CREADA.md |
| Repository JPA | `infrastructure/persistence/write/repository` | ESTRUCTURA-PAQUETES-CREADA.md |
| Projection | `infrastructure/persistence/read/projection` | ESTRUCTURA-PAQUETES-CREADA.md |
| Cliente HTTP | `infrastructure/client/{nombre}/http` | ESTRUCTURA-PAQUETES-CREADA.md |
| DTO externo | `infrastructure/client/{nombre}/dto/*` | ESTRUCTURA-PAQUETES-CREADA.md |
| Mapper ACL | `infrastructure/client/{nombre}/mapper` | ESTRUCTURA-PAQUETES-CREADA.md |
| Controller REST | `web/controller` | ESTRUCTURA-PAQUETES-CREADA.md |
| Request DTO Web | `web/dto/request` | ESTRUCTURA-PAQUETES-CREADA.md |
| Response DTO Web | `web/dto/response` | ESTRUCTURA-PAQUETES-CREADA.md |
| JWT Filter | `web/security` | ESTRUCTURA-PAQUETES-CREADA.md |

---

## 🚨 VALIDACIONES ARQUITECTÓNICAS

### Checklist Pre-Merge
Antes de mergear código, validar:

1. **Dependency Rule** ✓
   - Ver: `DIAGRAMA-ARQUITECTURA.txt` → "DEPENDENCY RULE"
   - Domain no depende de nadie ❓
   - Application depende solo de Domain ❓
   - Web NO depende de Infrastructure ❓

2. **Ports & Adapters** ✓
   - Ver: `ESTRUCTURA-PAQUETES-CREADA.md` → sección Application
   - ¿Los ports están en application/port? ❓
   - ¿Los adapters están en infrastructure? ❓

3. **CQRS** ✓
   - Ver: `DIAGRAMA-ARQUITECTURA.txt` → "FLUJO CQRS"
   - ¿Commands y Queries separados? ❓
   - ¿Write y Read persistence separados? ❓

4. **ACL** ✓
   - Ver: `DIAGRAMA-ARQUITECTURA.txt` → "FLUJO INTEGRACIÓN"
   - ¿DTOs externos confinados en infrastructure/client? ❓
   - ¿Existe mapper de traducción? ❓

5. **Nomenclatura** ✓
   - Ver: `RESUMEN-ESTRUCTURA-CREADA.md` → "CONVENCIONES"
   - ¿Nombres siguen convenciones? ❓

---

## 📚 ORDEN DE LECTURA RECOMENDADO

### Para nuevos integrantes del equipo:

#### Día 1: Visión General
1. **RESUMEN-ESTRUCTURA-CREADA.md** (15 min)
   - Entender qué arquitectura se usa
   - Ver estadísticas generales

2. **DIAGRAMA-ARQUITECTURA.txt** (30 min)
   - Visualizar las capas
   - Entender flujos básicos

#### Día 2: Profundizar
3. **ESTRUCTURA-PAQUETES-CREADA.md** (45 min)
   - Detalles de cada paquete
   - Ejemplos de ubicación

4. **promp-maestro-arquitectura-v2.txt** (60 min)
   - Reglas no negociables
   - Principios SOLID
   - Estándares de código Java 21

#### Día 3: Práctica
5. Ver código existente navegando con **TREE-ESTRUCTURA.txt**
6. Hacer ejercicio práctico creando una entidad simple

---

## 🎯 OBJETIVOS DE LA ARQUITECTURA

| Objetivo | Cómo se logra | Documento |
|----------|---------------|-----------|
| **Testeable** | Separación por capas + Ports | DIAGRAMA-ARQUITECTURA.txt |
| **Mantenible** | Alta cohesión, bajo acoplamiento | promp-maestro-arquitectura-v2.txt |
| **Escalable** | CQRS + modularidad | ESTRUCTURA-PAQUETES-CREADA.md |
| **Flexible** | Ports & Adapters | DIAGRAMA-ARQUITECTURA.txt |
| **Clean** | Domain framework-free | promp-maestro-arquitectura-v2.txt |
| **Protegido** | ACL para integraciones | ESTRUCTURA-PAQUETES-CREADA.md |

---

## 🔗 ENLACES RÁPIDOS

### Conceptos
- Clean Architecture → `promp-maestro-arquitectura-v2.txt`
- DDD → `promp-maestro-arquitectura-v2.txt`
- Ports & Adapters → `DIAGRAMA-ARQUITECTURA.txt`
- CQRS → `DIAGRAMA-ARQUITECTURA.txt`
- ACL → `ESTRUCTURA-PAQUETES-CREADA.md`

### Flujos
- Command Flow → `DIAGRAMA-ARQUITECTURA.txt` línea 100
- Query Flow → `DIAGRAMA-ARQUITECTURA.txt` línea 125
- Security Flow → `DIAGRAMA-ARQUITECTURA.txt` línea 175
- ACL Flow → `DIAGRAMA-ARQUITECTURA.txt` línea 150

### Próximos Pasos
- Fase 1 (Domain) → `RESUMEN-ESTRUCTURA-CREADA.md` línea 150
- Fase 2 (Application) → `RESUMEN-ESTRUCTURA-CREADA.md` línea 170
- Fase 3 (Infrastructure) → `RESUMEN-ESTRUCTURA-CREADA.md` línea 190
- Fase 4 (Web) → `RESUMEN-ESTRUCTURA-CREADA.md` línea 210
- Fase 5 (Testing) → `RESUMEN-ESTRUCTURA-CREADA.md` línea 230

---

## ⚙️ MANTENIMIENTO DE DOCUMENTACIÓN

Este índice debe actualizarse cuando:
- ✅ Se agregue nuevo documento arquitectónico
- ✅ Se modifique estructura de paquetes
- ✅ Se agreguen nuevas capas o módulos
- ✅ Se implementen nuevos patrones

**Responsable**: Arquitecto de Software / Tech Lead

---

## 📞 SOPORTE

Para consultas sobre la arquitectura:
1. Revisar este índice primero
2. Buscar en el documento específico
3. Consultar al Tech Lead si persisten dudas

---

**Última actualización**: 2026-01-23  
**Versión de documentación**: 1.0  
**Estado**: ✅ Completo y validado  

---

*Este índice es el punto de entrada a toda la documentación arquitectónica del proyecto service-users*
