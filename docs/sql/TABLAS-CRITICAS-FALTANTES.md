# TABLAS CRÍTICAS FALTANTES - PHARMA-SUITE
## Para Implementación Inmediata (Sprint 0)
## Fecha: 2026-02-09

---

## 🔴 PRIORIDAD CRÍTICA - IMPLEMENTAR ANTES DE PRODUCCIÓN

---

## 1. CATÁLOGOS MAESTROS (OBLIGATORIO)

### 1.1 TABLA: ubigeos

```sql
CREATE SEQUENCE seq_ubigeos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE ubigeos (
    ubigeo_id INTEGER NOT NULL DEFAULT nextval('seq_ubigeos_id'),
    codigo VARCHAR(6) NOT NULL UNIQUE,
    departamento VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    codigo_departamento VARCHAR(2) NOT NULL,
    codigo_provincia VARCHAR(4) NOT NULL,
    codigo_distrito VARCHAR(6) NOT NULL,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    CONSTRAINT pk_ubigeos PRIMARY KEY (ubigeo_id),
    CONSTRAINT chk_ubigeo_estado CHECK (estado IN ('1', '0'))
);

CREATE INDEX idx_ubigeo_codigo ON ubigeos(codigo);
CREATE INDEX idx_ubigeo_departamento ON ubigeos(departamento);
CREATE INDEX idx_ubigeo_provincia ON ubigeos(provincia);
CREATE INDEX idx_ubigeo_distrito ON ubigeos(distrito);
CREATE INDEX idx_ubigeo_activos ON ubigeos(estado, departamento, provincia);
```

**Justificación:** Base para validación de direcciones y reportes geográficos.

---

### 1.2 TABLA: tipos_documento_identidad

```sql
CREATE SEQUENCE seq_tipos_documento_id START WITH 1 INCREMENT BY 1;

CREATE TABLE tipos_documento_identidad (
    tipo_documento_id INTEGER NOT NULL DEFAULT nextval('seq_tipos_documento_id'),
    codigo VARCHAR(1) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(200),
    longitud_minima INTEGER NOT NULL,
    longitud_maxima INTEGER NOT NULL,
    permite_validacion_sunat BOOLEAN DEFAULT FALSE,
    permite_validacion_reniec BOOLEAN DEFAULT FALSE,
    es_persona_natural BOOLEAN DEFAULT TRUE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_tipos_documento PRIMARY KEY (tipo_documento_id),
    CONSTRAINT chk_tipo_doc_estado CHECK (estado IN ('1', '0'))
);

CREATE INDEX idx_tipo_doc_codigo ON tipos_documento_identidad(codigo);

INSERT INTO tipos_documento_identidad (codigo, nombre, descripcion, longitud_minima, longitud_maxima, permite_validacion_reniec, es_persona_natural, estado, created_by) VALUES
('0', 'OTROS', 'Otros tipos de documentos', 1, 20, FALSE, TRUE, '1', 'SYSTEM'),
('1', 'DNI', 'Documento Nacional de Identidad', 8, 8, TRUE, TRUE, '1', 'SYSTEM'),
('4', 'CARNET DE EXTRANJERÍA', 'Carnet de Extranjería', 9, 12, FALSE, TRUE, '1', 'SYSTEM'),
('6', 'RUC', 'Registro Único de Contribuyentes', 11, 11, TRUE, FALSE, '1', 'SYSTEM'),
('7', 'PASAPORTE', 'Pasaporte', 8, 12, FALSE, TRUE, '1', 'SYSTEM'),
('A', 'CED. DIPLOMÁTICA DE IDENTIDAD', 'Cédula Diplomática de Identidad', 8, 15, FALSE, TRUE, '1', 'SYSTEM');
```

**Justificación:** Catálogo SUNAT obligatorio para validaciones.

---

### 1.3 TABLA: tipos_comprobante

```sql
CREATE SEQUENCE seq_tipos_comprobante_id START WITH 1 INCREMENT BY 1;

CREATE TABLE tipos_comprobante (
    tipo_comprobante_id INTEGER NOT NULL DEFAULT nextval('seq_tipos_comprobante_id'),
    codigo VARCHAR(3) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(200),
    es_electronico BOOLEAN DEFAULT TRUE,
    requiere_ruc BOOLEAN DEFAULT FALSE,
    permite_igv BOOLEAN DEFAULT TRUE,
    afecta_stock BOOLEAN DEFAULT TRUE,
    serie_formato VARCHAR(10),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_tipos_comprobante PRIMARY KEY (tipo_comprobante_id),
    CONSTRAINT chk_tipo_comp_estado CHECK (estado IN ('1', '0'))
);

CREATE INDEX idx_tipo_comp_codigo ON tipos_comprobante(codigo);

INSERT INTO tipos_comprobante (codigo, nombre, descripcion, es_electronico, requiere_ruc, serie_formato, estado, created_by) VALUES
('000', 'OTROS', 'Otros tipos de comprobante', FALSE, FALSE, NULL, '1', 'SYSTEM'),
('001', 'FACTURA', 'Factura Electrónica', TRUE, TRUE, 'FNNN', '1', 'SYSTEM'),
('003', 'BOLETA DE VENTA', 'Boleta de Venta Electrónica', TRUE, FALSE, 'BNNN', '1', 'SYSTEM'),
('007', 'NOTA DE CRÉDITO', 'Nota de Crédito Electrónica', TRUE, FALSE, 'FCNN', '1', 'SYSTEM'),
('008', 'NOTA DE DÉBITO', 'Nota de Débito Electrónica', TRUE, FALSE, 'FDNN', '1', 'SYSTEM'),
('009', 'GUÍA DE REMISIÓN', 'Guía de Remisión Electrónica', TRUE, FALSE, 'TNNN', '1', 'SYSTEM'),
('999', 'TICKET', 'Ticket de Venta (No electrónico)', FALSE, FALSE, NULL, '1', 'SYSTEM');
```

**Justificación:** Catálogo SUNAT obligatorio para facturación electrónica.

---

### 1.4 TABLA: monedas

```sql
CREATE SEQUENCE seq_monedas_id START WITH 1 INCREMENT BY 1;

CREATE TABLE monedas (
    moneda_id INTEGER NOT NULL DEFAULT nextval('seq_monedas_id'),
    codigo VARCHAR(3) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    simbolo VARCHAR(10) NOT NULL,
    pais VARCHAR(100),
    codigo_numerico VARCHAR(3),
    decimales SMALLINT DEFAULT 2,
    es_moneda_base BOOLEAN DEFAULT FALSE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_monedas PRIMARY KEY (moneda_id),
    CONSTRAINT chk_moneda_estado CHECK (estado IN ('1', '0'))
);

CREATE INDEX idx_moneda_codigo ON monedas(codigo);

INSERT INTO monedas (codigo, nombre, simbolo, pais, codigo_numerico, decimales, es_moneda_base, estado, created_by) VALUES
('PEN', 'Sol Peruano', 'S/', 'Perú', '604', 2, TRUE, '1', 'SYSTEM'),
('USD', 'Dólar Americano', '$', 'Estados Unidos', '840', 2, FALSE, '1', 'SYSTEM'),
('EUR', 'Euro', '€', 'Unión Europea', '978', 2, FALSE, '1', 'SYSTEM');
```

**Justificación:** Soporte multi-moneda con validaciones.

---

### 1.5 TABLA: medios_pago

```sql
CREATE SEQUENCE seq_medios_pago_id START WITH 1 INCREMENT BY 1;

CREATE TABLE medios_pago (
    medio_pago_id INTEGER NOT NULL DEFAULT nextval('seq_medios_pago_id'),
    codigo VARCHAR(2) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(200),
    requiere_operacion BOOLEAN DEFAULT FALSE,
    requiere_autorizacion BOOLEAN DEFAULT FALSE,
    aplica_comision BOOLEAN DEFAULT FALSE,
    porcentaje_comision DECIMAL(5, 2),
    dias_acreditacion INTEGER DEFAULT 0,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_medios_pago PRIMARY KEY (medio_pago_id),
    CONSTRAINT chk_medio_pago_estado CHECK (estado IN ('1', '0'))
);

CREATE INDEX idx_medio_pago_codigo ON medios_pago(codigo);

INSERT INTO medios_pago (codigo, nombre, descripcion, requiere_operacion, requiere_autorizacion, aplica_comision, porcentaje_comision, dias_acreditacion, estado, created_by) VALUES
('01', 'EFECTIVO', 'Pago en efectivo', FALSE, FALSE, FALSE, 0, 0, '1', 'SYSTEM'),
('02', 'TARJETA DE DÉBITO', 'Tarjeta de débito', TRUE, TRUE, TRUE, 1.5, 1, '1', 'SYSTEM'),
('03', 'TARJETA DE CRÉDITO', 'Tarjeta de crédito', TRUE, TRUE, TRUE, 3.0, 2, '1', 'SYSTEM'),
('04', 'TRANSFERENCIA BANCARIA', 'Transferencia bancaria', TRUE, FALSE, FALSE, 0, 1, '1', 'SYSTEM'),
('05', 'YAPE', 'Billetera digital Yape', TRUE, FALSE, TRUE, 0.5, 0, '1', 'SYSTEM'),
('06', 'PLIN', 'Billetera digital Plin', TRUE, FALSE, TRUE, 0.5, 0, '1', 'SYSTEM'),
('07', 'TUNKI', 'Billetera digital Tunki', TRUE, FALSE, TRUE, 0.5, 0, '1', 'SYSTEM'),
('08', 'DEPÓSITO BANCARIO', 'Depósito en banco', TRUE, FALSE, FALSE, 0, 1, '1', 'SYSTEM'),
('09', 'CRÉDITO', 'Crédito a clientes', FALSE, TRUE, FALSE, 0, 30, '1', 'SYSTEM');
```

**Justificación:** Catálogo para configuración de medios de pago.

---

## 2. REGULATORIO - DIGEMID (OBLIGATORIO)

### 2.1 TABLA: libro_estupefacientes

```sql
CREATE SEQUENCE seq_libro_estupefacientes_id START WITH 1 INCREMENT BY 1;

CREATE TABLE libro_estupefacientes (
    registro_id INTEGER NOT NULL DEFAULT nextval('seq_libro_estupefacientes_id'),
    sucursal_id INTEGER NOT NULL,
    fecha_operacion DATE NOT NULL,
    hora_operacion TIME NOT NULL,
    tipo_operacion VARCHAR(1) NOT NULL,
    tipo_documento VARCHAR(20) NOT NULL,
    numero_documento VARCHAR(50) NOT NULL,
    producto_id INTEGER NOT NULL,
    numero_lote VARCHAR(50) NOT NULL,
    fecha_vencimiento DATE NOT NULL,
    tipo_movimiento VARCHAR(1) NOT NULL,
    cantidad INTEGER NOT NULL,
    stock_anterior INTEGER NOT NULL,
    stock_actual INTEGER NOT NULL,
    proveedor_cliente VARCHAR(200),
    tipo_doc_proveedor_cliente VARCHAR(1),
    numero_doc_proveedor_cliente VARCHAR(20),
    receta_id INTEGER,
    prescriptor VARCHAR(200),
    cmp_prescriptor VARCHAR(20),
    usuario_registro_id INTEGER NOT NULL,
    farmaceutico_responsable_id INTEGER NOT NULL,
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_libro_estupefacientes PRIMARY KEY (registro_id),
    CONSTRAINT fk_libro_estup_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_libro_estup_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_libro_estup_receta FOREIGN KEY (receta_id) REFERENCES recetas_medicas(receta_id),
    CONSTRAINT fk_libro_estup_usuario FOREIGN KEY (usuario_registro_id) REFERENCES users(user_id),
    CONSTRAINT fk_libro_estup_farmaceutico FOREIGN KEY (farmaceutico_responsable_id) REFERENCES empleados(empleado_id),
    CONSTRAINT chk_libro_estup_tipo_op CHECK (tipo_operacion IN ('I', 'E')),
    CONSTRAINT chk_libro_estup_tipo_mov CHECK (tipo_movimiento IN ('C', 'V', 'A', 'M', 'D')),
    CONSTRAINT chk_libro_estup_stock CHECK (stock_actual >= 0)
);

CREATE INDEX idx_libro_estup_fecha ON libro_estupefacientes(fecha_operacion DESC);
CREATE INDEX idx_libro_estup_sucursal ON libro_estupefacientes(sucursal_id);
CREATE INDEX idx_libro_estup_producto ON libro_estupefacientes(producto_id);
CREATE INDEX idx_libro_estup_documento ON libro_estupefacientes(tipo_documento, numero_documento);
CREATE INDEX idx_libro_estup_receta ON libro_estupefacientes(receta_id);
CREATE INDEX idx_libro_estup_lote ON libro_estupefacientes(numero_lote);
```

**Justificación:** OBLIGATORIO por ley D.S. 023-2001-SA para control de sustancias controladas.

---

### 2.2 TABLA: eventos_adversos

```sql
CREATE SEQUENCE seq_eventos_adversos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE eventos_adversos (
    evento_id INTEGER NOT NULL DEFAULT nextval('seq_eventos_adversos_id'),
    codigo_evento VARCHAR(50) NOT NULL UNIQUE,
    fecha_deteccion TIMESTAMP NOT NULL,
    sucursal_id INTEGER NOT NULL,
    cliente_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    lote_id INTEGER NOT NULL,
    venta_id INTEGER,
    tipo_evento VARCHAR(2) NOT NULL,
    gravedad VARCHAR(1) NOT NULL,
    descripcion_evento VARCHAR(2000) NOT NULL,
    sintomas_presentados VARCHAR(2000),
    fecha_inicio_sintomas TIMESTAMP,
    fecha_fin_sintomas TIMESTAMP,
    requirio_hospitalizacion BOOLEAN DEFAULT FALSE,
    desenlace VARCHAR(1) NOT NULL,
    farmaceutico_reporta_id INTEGER NOT NULL,
    medico_tratante VARCHAR(200),
    establecimiento_salud VARCHAR(200),
    acciones_tomadas VARCHAR(2000),
    fecha_notificacion_digemid DATE,
    numero_notificacion_digemid VARCHAR(50),
    estado_reporte VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(2000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_eventos_adversos PRIMARY KEY (evento_id),
    CONSTRAINT fk_evento_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_evento_cliente FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    CONSTRAINT fk_evento_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_evento_lote FOREIGN KEY (lote_id) REFERENCES lotes(lote_id),
    CONSTRAINT fk_evento_venta FOREIGN KEY (venta_id) REFERENCES ventas(venta_id),
    CONSTRAINT fk_evento_farmaceutico FOREIGN KEY (farmaceutico_reporta_id) REFERENCES empleados(empleado_id),
    CONSTRAINT chk_evento_tipo CHECK (tipo_evento IN ('01', '02', '03', '04', '05')),
    CONSTRAINT chk_evento_gravedad CHECK (gravedad IN ('L', 'M', 'G')),
    CONSTRAINT chk_evento_desenlace CHECK (desenlace IN ('R', 'H', 'D', 'S')),
    CONSTRAINT chk_evento_estado CHECK (estado_reporte IN ('1', '2', '3', '9'))
);

CREATE INDEX idx_evento_fecha ON eventos_adversos(fecha_deteccion DESC);
CREATE INDEX idx_evento_sucursal ON eventos_adversos(sucursal_id);
CREATE INDEX idx_evento_cliente ON eventos_adversos(cliente_id);
CREATE INDEX idx_evento_producto ON eventos_adversos(producto_id);
CREATE INDEX idx_evento_lote ON eventos_adversos(lote_id);
CREATE INDEX idx_evento_gravedad ON eventos_adversos(gravedad, estado_reporte);
CREATE INDEX idx_evento_pendientes ON eventos_adversos(estado_reporte, fecha_deteccion);
```

**Justificación:** OBLIGATORIO reportar a DIGEMID eventos adversos medicamentosos.

---

## 3. OPERACIONES CRÍTICAS

### 3.1 TABLA: devolucion_cliente

```sql
CREATE SEQUENCE seq_devolucion_cliente_id START WITH 1 INCREMENT BY 1;

CREATE TABLE devolucion_cliente (
    devolucion_id INTEGER NOT NULL DEFAULT nextval('seq_devolucion_cliente_id'),
    numero_devolucion VARCHAR(50) NOT NULL UNIQUE,
    fecha_devolucion TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    venta_id INTEGER NOT NULL,
    cliente_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    motivo_devolucion VARCHAR(2) NOT NULL,
    descripcion_motivo VARCHAR(1000) NOT NULL,
    tipo_devolucion VARCHAR(1) NOT NULL,
    condicion_producto VARCHAR(1) NOT NULL,
    monto_total DECIMAL(12, 2) NOT NULL,
    forma_reembolso VARCHAR(1) NOT NULL,
    nota_credito_id INTEGER,
    usuario_autoriza_id INTEGER NOT NULL,
    farmaceutico_valida_id INTEGER,
    fecha_autorizacion TIMESTAMP,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_devolucion_cliente PRIMARY KEY (devolucion_id),
    CONSTRAINT fk_devol_venta FOREIGN KEY (venta_id) REFERENCES ventas(venta_id),
    CONSTRAINT fk_devol_cliente FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    CONSTRAINT fk_devol_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_devol_nota_credito FOREIGN KEY (nota_credito_id) REFERENCES notas_credito(nota_credito_id),
    CONSTRAINT fk_devol_autoriza FOREIGN KEY (usuario_autoriza_id) REFERENCES users(user_id),
    CONSTRAINT fk_devol_farmaceutico FOREIGN KEY (farmaceutico_valida_id) REFERENCES empleados(empleado_id),
    CONSTRAINT chk_devol_motivo CHECK (motivo_devolucion IN ('01', '02', '03', '04', '05', '06')),
    CONSTRAINT chk_devol_tipo CHECK (tipo_devolucion IN ('T', 'P')),
    CONSTRAINT chk_devol_condicion CHECK (condicion_producto IN ('B', 'D', 'V')),
    CONSTRAINT chk_devol_forma CHECK (forma_reembolso IN ('E', 'N', 'C')),
    CONSTRAINT chk_devol_estado CHECK (estado IN ('1', '2', '3', '9'))
);

CREATE INDEX idx_devol_numero ON devolucion_cliente(numero_devolucion);
CREATE INDEX idx_devol_fecha ON devolucion_cliente(fecha_devolucion DESC);
CREATE INDEX idx_devol_venta ON devolucion_cliente(venta_id);
CREATE INDEX idx_devol_cliente ON devolucion_cliente(cliente_id);
CREATE INDEX idx_devol_sucursal ON devolucion_cliente(sucursal_id);
CREATE INDEX idx_devol_estado ON devolucion_cliente(estado);
```

**Justificación:** Control de devoluciones es proceso frecuente y crítico.

---

### 3.2 TABLA: devolucion_detalle

```sql
CREATE SEQUENCE seq_devolucion_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE devolucion_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_devolucion_detalle_id'),
    devolucion_id INTEGER NOT NULL,
    venta_detalle_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    lote_id INTEGER NOT NULL,
    cantidad_devuelta INTEGER NOT NULL,
    precio_unitario DECIMAL(12, 4) NOT NULL,
    subtotal DECIMAL(12, 2) NOT NULL,
    igv DECIMAL(12, 2) NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    retorna_stock BOOLEAN DEFAULT FALSE,
    motivo_no_retorna VARCHAR(500),
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_devolucion_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_devol_det_devolucion FOREIGN KEY (devolucion_id) REFERENCES devolucion_cliente(devolucion_id),
    CONSTRAINT fk_devol_det_venta_det FOREIGN KEY (venta_detalle_id) REFERENCES venta_detalle(detalle_id),
    CONSTRAINT fk_devol_det_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_devol_det_lote FOREIGN KEY (lote_id) REFERENCES lotes(lote_id),
    CONSTRAINT chk_devol_det_cantidad CHECK (cantidad_devuelta > 0)
);

CREATE INDEX idx_devol_det_devolucion ON devolucion_detalle(devolucion_id);
CREATE INDEX idx_devol_det_producto ON devolucion_detalle(producto_id);
CREATE INDEX idx_devol_det_lote ON devolucion_detalle(lote_id);
```

**Justificación:** Detalle de productos devueltos con control de retorno a stock.

---

### 3.3 TABLA: control_temperatura

```sql
CREATE SEQUENCE seq_control_temperatura_id START WITH 1 INCREMENT BY 1;

CREATE TABLE control_temperatura (
    control_id INTEGER NOT NULL DEFAULT nextval('seq_control_temperatura_id'),
    sucursal_id INTEGER NOT NULL,
    ubicacion_id INTEGER NOT NULL,
    fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    temperatura_registrada DECIMAL(5, 2) NOT NULL,
    humedad_registrada DECIMAL(5, 2),
    temperatura_minima_permitida DECIMAL(5, 2) NOT NULL,
    temperatura_maxima_permitida DECIMAL(5, 2) NOT NULL,
    esta_fuera_rango BOOLEAN DEFAULT FALSE,
    tiempo_fuera_rango INTEGER,
    tipo_registro VARCHAR(1) NOT NULL,
    dispositivo_registro VARCHAR(100),
    usuario_registro_id INTEGER,
    alerta_generada BOOLEAN DEFAULT FALSE,
    accion_correctiva VARCHAR(1000),
    responsable_accion_id INTEGER,
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_control_temperatura PRIMARY KEY (control_id),
    CONSTRAINT fk_control_temp_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_control_temp_ubicacion FOREIGN KEY (ubicacion_id) REFERENCES ubicaciones_almacen(ubicacion_id),
    CONSTRAINT fk_control_temp_usuario FOREIGN KEY (usuario_registro_id) REFERENCES users(user_id),
    CONSTRAINT fk_control_temp_responsable FOREIGN KEY (responsable_accion_id) REFERENCES users(user_id),
    CONSTRAINT chk_control_temp_tipo CHECK (tipo_registro IN ('A', 'M'))
);

CREATE INDEX idx_control_temp_fecha ON control_temperatura(fecha_hora DESC);
CREATE INDEX idx_control_temp_sucursal ON control_temperatura(sucursal_id);
CREATE INDEX idx_control_temp_ubicacion ON control_temperatura(ubicacion_id);
CREATE INDEX idx_control_temp_fuera_rango ON control_temperatura(esta_fuera_rango, fecha_hora);
CREATE INDEX idx_control_temp_alertas ON control_temperatura(alerta_generada, esta_fuera_rango);
```

**Justificación:** Control de cadena de frío obligatorio para productos refrigerados.

---

## 4. DICCIONARIOS DE CÓDIGOS

### Tipo Operación (libro_estupefacientes):
- **I** - Ingreso
- **E** - Egreso

### Tipo Movimiento (libro_estupefacientes):
- **C** - Compra
- **V** - Venta
- **A** - Ajuste
- **M** - Merma
- **D** - Devolución

### Tipo Evento Adverso:
- **01** - Reacción alérgica
- **02** - Interacción medicamentosa
- **03** - Error de medicación
- **04** - Efecto adverso inesperado
- **05** - Intoxicación

### Gravedad Evento:
- **L** - Leve
- **M** - Moderado
- **G** - Grave

### Desenlace:
- **R** - Recuperado
- **H** - Hospitalizado
- **D** - Discapacidad
- **S** - Secuelas

### Motivo Devolución:
- **01** - Producto defectuoso
- **02** - Producto vencido
- **03** - Error en dispensación
- **04** - Reacción adversa
- **05** - Cambio de prescripción
- **06** - Cliente insatisfecho

### Tipo Devolución:
- **T** - Total
- **P** - Parcial

### Condición Producto:
- **B** - Buen estado
- **D** - Deteriorado
- **V** - Vencido

### Forma Reembolso:
- **E** - Efectivo
- **N** - Nota de crédito
- **C** - Cambio de producto

### Tipo Registro Temperatura:
- **A** - Automático (sensor)
- **M** - Manual

---

## 📋 CHECKLIST DE IMPLEMENTACIÓN

### Antes de Producción:
- [ ] Crear todas las tablas de catálogos maestros
- [ ] Cargar datos iniciales en catálogos
- [ ] Implementar libro_estupefacientes
- [ ] Implementar eventos_adversos
- [ ] Implementar devolucion_cliente y detalle
- [ ] Implementar control_temperatura
- [ ] Actualizar FKs en tablas existentes para usar catálogos
- [ ] Crear vistas para consultas frecuentes
- [ ] Crear triggers para control_temperatura automático
- [ ] Crear procedimientos para reportes DIGEMID
- [ ] Documentar procesos operativos

### Testing Obligatorio:
- [ ] Prueba de registro en libro_estupefacientes
- [ ] Prueba de reporte de evento adverso
- [ ] Prueba de devolución de cliente con NC
- [ ] Prueba de alertas de temperatura
- [ ] Prueba de validación con catálogos
- [ ] Prueba de trazabilidad completa
- [ ] Prueba de reportes regulatorios

---

## 🎯 IMPACTO DE NO IMPLEMENTAR

### Libro de Estupefacientes:
- ❌ **Multas DIGEMID** hasta 50 UIT
- ❌ **Suspensión temporal** de licencia
- ❌ **Responsabilidad penal** del Director Técnico
- ❌ **Cierre del establecimiento** en casos graves

### Eventos Adversos:
- ❌ **Multas DIGEMID** por no reportar
- ❌ **Responsabilidad civil** ante demandas
- ❌ **Pérdida de certificaciones** de calidad

### Control de Temperatura:
- ❌ **Pérdida de productos** por rotura de cadena de frío
- ❌ **Responsabilidad legal** por distribución de productos deteriorados
- ❌ **Pérdida económica** significativa

### Devoluciones:
- ❌ **Pérdida de trazabilidad** de productos
- ❌ **Problemas contables** y financieros
- ❌ **Insatisfacción del cliente**

---

**CONCLUSIÓN:** Estas tablas son **OBLIGATORIAS** antes de ir a producción por razones legales y operativas críticas.

**Responsable de Implementación:** Equipo de Desarrollo  
**Fecha Límite:** Antes del Sprint 0  
**Prioridad:** 🔴 CRÍTICA

