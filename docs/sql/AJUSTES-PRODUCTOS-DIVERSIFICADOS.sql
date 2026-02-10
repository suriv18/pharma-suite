# SCRIPT SQL: AJUSTES PARA PRODUCTOS DIVERSIFICADOS
## Pharma-Suite - Soporte para Medicamentos, Insumos, Juguetes, Ropa, etc.
## Fecha: 2026-02-09

---

## 📋 AJUSTES A IMPLEMENTAR

### 1. AGREGAR CAMPO `tipo_producto` EN TABLA `categorias`

```sql
ALTER TABLE categorias ADD COLUMN tipo_producto VARCHAR(2) NOT NULL DEFAULT '01';

ALTER TABLE categorias ADD CONSTRAINT chk_categoria_tipo_producto
    CHECK (tipo_producto IN ('01', '02', '03', '04', '05', '06', '07', '99'));

CREATE INDEX idx_categorias_tipo_producto ON categorias(tipo_producto);

COMMENT ON COLUMN categorias.tipo_producto IS
    '01=Medicamentos, 02=Insumos Médicos, 03=Cuidado Personal, 04=Juguetes, 05=Ropa y Accesorios, 06=Alimentos y Bebidas, 07=Suplementos Nutricionales, 99=Otros';
```

---

### 2. AGREGAR CAMPOS ADICIONALES EN TABLA `productos`

```sql
ALTER TABLE productos ADD COLUMN talla VARCHAR(50);
ALTER TABLE productos ADD COLUMN color VARCHAR(50);
ALTER TABLE productos ADD COLUMN material VARCHAR(200);
ALTER TABLE productos ADD COLUMN genero VARCHAR(1);
ALTER TABLE productos ADD COLUMN edad_minima SMALLINT;
ALTER TABLE productos ADD COLUMN edad_maxima SMALLINT;
ALTER TABLE productos ADD COLUMN peso_neto DECIMAL(10, 3);
ALTER TABLE productos ADD COLUMN volumen_neto DECIMAL(10, 3);
ALTER TABLE productos ADD COLUMN certificaciones VARCHAR(500);
ALTER TABLE productos ADD COLUMN requiere_pilas BOOLEAN DEFAULT FALSE;
ALTER TABLE productos ADD COLUMN tipo_pilas VARCHAR(50);
ALTER TABLE productos ADD COLUMN dimensiones VARCHAR(100);

ALTER TABLE productos ADD CONSTRAINT chk_producto_genero
    CHECK (genero IS NULL OR genero IN ('M', 'F', 'U', 'N'));

ALTER TABLE productos ADD CONSTRAINT chk_producto_edad
    CHECK (edad_minima IS NULL OR edad_maxima IS NULL OR edad_minima <= edad_maxima);

CREATE INDEX idx_productos_talla ON productos(talla) WHERE talla IS NOT NULL;
CREATE INDEX idx_productos_color ON productos(color) WHERE color IS NOT NULL;
CREATE INDEX idx_productos_genero ON productos(genero) WHERE genero IS NOT NULL;
CREATE INDEX idx_productos_edad ON productos(edad_minima, edad_maxima) WHERE edad_minima IS NOT NULL;

COMMENT ON COLUMN productos.genero IS 'M=Masculino, F=Femenino, U=Unisex, N=No aplica';
COMMENT ON COLUMN productos.talla IS 'Talla para ropa y calzado (ej: RN, 0-3m, 6-12m, S, M, L, XL)';
COMMENT ON COLUMN productos.edad_minima IS 'Edad mínima recomendada en meses';
COMMENT ON COLUMN productos.edad_maxima IS 'Edad máxima recomendada en meses (999=sin límite)';
```

---

### 3. CREAR TABLA `producto_atributos` (EAV)

```sql
CREATE SEQUENCE seq_producto_atributos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE producto_atributos (
    atributo_id INTEGER NOT NULL DEFAULT nextval('seq_producto_atributos_id'),
    producto_id INTEGER NOT NULL,
    nombre_atributo VARCHAR(100) NOT NULL,
    valor_atributo VARCHAR(500) NOT NULL,
    tipo_dato VARCHAR(20) NOT NULL DEFAULT 'STRING',
    orden_visualizacion SMALLINT,
    es_filtrable BOOLEAN DEFAULT FALSE,
    es_visible_publico BOOLEAN DEFAULT TRUE,
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_producto_atributos PRIMARY KEY (atributo_id),
    CONSTRAINT fk_prod_attr_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id) ON DELETE CASCADE,
    CONSTRAINT uq_producto_atributo UNIQUE (producto_id, nombre_atributo),
    CONSTRAINT chk_prod_attr_tipo CHECK (tipo_dato IN ('STRING', 'NUMBER', 'DATE', 'BOOLEAN', 'LIST'))
);

CREATE INDEX idx_prod_attr_producto ON producto_atributos(producto_id);
CREATE INDEX idx_prod_attr_nombre ON producto_atributos(nombre_atributo);
CREATE INDEX idx_prod_attr_filtrable ON producto_atributos(es_filtrable, nombre_atributo) WHERE es_filtrable = TRUE;

COMMENT ON TABLE producto_atributos IS
    'Atributos dinámicos para productos (EAV pattern). Permite flexibilidad sin modificar estructura principal.';
```

---

### 4. ACTUALIZAR CATEGORÍAS EXISTENTES

```sql
UPDATE categorias
SET tipo_producto = '01',
    es_medicamento = TRUE
WHERE codigo IN ('CAT-001', 'CAT-002', 'CAT-003', 'CAT-005', 'CAT-008', 'CAT-009');

UPDATE categorias
SET tipo_producto = '07',
    es_medicamento = FALSE
WHERE codigo = 'CAT-004';

UPDATE categorias
SET tipo_producto = '03',
    es_medicamento = FALSE
WHERE codigo = 'CAT-006';

UPDATE categorias
SET tipo_producto = '01',
    es_medicamento = TRUE
WHERE codigo = 'CAT-007';

UPDATE categorias
SET tipo_producto = '01',
    es_medicamento = TRUE
WHERE codigo = 'CAT-010';
```

---

### 5. INSERTAR NUEVAS CATEGORÍAS PARA PRODUCTOS DIVERSIFICADOS

```sql
INSERT INTO categorias (codigo, nombre, descripcion, nivel_jerarquia, tipo_producto, es_medicamento, aplica_receta, es_controlado, estado, created_by) VALUES

('INS-001', 'Material de Curación', 'Gasas, vendas, apósitos y material de curación', 1, '02', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('INS-002', 'Dispositivos Médicos', 'Jeringas, agujas, catéteres y otros dispositivos', 1, '02', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('INS-003', 'Productos de Higiene Hospitalaria', 'Alcohol, desinfectantes, antisépticos', 1, '02', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('INS-004', 'Equipos de Medición', 'Termómetros, tensiómetros, glucómetros', 1, '02', FALSE, FALSE, FALSE, '1', 'SYSTEM'),

('CUI-001', 'Cuidado del Bebé', 'Productos para el cuidado del bebé', 1, '03', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('CUI-002', 'Higiene Personal', 'Shampoos, jabones, cremas corporales', 1, '03', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('CUI-003', 'Cosméticos', 'Maquillaje, cremas faciales, perfumes', 1, '03', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('CUI-004', 'Protección Solar', 'Bloqueadores y protectores solares', 1, '03', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('CUI-005', 'Cuidado Bucal', 'Pastas dentales, enjuagues, hilos dentales', 1, '03', FALSE, FALSE, FALSE, '1', 'SYSTEM'),

('JUG-001', 'Juguetes para Bebés (0-12 meses)', 'Sonajeros, móviles, juguetes para bebés', 1, '04', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('JUG-002', 'Juguetes Didácticos', 'Juguetes educativos y de desarrollo', 1, '04', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('JUG-003', 'Peluches', 'Peluches y muñecos de tela', 1, '04', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('JUG-004', 'Libros Infantiles', 'Libros para bebés y niños', 1, '04', FALSE, FALSE, FALSE, '1', 'SYSTEM'),

('ROP-001', 'Ropa para Recién Nacidos', 'Ropa para bebés 0-3 meses', 1, '05', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('ROP-002', 'Ropa para Bebés', 'Ropa para bebés 3-24 meses', 1, '05', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('ROP-003', 'Accesorios para Bebés', 'Gorros, guantes, medias, baberos', 1, '05', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('ROP-004', 'Pañales y Cambio', 'Pañales, toallas húmedas, cambiadores', 1, '05', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('ROP-005', 'Cobijas y Mantas', 'Cobijas, mantas, sabanillas', 1, '05', FALSE, FALSE, FALSE, '1', 'SYSTEM'),

('ALI-001', 'Leches y Fórmulas', 'Leches maternizadas y fórmulas infantiles', 1, '06', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('ALI-002', 'Papillas y Alimentos', 'Papillas, compotas y alimentos para bebés', 1, '06', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('ALI-003', 'Cereales Infantiles', 'Cereales y avenas para bebés', 1, '06', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('ALI-004', 'Bebidas Saludables', 'Jugos, aguas, tés para niños', 1, '06', FALSE, FALSE, FALSE, '1', 'SYSTEM'),

('SUP-001', 'Vitaminas Infantiles', 'Vitaminas y minerales para niños', 1, '07', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('SUP-002', 'Probióticos', 'Probióticos y prebióticos', 1, '07', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('SUP-003', 'Suplementos Deportivos', 'Proteínas, aminoácidos, suplementos deportivos', 1, '07', FALSE, FALSE, FALSE, '1', 'SYSTEM');
```

---

### 6. INSERTAR PRODUCTOS DE EJEMPLO

```sql
INSERT INTO productos (codigo, codigo_barras, nombre_comercial, categoria_id, presentacion, fabricante, requiere_receta, es_controlado, lote_requerido, unidad_medida, precio_venta, estado, created_by) VALUES

('INS-001', '7750001000001', 'GASA ESTÉRIL 10x10cm x100', 11, 'Paquete x 100 unidades', 'Medical Supplies SAC', FALSE, FALSE, TRUE, 'PKT', 15.00, '1', 'SYSTEM'),
('INS-002', '7750001000002', 'JERINGA DESCARTABLE 5ml x100', 12, 'Caja x 100 unidades', 'MedEquip Peru', FALSE, FALSE, TRUE, 'CAJ', 80.00, '1', 'SYSTEM'),
('INS-003', '7750001000003', 'ALCOHOL GEL 500ml', 13, 'Frasco x 500ml', 'Antiseptic SAC', FALSE, FALSE, FALSE, 'UNI', 18.50, '1', 'SYSTEM'),
('INS-004', '7750001000004', 'TERMÓMETRO DIGITAL', 14, 'Unidad', 'MedTech Peru', FALSE, FALSE, FALSE, 'UNI', 35.00, '1', 'SYSTEM'),

('CUI-001', '7750002000001', 'PAÑALES HUGGIES TALLA M x36', 15, 'Paquete x 36 unidades', 'Kimberly-Clark', FALSE, FALSE, FALSE, 'PKT', 45.00, '1', 'SYSTEM'),
('CUI-002', '7750002000002', 'SHAMPOO JOHNSON''S BABY 400ml', 16, 'Frasco x 400ml', 'Johnson & Johnson', FALSE, FALSE, FALSE, 'UNI', 18.50, '1', 'SYSTEM'),
('CUI-003', '7750002000003', 'CREMA HUMECTANTE NIVEA 200ml', 16, 'Frasco x 200ml', 'Nivea', FALSE, FALSE, FALSE, 'UNI', 22.00, '1', 'SYSTEM'),
('CUI-004', '7750002000004', 'BLOQUEADOR SOLAR FPS 50+ 120ml', 18, 'Frasco x 120ml', 'Hawaiian Tropic', FALSE, FALSE, FALSE, 'UNI', 42.00, '1', 'SYSTEM'),

('JUG-001', '7750003000001', 'SONAJERO FISHER-PRICE', 20, 'Unidad', 'Mattel', FALSE, FALSE, FALSE, 'UNI', 35.00, '1', 'SYSTEM'),
('JUG-002', '7750003000002', 'CUBOS APILABLES x10', 21, 'Set x 10 piezas', 'Toys & Fun SAC', FALSE, FALSE, FALSE, 'SET', 28.00, '1', 'SYSTEM'),
('JUG-003', '7750003000003', 'PELUCHE OSO TEDDY 30cm', 22, 'Unidad', 'Toys & Bears SAC', FALSE, FALSE, FALSE, 'UNI', 45.00, '1', 'SYSTEM'),

('ROP-001', '7750004000001', 'BODY BEBÉ M/L TALLA 6-12M', 25, 'Unidad', 'Baby Clothes SAC', FALSE, FALSE, FALSE, 'UNI', 25.00, '1', 'SYSTEM'),
('ROP-002', '7750004000002', 'PIJAMA ENTERIZO TALLA 12-18M', 25, 'Unidad', 'Baby Fashion', FALSE, FALSE, FALSE, 'UNI', 38.00, '1', 'SYSTEM'),
('ROP-003', '7750004000003', 'PACK MEDIAS x6 PARES', 26, 'Pack x 6 pares', 'Baby Socks', FALSE, FALSE, FALSE, 'PKT', 15.00, '1', 'SYSTEM'),

('ALI-001', '7750005000001', 'LECHE NAN 1 OPTIPRO 800g', 28, 'Lata x 800g', 'Nestlé', FALSE, FALSE, TRUE, 'UNI', 68.00, '1', 'SYSTEM'),
('ALI-002', '7750005000002', 'PAPILLA GERBER MANZANA 113g', 29, 'Frasco x 113g', 'Gerber', FALSE, FALSE, TRUE, 'UNI', 3.50, '1', 'SYSTEM');


UPDATE productos SET talla = '6-12 meses', color = 'Celeste', material = 'Algodón 100%', genero = 'M'
WHERE codigo = 'ROP-001';

UPDATE productos SET talla = '12-18 meses', color = 'Rosado', material = 'Algodón/Poliéster', genero = 'F'
WHERE codigo = 'ROP-002';

UPDATE productos SET talla = '0-12 meses', color = 'Surtido', material = 'Algodón', genero = 'U'
WHERE codigo = 'ROP-003';

UPDATE productos SET edad_minima = 0, edad_maxima = 12, certificaciones = 'CE, ASTM F963', material = 'Plástico no tóxico', peso_neto = 0.150
WHERE codigo = 'JUG-001';

UPDATE productos SET edad_minima = 6, edad_maxima = 36, certificaciones = 'CE, EN71', material = 'Plástico ABS', peso_neto = 0.300
WHERE codigo = 'JUG-002';

UPDATE productos SET edad_minima = 0, edad_maxima = 999, certificaciones = 'CE', material = 'Peluche hipoalergénico', peso_neto = 0.200
WHERE codigo = 'JUG-003';


INSERT INTO producto_atributos (producto_id, nombre_atributo, valor_atributo, tipo_dato, es_filtrable, created_by) VALUES
(45, 'LAVABLE_MAQUINA', 'SI', 'BOOLEAN', TRUE, 'SYSTEM'),
(45, 'TIPO_CIERRE', 'Broches', 'STRING', TRUE, 'SYSTEM'),
(45, 'CUELLO', 'Redondo', 'STRING', TRUE, 'SYSTEM'),

(48, 'REQUIERE_PILAS', 'NO', 'BOOLEAN', TRUE, 'SYSTEM'),
(48, 'SONIDO', 'SI', 'BOOLEAN', TRUE, 'SYSTEM'),

(49, 'TEXTURA', 'Suave', 'STRING', FALSE, 'SYSTEM'),
(49, 'RELLENO', 'Fibra sintética', 'STRING', FALSE, 'SYSTEM'),

(52, 'ETAPA', '1 (0-6 meses)', 'STRING', TRUE, 'SYSTEM'),
(52, 'PESO_MINIMO', '3.5', 'NUMBER', FALSE, 'SYSTEM'),
(52, 'PESO_MAXIMO', '6.0', 'NUMBER', FALSE, 'SYSTEM');
```

---

### 7. CREAR VISTA PARA PRODUCTOS CON TIPO

```sql
CREATE OR REPLACE VIEW v_productos_con_tipo AS
SELECT
    p.*,
    c.tipo_producto,
    c.es_medicamento,
    CASE c.tipo_producto
        WHEN '01' THEN 'Medicamento'
        WHEN '02' THEN 'Insumo Médico'
        WHEN '03' THEN 'Cuidado Personal'
        WHEN '04' THEN 'Juguete'
        WHEN '05' THEN 'Ropa y Accesorios'
        WHEN '06' THEN 'Alimento y Bebida'
        WHEN '07' THEN 'Suplemento'
        ELSE 'Otro'
    END AS tipo_producto_nombre,
    c.nombre AS categoria_nombre,
    c.aplica_receta,
    c.es_controlado AS categoria_controlada
FROM productos p
INNER JOIN categorias c ON p.categoria_id = c.categoria_id;
```

---

### 8. CREAR FUNCIÓN PARA VALIDAR PRODUCTO SEGÚN TIPO

```sql
CREATE OR REPLACE FUNCTION fn_validar_producto_por_tipo(
    p_producto_id INTEGER
) RETURNS TABLE(
    es_valido BOOLEAN,
    errores TEXT[]
) AS $$
DECLARE
    v_tipo_producto VARCHAR(2);
    v_errores TEXT[] := '{}';
    v_es_valido BOOLEAN := TRUE;
BEGIN
    SELECT c.tipo_producto INTO v_tipo_producto
    FROM productos p
    INNER JOIN categorias c ON p.categoria_id = c.categoria_id
    WHERE p.producto_id = p_producto_id;

    IF v_tipo_producto = '01' THEN
        IF NOT EXISTS (
            SELECT 1 FROM productos
            WHERE producto_id = p_producto_id
            AND registro_sanitario IS NOT NULL
            AND principio_activo IS NOT NULL
        ) THEN
            v_errores := array_append(v_errores, 'Medicamento requiere registro sanitario y principio activo');
            v_es_valido := FALSE;
        END IF;
    END IF;

    IF v_tipo_producto IN ('02') THEN
        IF NOT EXISTS (
            SELECT 1 FROM productos
            WHERE producto_id = p_producto_id
            AND registro_sanitario IS NOT NULL
        ) THEN
            v_errores := array_append(v_errores, 'Insumo médico requiere registro sanitario');
            v_es_valido := FALSE;
        END IF;
    END IF;

    IF v_tipo_producto = '04' THEN
        IF NOT EXISTS (
            SELECT 1 FROM productos
            WHERE producto_id = p_producto_id
            AND edad_minima IS NOT NULL
        ) THEN
            v_errores := array_append(v_errores, 'Juguete requiere edad mínima recomendada');
            v_es_valido := FALSE;
        END IF;
    END IF;

    IF v_tipo_producto = '05' THEN
        IF NOT EXISTS (
            SELECT 1 FROM productos
            WHERE producto_id = p_producto_id
            AND talla IS NOT NULL
        ) THEN
            v_errores := array_append(v_errores, 'Ropa requiere talla');
            v_es_valido := FALSE;
        END IF;
    END IF;

    RETURN QUERY SELECT v_es_valido, v_errores;
END;
$$ LANGUAGE plpgsql;
```

---

### 9. DOCUMENTAR DICCIONARIO DE DATOS

```sql
COMMENT ON COLUMN categorias.tipo_producto IS '01=Medicamentos, 02=Insumos Médicos, 03=Cuidado Personal, 04=Juguetes, 05=Ropa y Accesorios, 06=Alimentos y Bebidas, 07=Suplementos, 99=Otros';

COMMENT ON COLUMN productos.talla IS 'Talla: RN (Recién nacido), 0-3m, 3-6m, 6-9m, 9-12m, 12-18m, 18-24m, 2T, 3T, 4T, XS, S, M, L, XL, XXL';

COMMENT ON COLUMN productos.genero IS 'M=Masculino, F=Femenino, U=Unisex, N=No aplica';

COMMENT ON COLUMN productos.edad_minima IS 'Edad mínima recomendada en meses (0=desde nacimiento)';

COMMENT ON COLUMN productos.edad_maxima IS 'Edad máxima recomendada en meses (999=sin límite superior)';

COMMENT ON COLUMN productos.certificaciones IS 'Certificaciones de seguridad separadas por comas (ej: CE, ASTM F963, EN71, ISO)';
```

---

## ✅ VERIFICACIÓN POST-IMPLEMENTACIÓN

```sql
SELECT
    c.tipo_producto,
    CASE c.tipo_producto
        WHEN '01' THEN 'Medicamentos'
        WHEN '02' THEN 'Insumos Médicos'
        WHEN '03' THEN 'Cuidado Personal'
        WHEN '04' THEN 'Juguetes'
        WHEN '05' THEN 'Ropa y Accesorios'
        WHEN '06' THEN 'Alimentos y Bebidas'
        WHEN '07' THEN 'Suplementos'
        ELSE 'Otros'
    END AS tipo_nombre,
    COUNT(DISTINCT c.categoria_id) AS total_categorias,
    COUNT(DISTINCT p.producto_id) AS total_productos,
    SUM(CASE WHEN p.registro_sanitario IS NOT NULL THEN 1 ELSE 0 END) AS con_registro_sanitario,
    SUM(CASE WHEN p.lote_requerido THEN 1 ELSE 0 END) AS requiere_lote,
    SUM(CASE WHEN p.talla IS NOT NULL THEN 1 ELSE 0 END) AS con_talla,
    SUM(CASE WHEN p.edad_minima IS NOT NULL THEN 1 ELSE 0 END) AS con_edad_recomendada
FROM categorias c
LEFT JOIN productos p ON c.categoria_id = p.categoria_id
GROUP BY c.tipo_producto
ORDER BY c.tipo_producto;


SELECT * FROM v_productos_con_tipo
WHERE tipo_producto NOT IN ('01')
ORDER BY tipo_producto, nombre_comercial;


SELECT * FROM fn_validar_producto_por_tipo(45);
```

---

## 📋 CHECKLIST DE IMPLEMENTACIÓN

- [ ] Ejecutar ALTER TABLE para categorias (tipo_producto)
- [ ] Ejecutar ALTER TABLE para productos (nuevos campos)
- [ ] Crear tabla producto_atributos
- [ ] Actualizar categorías existentes
- [ ] Insertar nuevas categorías
- [ ] Insertar productos de ejemplo
- [ ] Crear vista v_productos_con_tipo
- [ ] Crear función de validación
- [ ] Agregar comentarios de documentación
- [ ] Ejecutar queries de verificación
- [ ] Actualizar documentación técnica
- [ ] Actualizar casos de uso en aplicación
- [ ] Actualizar validaciones en capa de negocio

---

## 🎯 IMPACTO

### Cambios Retrocompatibles:
- ✅ Todas las tablas y datos existentes se mantienen
- ✅ Campos nuevos son opcionales (NULL)
- ✅ No rompe funcionalidad actual
- ✅ Medicamentos e insumos médicos funcionan igual

### Nuevas Capacidades:
- ✅ Soporte completo para juguetes con edad recomendada
- ✅ Soporte completo para ropa con tallas y colores
- ✅ Atributos dinámicos para cualquier producto
- ✅ Validaciones específicas por tipo
- ✅ Mejor categorización y filtros

---

**Responsable:** Equipo de Desarrollo
**Prioridad:** 🟡 MEDIA (Sprint 1 post-MVP)
**Tiempo Estimado:** 4-6 horas
**Testing Requerido:** ✅ SÍ

