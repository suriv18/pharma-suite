# 🗺️ MAPA DE NAVEGACIÓN - PHARMA SUITE

**Guía rápida para desarrolladores**

---

## 🎯 INICIO RÁPIDO

### Para nuevos desarrolladores:
1. Lee: `RESUMEN-EJECUTIVO.txt` (2 minutos)
2. Revisa: `RESUMEN-ARQUITECTURA-IMPLEMENTADA.md` (10 minutos)
3. Estudia: `DIAGRAMA-ARQUITECTURA-DETALLADO.txt` (15 minutos)
4. Explora: Estructura de código en `src/main/java/.../pharma/README.md`

### Para arquitectos:
1. Valida: `VALIDACION-ARQUITECTURA.md`
2. Referencia: `promp-maestro-arquitectura-v2.txt`
3. Documenta cambios en este directorio

---

## 📂 ESTRUCTURA DE DOCUMENTACIÓN

```
docs/arquitectura/
│
├── 📘 RESUMEN-EJECUTIVO.txt                    ⭐ START HERE (Quick Overview)
├── 📘 RESUMEN-ARQUITECTURA-IMPLEMENTADA.md     ⭐ Guía completa de arquitectura
├── 📊 DIAGRAMA-ARQUITECTURA-DETALLADO.txt      ⭐ Diagramas visuales y flujos
│
├── ✅ VALIDACION-ARQUITECTURA.md               Checklist de cumplimiento
├── 📚 INDEX-DOCUMENTACION-COMPLETO.md          Índice maestro
├── 🗺️ MAPA-NAVEGACION.md                      Este archivo
│
├── 📄 promp-maestro-arquitectura-v2.txt        [REFERENCIA] Reglas base
├── 📄 promp-maestro-arquitectura-v1.txt        [HISTÓRICO] Versión anterior
│
├── 🌳 ESTRUCTURA-PAQUETES-IMPLEMENTADA.txt     Árbol de directorios
├── 📝 ESTRUCTURA-PAQUETES-CREADA.md            Registro de creación
├── 📝 ESTRUCTURA-PAQUETES.md                   Propuesta inicial
├── 📝 TREE-ESTRUCTURA.txt                      Árbol previo
│
├── 📋 RESUMEN-ESTRUCTURA-CREADA.md             Resumen histórico
├── 📋 INDICE-DOCUMENTACION.md                  Índice previo
├── 📝 arquitectura.txt                         Notas iniciales
├── 📝 DIAGRAMA-ARQUITECTURA.txt                Diagramas iniciales
├── 📝 promp-aquitectura.txt                    Prompt inicial
└── 📖 README.md                                README de arquitectura
```

---

## 🔍 BÚSQUEDA RÁPIDA POR NECESIDAD

### "Necesito entender la arquitectura rápidamente"
→ `RESUMEN-EJECUTIVO.txt` (2 min)

### "Necesito entender la arquitectura en detalle"
→ `RESUMEN-ARQUITECTURA-IMPLEMENTADA.md` (lectura completa)

### "Necesito ver cómo fluyen las peticiones"
→ `DIAGRAMA-ARQUITECTURA-DETALLADO.txt` (sección "FLUJO DE PETICIÓN")

### "Necesito saber qué paquete usar para mi código"
→ `src/main/java/.../pharma/README.md` + `RESUMEN-ARQUITECTURA-IMPLEMENTADA.md`

### "Necesito validar que mi diseño cumple las reglas"
→ `VALIDACION-ARQUITECTURA.md` (checklist) + `promp-maestro-arquitectura-v2.txt`

### "Necesito entender CQRS en este proyecto"
→ `DIAGRAMA-ARQUITECTURA-DETALLADO.txt` (sección "SEPARACIÓN CQRS")

### "Necesito integrar un nuevo microservicio externo"
→ `RESUMEN-ARQUITECTURA-IMPLEMENTADA.md` (sección "Ports & Adapters - ACL")

### "Necesito saber cómo testear mi código"
→ `src/main/java/.../pharma/README.md` (sección "Testing Strategy")

### "Necesito ver toda la documentación disponible"
→ `INDEX-DOCUMENTACION-COMPLETO.md`

---

## 📦 ESTRUCTURA DE CÓDIGO

```
src/main/java/org/softprimesolutions/pharma/
│
├── 📖 README.md                             ⭐ Guía de desarrollo en código
│
├── 🔵 domain/                               [CAPA 1] Dominio (framework-free)
│   ├── enums/                              Enumeraciones de negocio
│   ├── event/                              Eventos de dominio
│   ├── exception/                          Excepciones de dominio
│   ├── model/                              Entidades y Agregados
│   ├── vo/                                 Value Objects (inmutables)
│   ├── policy/                             Políticas de negocio
│   └── shared/                             Componentes compartidos
│
├── 🟢 application/                          [CAPA 2] Casos de uso
│   ├── dto/
│   │   ├── command/                        DTOs de Commands (escritura)
│   │   ├── query/                          DTOs de Queries (lectura)
│   │   └── result/                         DTOs de resultados
│   ├── port/
│   │   ├── in/                             Puertos de entrada (Use Cases)
│   │   └── out/                            Puertos de salida (SPI)
│   │       ├── persistence/               
│   │       ├── client/                    
│   │       ├── security/                  
│   │       ├── messaging/                 
│   │       └── storage/                   
│   ├── usecase/
│   │   ├── command/                        Casos de uso escritura (CQRS)
│   │   └── query/                          Casos de uso lectura (CQRS)
│   └── mapper/                             Mappers entre capas
│
├── 🟡 infrastructure/                       [CAPA 3] Adaptadores técnicos
│   ├── config/                             Configuraciones Spring
│   ├── persistence/
│   │   ├── write/                          Persistencia escritura (CQRS)
│   │   │   ├── entity/                     Entidades JPA
│   │   │   ├── repository/                 Repositorios JPA
│   │   │   ├── mapper/                     Mappers JPA ↔ Domain
│   │   │   └── adapter/                    Implementaciones de Ports
│   │   └── read/                           Persistencia lectura (CQRS)
│   │       ├── projection/                 Proyecciones optimizadas
│   │       ├── repository/                 Repositorios de lectura
│   │       └── adapter/                    Implementaciones de lectura
│   ├── client/                             Clientes HTTP externos (ACL)
│   │   ├── asegurado/
│   │   ├── maestros/
│   │   ├── ipress/
│   │   ├── reniec/
│   │   └── sunat/
│   │       ├── adapter/                    Implementación del Port
│   │       ├── http/                       Cliente HTTP (Feign/WebClient)
│   │       ├── dto/                        DTOs externos
│   │       ├── mapper/                     ACL Mapper
│   │       ├── error/                      Manejo de errores
│   │       └── config/                     Configuración
│   ├── messaging/                          Kafka, RabbitMQ
│   ├── storage/                            S3, Files
│   └── security/
│       └── outbound/                       Obtención de usuario
│
└── 🔴 web/                                  [CAPA 4] API REST
    ├── controller/                         Controladores REST
    ├── dto/
    │   ├── request/                        DTOs entrada HTTP
    │   └── response/                       DTOs salida HTTP
    ├── mapper/                             Mappers HTTP ↔ Application
    ├── exception/                          Exception Handlers
    └── security/                           JWT, Security Config
        ├── JwtAuthFilter.java
        ├── JwtUtil.java
        └── SecurityConfig.java
```

---

## 🎯 REGLAS DE ORO (Dependency Rule)

```
❌ domain/       NO depende de nadie
   ↑
✅ application/  depende SOLO de domain
   ↑
✅ infrastructure/ depende de application + domain
   
✅ web/          depende SOLO de application (NUNCA de infrastructure)
```

---

## 📞 PREGUNTAS FRECUENTES

### ¿Dónde pongo mi entidad de negocio?
→ `domain/model/`

### ¿Dónde pongo un Value Object como "Precio"?
→ `domain/vo/`

### ¿Dónde defino un caso de uso de creación?
→ Interface en `application/port/in/`, implementación en `application/usecase/command/`

### ¿Dónde implemento el repositorio JPA?
→ `infrastructure/persistence/write/` o `read/` según CQRS

### ¿Dónde pongo el adaptador para llamar a Reniec?
→ `infrastructure/client/reniec/adapter/`

### ¿Dónde mapeo DTOs externos de Sunat a mi dominio?
→ `infrastructure/client/sunat/mapper/` (ACL Mapper)

### ¿Dónde expongo un endpoint REST?
→ `web/controller/`

### ¿Puedo usar @Entity en domain/?
→ ❌ NO! Domain es framework-free. Usa @Entity solo en `infrastructure/persistence/write/entity/`

### ¿Puedo inyectar un repositorio JPA en application/?
→ ❌ NO! Application solo conoce Ports (interfaces). Infrastructure implementa.

### ¿Dónde implemento el filtro JWT?
→ `web/security/JwtAuthFilter.java`

### ¿Dónde obtengo el usuario actual desde SecurityContext?
→ Adapter en `infrastructure/security/outbound/` que implementa Port de `application/port/out/security/`

---

## 🔗 ENLACES ÚTILES

### Documentación Principal
- [Resumen Ejecutivo](./RESUMEN-EJECUTIVO.txt)
- [Arquitectura Completa](./RESUMEN-ARQUITECTURA-IMPLEMENTADA.md)
- [Diagramas](./DIAGRAMA-ARQUITECTURA-DETALLADO.txt)
- [Validación](./VALIDACION-ARQUITECTURA.md)

### Referencias
- [Prompt Maestro v2](./promp-maestro-arquitectura-v2.txt)
- [Clean Architecture - Uncle Bob](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [DDD - Eric Evans](https://www.domainlanguage.com/ddd/)
- [Hexagonal Architecture](https://alistair.cockburn.us/hexagonal-architecture/)

---

## 📝 CHANGELOG

### v1.0 - 2026-02-08
- ✅ Estructura completa de paquetes implementada (95+ directorios)
- ✅ Documentación exhaustiva generada
- ✅ Validación 100% cumplida con prompt maestro
- ✅ Archivos .gitkeep para control de versiones

---

**Última actualización:** 2026-02-08  
**Mantenido por:** Equipo de Arquitectura  
**Estado:** 🟢 Activo y listo para desarrollo

