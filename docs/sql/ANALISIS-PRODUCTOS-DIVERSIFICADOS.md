# ANÁLISIS: PRODUCTOS DIVERSIFICADOS EN PHARMA-SUITE
## Medicamentos, Insumos Médicos, Juguetes, Ropa para Bebés, etc.
## Fecha: 2026-02-09

---

## 🔍 ANÁLISIS DEL ESQUEMA ACTUAL

### ✅ FORTALEZAS DEL DISEÑO ACTUAL

El esquema **YA ESTÁ PREPARADO** para manejar productos diversificados gracias a:

#### 1. **Tabla `categorias` - Diseño Flexible**

```sql
CREATE TABLE categorias (
    ...
    es_medicamento BOOLEAN DEFAULT TRUE,  ← Distingue medicamentos de otros productos
    aplica_receta BOOLEAN DEFAULT FALSE,  ← Solo para medicamentos
    aplica_control_especial BOOLEAN DEFAULT FALSE,
    requiere_refrigeracion BOOLEAN DEFAULT FALSE,
    es_controlado BOOLEAN DEFAULT FALSE,
    ...
)
```

**✅ VENTAJA:** El campo `es_medicamento` permite diferenciar:
- `TRUE` → Medicamentos (con regulaciones DIGEMID)
- `FALSE` → Otros productos (insumos, juguetes, ropa, etc.)

#### 2. **Tabla `productos` - Campos Opcionales**

```sql
CREATE TABLE productos (
    nombre_comercial VARCHAR(300) NOT NULL,     ← Obligatorio para todos
    nombre_generico VARCHAR(300),               ← NULL para no medicamentos ✅
    concentracion VARCHAR(200),                 ← NULL para no medicamentos ✅
    forma_farmaceutica VARCHAR(100),            ← NULL para no medicamentos ✅
    via_administracion VARCHAR(100),            ← NULL para no medicamentos ✅
    laboratorio VARCHAR(200),                   ← NULL para no medicamentos ✅
    principio_activo VARCHAR(500),              ← NULL para no medicamentos ✅
    registro_sanitario VARCHAR(100),            ← NULL para no medicamentos ✅
    requiere_receta BOOLEAN DEFAULT FALSE,      ← FALSE para no medicamentos ✅
    es_controlado BOOLEAN DEFAULT FALSE,        ← FALSE para no medicamentos ✅
    lote_requerido BOOLEAN DEFAULT TRUE,        ← Ajustable por tipo ✅
    ...
)
```

**✅ VENTAJA:** Los campos farmacéuticos son opcionales (NULL permitido), por lo que:
- **Medicamentos:** Usan todos los campos
- **Insumos médicos:** Usan registro sanitario, pero no principio activo
- **Juguetes/Ropa:** Solo usan campos básicos (código, nombre, precio, stock)

---

## 📊 COMPORTAMIENTO POR TIPO DE PRODUCTO

### 🔴 TIPO 1: MEDICAMENTOS

#### Características:
- `es_medicamento = TRUE`
- Requieren todos los campos farmacéuticos
- Control de lotes OBLIGATORIO
- Alertas de vencimiento
- Pueden requerir receta
- Pueden ser controlados (estupefacientes)

#### Ejemplo:
```sql
INSERT INTO categorias (codigo, nombre, es_medicamento, aplica_receta, estado, created_by) 
VALUES ('MED-001', 'Analgésicos', TRUE, FALSE, '1', 'SYSTEM');

INSERT INTO productos (
    codigo, nombre_comercial, nombre_generico, categoria_id,
    concentracion, forma_farmaceutica, via_administracion,
    principio_activo, registro_sanitario,
    requiere_receta, es_controlado, lote_requerido,
    unidad_medida, precio_venta, estado, created_by
) VALUES (
    'PROD-001', 'PARACETAMOL 500MG', 'Paracetamol', 1,
    '500mg', 'Tableta', 'Oral',
    'Paracetamol', 'REG-DIGEMID-12345',
    FALSE, FALSE, TRUE,
    'CAJ', 25.00, '1', 'SYSTEM'
);
```

**✅ Validaciones Aplicables:**
- Registro sanitario obligatorio
- Alerta de vencimiento de lote
- Control en libro de estupefacientes si `es_controlado = TRUE`
- Validación de receta si `requiere_receta = TRUE`

---

### 🟢 TIPO 2: INSUMOS MÉDICOS

#### Características:
- `es_medicamento = FALSE`
- Registro sanitario requerido (DIGEMID)
- Control de lotes RECOMENDADO
- NO requieren receta (excepciones)
- NO son controlados

#### Categorías Típicas:
- Gasas, vendas, apósitos
- Jeringas, agujas, catéteres
- Guantes quirúrgicos
- Termómetros, tensiómetros
- Mascarillas, alcohol, desinfectantes

#### Ejemplo:
```sql
INSERT INTO categorias (codigo, nombre, es_medicamento, aplica_receta, requiere_refrigeracion, estado, created_by) 
VALUES 
('INS-001', 'Material de Curación', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('INS-002', 'Dispositivos Médicos', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('INS-003', 'Productos de Higiene Hospitalaria', FALSE, FALSE, FALSE, '1', 'SYSTEM');

INSERT INTO productos (
    codigo, nombre_comercial, categoria_id,
    presentacion, fabricante, registro_sanitario,
    requiere_receta, es_controlado, lote_requerido,
    unidad_medida, precio_venta, estado, created_by
) VALUES (
    'INS-001', 'GASA ESTÉRIL 10x10cm', 2,
    'Paquete x 100 unidades', 'Medical Supplies SAC', 'REG-DIGEMID-INS-456',
    FALSE, FALSE, TRUE,
    'PKT', 15.00, '1', 'SYSTEM'
),
(
    'INS-002', 'JERINGA DESCARTABLE 5ml', 2,
    'Caja x 100 unidades', 'MedEquip Peru', 'REG-DIGEMID-INS-789',
    FALSE, FALSE, TRUE,
    'CAJ', 80.00, '1', 'SYSTEM'
);
```

**✅ Validaciones Aplicables:**
- Registro sanitario obligatorio (DIGEMID para dispositivos médicos)
- Alerta de vencimiento (si aplica)
- NO requiere receta
- NO va a libro de estupefacientes

**Campos NULL permitidos:**
- `nombre_generico` → NULL ✅
- `concentracion` → NULL ✅
- `forma_farmaceutica` → NULL ✅
- `via_administracion` → NULL ✅
- `principio_activo` → NULL ✅

---

### 🟡 TIPO 3: PRODUCTOS DE CUIDADO PERSONAL

#### Características:
- `es_medicamento = FALSE`
- Registro sanitario NO requerido (excepto cosméticos regulados)
- Control de lotes OPCIONAL
- NO requieren receta
- NO son controlados

#### Categorías Típicas:
- Shampoos, jabones, cremas
- Pañales, toallas húmedas
- Protectores solares
- Pastas dentales, enjuagues bucales
- Desodorantes, perfumes

#### Ejemplo:
```sql
INSERT INTO categorias (codigo, nombre, es_medicamento, aplica_receta, estado, created_by) 
VALUES 
('CUI-001', 'Cuidado del Bebé', FALSE, FALSE, '1', 'SYSTEM'),
('CUI-002', 'Higiene Personal', FALSE, FALSE, '1', 'SYSTEM'),
('CUI-003', 'Cosméticos', FALSE, FALSE, '1', 'SYSTEM');

INSERT INTO productos (
    codigo, codigo_barras, nombre_comercial, categoria_id,
    presentacion, fabricante,
    requiere_receta, es_controlado, lote_requerido,
    unidad_medida, precio_venta, estado, created_by
) VALUES (
    'CUI-001', '7501234567890', 'PAÑALES HUGGIES TALLA M', 3,
    'Paquete x 36 unidades', 'Kimberly-Clark',
    FALSE, FALSE, FALSE,
    'PKT', 45.00, '1', 'SYSTEM'
),
(
    'CUI-002', '7501234567891', 'SHAMPOO JOHNSON\'S BABY 400ml', 3,
    'Frasco x 400ml', 'Johnson & Johnson',
    FALSE, FALSE, FALSE,
    'UNI', 18.50, '1', 'SYSTEM'
);
```

**✅ Validaciones Aplicables:**
- Registro sanitario OPCIONAL
- Control de lotes OPCIONAL (`lote_requerido = FALSE`)
- NO requiere alertas de vencimiento críticas
- NO requiere receta
- NO va a libro de estupefacientes

**Campos NULL permitidos:**
- Prácticamente todos los campos farmacéuticos pueden ser NULL

---

### 🔵 TIPO 4: JUGUETES Y ENTRETENIMIENTO

#### Características:
- `es_medicamento = FALSE`
- Registro sanitario NO requerido
- Control de lotes NO necesario
- NO requieren receta
- NO son controlados

#### Categorías Típicas:
- Juguetes para bebés
- Libros infantiles
- Peluches
- Artículos de entretención

#### Ejemplo:
```sql
INSERT INTO categorias (codigo, nombre, es_medicamento, aplica_receta, estado, created_by) 
VALUES 
('JUG-001', 'Juguetes para Bebés', FALSE, FALSE, '1', 'SYSTEM'),
('JUG-002', 'Peluches', FALSE, FALSE, '1', 'SYSTEM'),
('JUG-003', 'Libros Infantiles', FALSE, FALSE, '1', 'SYSTEM');

INSERT INTO productos (
    codigo, codigo_barras, nombre_comercial, categoria_id,
    presentacion, fabricante, pais_origen,
    requiere_receta, es_controlado, lote_requerido,
    unidad_medida, precio_venta, 
    edad_recomendada_min, edad_recomendada_max,
    estado, created_by
) VALUES (
    'JUG-001', '7501234567892', 'SONAJERO FISHER-PRICE', 4,
    'Unidad', 'Mattel', 'China',
    FALSE, FALSE, FALSE,
    'UNI', 35.00,
    0, 12,
    '1', 'SYSTEM'
),
(
    'JUG-002', '7501234567893', 'PELUCHE OSO TEDDY 30cm', 5,
    'Unidad', 'Toys & Bears SAC', 'Perú',
    FALSE, FALSE, FALSE,
    'UNI', 45.00,
    0, 99,
    '1', 'SYSTEM'
);
```

**⚠️ OBSERVACIÓN:** Los campos `edad_recomendada_min` y `edad_recomendada_max` NO existen en la tabla actual.

**✅ Validaciones Aplicables:**
- SIN registro sanitario
- SIN control de lotes
- SIN alertas de vencimiento
- SIN receta
- SIN control especial

---

### 🟣 TIPO 5: ROPA Y ACCESORIOS PARA BEBÉS

#### Características:
- `es_medicamento = FALSE`
- Registro sanitario NO requerido
- Control de lotes NO necesario
- Puede requerir tallas
- NO requieren receta

#### Categorías Típicas:
- Ropa para bebés (bodys, pijamas, etc.)
- Medias, gorros, guantes
- Baberos, chupones
- Cobijas, mantas

#### Ejemplo:
```sql
INSERT INTO categorias (codigo, nombre, es_medicamento, aplica_receta, estado, created_by) 
VALUES 
('ROP-001', 'Ropa para Bebés', FALSE, FALSE, '1', 'SYSTEM'),
('ROP-002', 'Accesorios para Bebés', FALSE, FALSE, '1', 'SYSTEM');

INSERT INTO productos (
    codigo, codigo_barras, nombre_comercial, categoria_id,
    presentacion, fabricante,
    requiere_receta, es_controlado, lote_requerido,
    unidad_medida, precio_venta,
    talla, color, material,
    estado, created_by
) VALUES (
    'ROP-001', '7501234567894', 'BODY BEBÉ MANGA LARGA', 6,
    'Unidad', 'Baby Clothes SAC',
    FALSE, FALSE, FALSE,
    'UNI', 25.00,
    '6-12 meses', 'Celeste', 'Algodón 100%',
    '1', 'SYSTEM'
);
```

**⚠️ OBSERVACIÓN:** Los campos `talla`, `color`, `material` NO existen en la tabla actual.

---

## 🔧 AJUSTES NECESARIOS AL ESQUEMA

### ⚠️ PROBLEMA IDENTIFICADO

La tabla `productos` actual está **optimizada para medicamentos** pero carece de campos para:
- Tallas (ropa)
- Colores (ropa, juguetes)
- Materiales (ropa, juguetes)
- Edad recomendada (juguetes)
- Género (ropa)
- Certificaciones de seguridad (juguetes)

### ✅ SOLUCIÓN PROPUESTA: ENFOQUE HÍBRIDO

#### **OPCIÓN 1: Campos Adicionales en Tabla `productos` (Recomendado para MVP)**

**Ventajas:**
- ✅ Simple de implementar
- ✅ Consultas más rápidas
- ✅ Sin joins adicionales

**Desventajas:**
- ⚠️ Campos NULL para productos que no los usan
- ⚠️ Menos flexible para atributos específicos

```sql
ALTER TABLE productos ADD COLUMN talla VARCHAR(20);
ALTER TABLE productos ADD COLUMN color VARCHAR(50);
ALTER TABLE productos ADD COLUMN material VARCHAR(200);
ALTER TABLE productos ADD COLUMN genero VARCHAR(1);
ALTER TABLE productos ADD COLUMN edad_min SMALLINT;
ALTER TABLE productos ADD COLUMN edad_max SMALLINT;
ALTER TABLE productos ADD COLUMN peso_neto DECIMAL(10, 3);
ALTER TABLE productos ADD COLUMN certificaciones VARCHAR(500);

ALTER TABLE productos ADD CONSTRAINT chk_producto_genero 
    CHECK (genero IS NULL OR genero IN ('M', 'F', 'U'));
```

---

#### **OPCIÓN 2: Tabla `producto_atributos` (EAV - Entity-Attribute-Value)**

**Ventajas:**
- ✅ Máxima flexibilidad
- ✅ Sin modificar estructura principal
- ✅ Atributos dinámicos por categoría

**Desventajas:**
- ⚠️ Consultas más complejas
- ⚠️ Más difícil de validar
- ⚠️ Performance inferior en búsquedas

```sql
CREATE SEQUENCE seq_producto_atributos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE producto_atributos (
    atributo_id INTEGER NOT NULL DEFAULT nextval('seq_producto_atributos_id'),
    producto_id INTEGER NOT NULL,
    nombre_atributo VARCHAR(100) NOT NULL,
    valor_atributo VARCHAR(500) NOT NULL,
    tipo_dato VARCHAR(20) NOT NULL,
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_producto_atributos PRIMARY KEY (atributo_id),
    CONSTRAINT fk_prod_attr_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT uq_producto_atributo UNIQUE (producto_id, nombre_atributo),
    CONSTRAINT chk_prod_attr_tipo CHECK (tipo_dato IN ('STRING', 'NUMBER', 'DATE', 'BOOLEAN'))
);

CREATE INDEX idx_prod_attr_producto ON producto_atributos(producto_id);
CREATE INDEX idx_prod_attr_nombre ON producto_atributos(nombre_atributo);
```

**Ejemplo de uso:**
```sql
INSERT INTO producto_atributos (producto_id, nombre_atributo, valor_atributo, tipo_dato, created_by) VALUES
(100, 'TALLA', '6-12 meses', 'STRING', 'SYSTEM'),
(100, 'COLOR', 'Celeste', 'STRING', 'SYSTEM'),
(100, 'MATERIAL', 'Algodón 100%', 'STRING', 'SYSTEM'),
(100, 'GENERO', 'M', 'STRING', 'SYSTEM');
```

---

#### **OPCIÓN 3: Tablas Específicas por Tipo (Herencia de Tabla)**

**Ventajas:**
- ✅ Estructura limpia y especializada
- ✅ Validaciones específicas por tipo

**Desventajas:**
- ⚠️ Mayor complejidad
- ⚠️ Múltiples tablas que mantener
- ⚠️ Consultas más complejas (UNION)

```sql
CREATE TABLE productos_ropa (
    producto_ropa_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    talla VARCHAR(20) NOT NULL,
    color VARCHAR(50) NOT NULL,
    material VARCHAR(200) NOT NULL,
    genero VARCHAR(1) NOT NULL,
    tipo_prenda VARCHAR(50) NOT NULL,
    CONSTRAINT pk_productos_ropa PRIMARY KEY (producto_ropa_id),
    CONSTRAINT fk_prod_ropa_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT chk_prod_ropa_genero CHECK (genero IN ('M', 'F', 'U'))
);

CREATE TABLE productos_juguetes (
    producto_juguete_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    edad_minima SMALLINT NOT NULL,
    edad_maxima SMALLINT NOT NULL,
    certificaciones VARCHAR(500),
    material VARCHAR(200),
    requiere_pilas BOOLEAN DEFAULT FALSE,
    tipo_pilas VARCHAR(50),
    CONSTRAINT pk_productos_juguetes PRIMARY KEY (producto_juguete_id),
    CONSTRAINT fk_prod_jug_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id)
);
```

---

## 🎯 RECOMENDACIÓN FINAL

### ✅ **ENFOQUE RECOMENDADO: HÍBRIDO**

**Para MVP y Producción Inmediata:**

1. **Mantener esquema actual** → Funciona perfectamente para medicamentos e insumos médicos

2. **Agregar campos básicos a `productos`** → Para atributos comunes:
   ```sql
   - talla VARCHAR(50)
   - color VARCHAR(50)
   - material VARCHAR(200)
   - genero VARCHAR(1)
   - edad_min SMALLINT
   - edad_max SMALLINT
   ```

3. **Crear tabla `producto_atributos`** → Para atributos específicos y flexibles

4. **Ajustar tabla `categorias`** → Agregar tipo de producto:
   ```sql
   - tipo_producto VARCHAR(2) NOT NULL DEFAULT '01'
   ```

**Códigos tipo_producto:**
- `01` → Medicamentos
- `02` → Insumos Médicos
- `03` → Cuidado Personal
- `04` → Juguetes
- `05` → Ropa y Accesorios
- `06` → Alimentos y Bebidas
- `07` → Otros

---

## 📋 COMPORTAMIENTO DE VALIDACIONES POR TIPO

### Tabla de Validaciones:

| Validación | Medicamentos | Insumos Médicos | Cuidado Personal | Juguetes | Ropa |
|------------|--------------|-----------------|------------------|----------|------|
| Registro Sanitario | ✅ Obligatorio | ✅ Obligatorio | ⚠️ Opcional | ❌ No aplica | ❌ No aplica |
| Control de Lotes | ✅ Obligatorio | ✅ Recomendado | ⚠️ Opcional | ❌ No aplica | ❌ No aplica |
| Alerta Vencimiento | ✅ Obligatorio | ✅ Obligatorio | ⚠️ Opcional | ❌ No aplica | ❌ No aplica |
| Requiere Receta | ✅ Si aplica | ⚠️ Excepcional | ❌ No aplica | ❌ No aplica | ❌ No aplica |
| Libro Estupefacientes | ✅ Si controlado | ❌ No aplica | ❌ No aplica | ❌ No aplica | ❌ No aplica |
| Principio Activo | ✅ Obligatorio | ❌ No aplica | ❌ No aplica | ❌ No aplica | ❌ No aplica |
| Concentración | ✅ Obligatorio | ❌ No aplica | ❌ No aplica | ❌ No aplica | ❌ No aplica |
| Laboratorio | ✅ Obligatorio | ⚠️ Opcional | ⚠️ Opcional | ❌ No aplica | ❌ No aplica |
| Cadena de Frío | ✅ Si refrigerado | ⚠️ Si aplica | ❌ No aplica | ❌ No aplica | ❌ No aplica |
| IGV | ✅ Aplica | ✅ Aplica | ✅ Aplica | ✅ Aplica | ✅ Aplica |

---

## 💡 REGLAS DE NEGOCIO POR TIPO

### 🔴 MEDICAMENTOS
```javascript
if (categoria.es_medicamento && categoria.tipo_producto === '01') {
    validar(producto.registro_sanitario IS NOT NULL);
    validar(producto.principio_activo IS NOT NULL);
    validar(producto.lote_requerido === TRUE);
    
    if (producto.es_controlado) {
        registrar_en_libro_estupefacientes();
    }
    
    if (producto.requiere_receta) {
        validar_receta_medica();
    }
    
    alertar_si_vencimiento_proximo();
}
```

### 🟢 INSUMOS MÉDICOS
```javascript
if (categoria.tipo_producto === '02') {
    validar(producto.registro_sanitario IS NOT NULL);
    recomendar(producto.lote_requerido === TRUE);
    
    alertar_si_vencimiento_proximo();
    NO_validar_receta();
    NO_registrar_libro_estupefacientes();
}
```

### 🟡 CUIDADO PERSONAL / JUGUETES / ROPA
```javascript
if (categoria.tipo_producto IN ('03', '04', '05')) {
    permitir(producto.registro_sanitario IS NULL);
    permitir(producto.lote_requerido === FALSE);
    permitir(producto.nombre_generico IS NULL);
    permitir(producto.principio_activo IS NULL);
    
    NO_alertar_vencimiento_critico();
    NO_validar_receta();
    NO_registrar_libro_estupefacientes();
    
    if (categoria.tipo_producto === '04') { // Juguetes
        validar(producto.edad_min IS NOT NULL);
        validar_certificaciones_seguridad();
    }
    
    if (categoria.tipo_producto === '05') { // Ropa
        validar(producto.talla IS NOT NULL);
    }
}
```

---

## ✅ CONCLUSIÓN

### **El esquema actual SÍ FUNCIONA para productos diversificados con ajustes menores:**

1. ✅ **Categorías jerárquicas** permiten clasificación flexible
2. ✅ **Campo `es_medicamento`** diferencia productos regulados
3. ✅ **Campos farmacéuticos OPCIONALES** (NULL) permiten otros productos
4. ✅ **Control de lotes configurable** por producto

### **Ajustes Recomendados (Prioridad Media):**

1. Agregar campo `tipo_producto` en `categorias`
2. Agregar campos básicos en `productos`: talla, color, material, edad_min, edad_max
3. Crear tabla `producto_atributos` para flexibilidad
4. Ajustar validaciones en capa de aplicación según tipo de producto
5. Configurar alertas diferenciadas por tipo

### **Sin ajustes:**
- ✅ Sistema funcional para medicamentos e insumos médicos
- ⚠️ Limitado para ropa (sin tallas) y juguetes (sin edad recomendada)
- ✅ Todos los productos pueden venderse normalmente
- ✅ Control de stock funciona igual para todos

---

**Responsable:** Arquitecto de Software + Analista Funcional  
**Próximo Paso:** Implementar ajustes en Sprint 1 (post-MVP)  
**Prioridad:** 🟡 MEDIA (No bloqueante para producción)

