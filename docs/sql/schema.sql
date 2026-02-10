CREATE SEQUENCE seq_users_id START WITH 1 INCREMENT BY 1;

CREATE TABLE users (
    user_id INTEGER NOT NULL DEFAULT nextval('seq_users_id'),
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellido_paterno VARCHAR(50) NOT NULL,
    apellido_materno VARCHAR(50),
    tipo_documento VARCHAR(1) NOT NULL,
    numero_documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    fecha_nacimiento DATE,
    sexo SMALLINT,
    direccion VARCHAR(500),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    email_verificado BOOLEAN DEFAULT FALSE,
    intentos_fallidos SMALLINT DEFAULT 0,
    fecha_ultimo_acceso TIMESTAMP,
    fecha_expiracion_pwd DATE,
    requiere_cambio_pwd BOOLEAN DEFAULT FALSE,
    token_recuperacion VARCHAR(255),
    token_expiracion TIMESTAMP,
    foto_perfil_url VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_users PRIMARY KEY (user_id),
    CONSTRAINT chk_user_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_user_tipo_doc CHECK (tipo_documento IN ('1', '4', '6', '7')),
    CONSTRAINT chk_user_sexo CHECK (sexo IN (1, 2))
);

CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_documento ON users(tipo_documento, numero_documento);
CREATE INDEX idx_users_estado ON users(estado);
CREATE INDEX idx_users_created_at ON users(created_at);
CREATE INDEX idx_users_login ON users(username, estado, email_verificado);

CREATE SEQUENCE seq_roles_id START WITH 1 INCREMENT BY 1;

CREATE TABLE roles (
    role_id INTEGER NOT NULL DEFAULT nextval('seq_roles_id'),
    codigo VARCHAR(50) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(500),
    nivel_jerarquia SMALLINT NOT NULL,
    role_padre_id INTEGER,
    es_sistema BOOLEAN DEFAULT FALSE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_roles PRIMARY KEY (role_id),
    CONSTRAINT fk_role_padre FOREIGN KEY (role_padre_id) REFERENCES roles(role_id),
    CONSTRAINT chk_role_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_role_jerarquia CHECK (nivel_jerarquia BETWEEN 1 AND 10)
);

CREATE INDEX idx_roles_codigo ON roles(codigo);
CREATE INDEX idx_roles_estado ON roles(estado);
CREATE INDEX idx_roles_padre ON roles(role_padre_id);
CREATE INDEX idx_roles_jerarquia ON roles(nivel_jerarquia);

CREATE SEQUENCE seq_user_role_id START WITH 1 INCREMENT BY 1;

CREATE TABLE user_role (
    user_role_id INTEGER NOT NULL DEFAULT nextval('seq_user_role_id'),
    user_id INTEGER NOT NULL,
    role_id INTEGER NOT NULL,
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_vigencia_desde DATE NOT NULL,
    fecha_vigencia_hasta DATE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    asignado_por VARCHAR(12) NOT NULL,
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_user_role PRIMARY KEY (user_role_id),
    CONSTRAINT fk_user_role_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_user_role_role FOREIGN KEY (role_id) REFERENCES roles(role_id),
    CONSTRAINT uq_user_role UNIQUE (user_id, role_id),
    CONSTRAINT chk_user_role_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_user_role_fechas CHECK (fecha_vigencia_hasta IS NULL OR fecha_vigencia_hasta >= fecha_vigencia_desde)
);

CREATE INDEX idx_user_role_user ON user_role(user_id);
CREATE INDEX idx_user_role_role ON user_role(role_id);
CREATE INDEX idx_user_role_estado ON user_role(estado);
CREATE INDEX idx_user_role_vigencia ON user_role(fecha_vigencia_desde, fecha_vigencia_hasta);
CREATE INDEX idx_user_role_activo ON user_role(user_id, estado, fecha_vigencia_desde, fecha_vigencia_hasta);

CREATE SEQUENCE seq_permisos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE permisos (
    permiso_id INTEGER NOT NULL DEFAULT nextval('seq_permisos_id'),
    codigo VARCHAR(100) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(500),
    modulo VARCHAR(50) NOT NULL,
    recurso VARCHAR(100) NOT NULL,
    accion VARCHAR(50) NOT NULL,
    es_sistema BOOLEAN DEFAULT TRUE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_permisos PRIMARY KEY (permiso_id),
    CONSTRAINT chk_permiso_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_permiso_accion CHECK (accion IN ('CREAR', 'LEER', 'ACTUALIZAR', 'ELIMINAR', 'EJECUTAR', 'APROBAR', 'ANULAR', 'IMPRIMIR', 'EXPORTAR'))
);

CREATE INDEX idx_permisos_codigo ON permisos(codigo);
CREATE INDEX idx_permisos_modulo ON permisos(modulo);
CREATE INDEX idx_permisos_recurso ON permisos(recurso, accion);
CREATE INDEX idx_permisos_estado ON permisos(estado);
CREATE INDEX idx_permisos_modulo_estado ON permisos(modulo, estado);

CREATE SEQUENCE seq_role_permiso_id START WITH 1 INCREMENT BY 1;

CREATE TABLE role_permiso (
    role_permiso_id INTEGER NOT NULL DEFAULT nextval('seq_role_permiso_id'),
    role_id INTEGER NOT NULL,
    permiso_id INTEGER NOT NULL,
    es_concedido BOOLEAN DEFAULT TRUE,
    observaciones VARCHAR(500),
    asignado_por VARCHAR(12) NOT NULL,
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_role_permiso PRIMARY KEY (role_permiso_id),
    CONSTRAINT fk_role_permiso_role FOREIGN KEY (role_id) REFERENCES roles(role_id),
    CONSTRAINT fk_role_permiso_permiso FOREIGN KEY (permiso_id) REFERENCES permisos(permiso_id),
    CONSTRAINT uq_role_permiso UNIQUE (role_id, permiso_id)
);

CREATE INDEX idx_role_permiso_role ON role_permiso(role_id);
CREATE INDEX idx_role_permiso_permiso ON role_permiso(permiso_id);
CREATE INDEX idx_role_permiso_concedido ON role_permiso(es_concedido);

CREATE SEQUENCE seq_sucursales_id START WITH 1 INCREMENT BY 1;

CREATE TABLE sucursales (
    sucursal_id INTEGER NOT NULL DEFAULT nextval('seq_sucursales_id'),
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(200) NOT NULL,
    nombre_comercial VARCHAR(200),
    tipo_establecimiento VARCHAR(50) NOT NULL,
    ruc VARCHAR(11) NOT NULL,
    direccion VARCHAR(500) NOT NULL,
    referencia VARCHAR(500),
    departamento VARCHAR(50) NOT NULL,
    provincia VARCHAR(50) NOT NULL,
    distrito VARCHAR(50) NOT NULL,
    ubigeo VARCHAR(6) NOT NULL,
    telefono_principal VARCHAR(20),
    telefono_secundario VARCHAR(20),
    email VARCHAR(100),
    director_tecnico VARCHAR(200),
    colegiatura_director VARCHAR(20),
    licencia_funcionamiento VARCHAR(50),
    fecha_licencia DATE,
    fecha_vencimiento_lic DATE,
    horario_atencion VARCHAR(200),
    es_principal BOOLEAN DEFAULT FALSE,
    es_almacen BOOLEAN DEFAULT FALSE,
    latitud DECIMAL(10, 7),
    longitud DECIMAL(10, 7),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    fecha_apertura DATE NOT NULL,
    fecha_cierre DATE,
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_sucursales PRIMARY KEY (sucursal_id),
    CONSTRAINT chk_sucursal_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_sucursal_tipo CHECK (tipo_establecimiento IN ('FARMACIA', 'BOTICA', 'DROGUERIA', 'ALMACEN', 'OFICINA_ADMINISTRATIVA')),
    CONSTRAINT chk_sucursal_fechas CHECK (fecha_cierre IS NULL OR fecha_cierre >= fecha_apertura),
    CONSTRAINT chk_sucursal_ruc CHECK (LENGTH(ruc) = 11)
);

CREATE INDEX idx_sucursales_codigo ON sucursales(codigo);
CREATE INDEX idx_sucursales_ruc ON sucursales(ruc);
CREATE INDEX idx_sucursales_ubigeo ON sucursales(ubigeo);
CREATE INDEX idx_sucursales_estado ON sucursales(estado);
CREATE INDEX idx_sucursales_tipo ON sucursales(tipo_establecimiento);
CREATE INDEX idx_sucursales_principal ON sucursales(es_principal);
CREATE INDEX idx_sucursales_activas ON sucursales(estado, tipo_establecimiento);

CREATE SEQUENCE seq_user_sucursal_id START WITH 1 INCREMENT BY 1;

CREATE TABLE user_sucursal (
    user_sucursal_id INTEGER NOT NULL DEFAULT nextval('seq_user_sucursal_id'),
    user_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    es_sucursal_defecto BOOLEAN DEFAULT FALSE,
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_vigencia_desde DATE NOT NULL,
    fecha_vigencia_hasta DATE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    asignado_por VARCHAR(12) NOT NULL,
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_user_sucursal PRIMARY KEY (user_sucursal_id),
    CONSTRAINT fk_user_sucursal_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_user_sucursal_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT uq_user_sucursal UNIQUE (user_id, sucursal_id),
    CONSTRAINT chk_user_sucursal_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_user_sucursal_fechas CHECK (fecha_vigencia_hasta IS NULL OR fecha_vigencia_hasta >= fecha_vigencia_desde)
);

CREATE INDEX idx_user_sucursal_user ON user_sucursal(user_id);
CREATE INDEX idx_user_sucursal_sucursal ON user_sucursal(sucursal_id);
CREATE INDEX idx_user_sucursal_estado ON user_sucursal(estado);
CREATE INDEX idx_user_sucursal_defecto ON user_sucursal(user_id, es_sucursal_defecto);
CREATE INDEX idx_user_sucursal_vigencia ON user_sucursal(fecha_vigencia_desde, fecha_vigencia_hasta);
CREATE INDEX idx_user_sucursal_activa ON user_sucursal(user_id, estado, es_sucursal_defecto);

CREATE SEQUENCE seq_auditoria_login_id START WITH 1 INCREMENT BY 1;

CREATE TABLE auditoria_login (
    auditoria_id INTEGER NOT NULL DEFAULT nextval('seq_auditoria_login_id'),
    user_id INTEGER,
    username VARCHAR(50) NOT NULL,
    ip_address VARCHAR(50) NOT NULL,
    user_agent VARCHAR(500),
    tipo_evento VARCHAR(20) NOT NULL,
    exitoso BOOLEAN NOT NULL,
    motivo_fallo VARCHAR(500),
    sucursal_id INTEGER,
    fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_auditoria_login PRIMARY KEY (auditoria_id),
    CONSTRAINT fk_audit_login_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_audit_login_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT chk_audit_tipo_evento CHECK (tipo_evento IN ('LOGIN', 'LOGOUT', 'CAMBIO_PASSWORD', 'RECUPERACION_PASSWORD', 'BLOQUEO', 'DESBLOQUEO'))
);

CREATE INDEX idx_audit_login_user ON auditoria_login(user_id);
CREATE INDEX idx_audit_login_fecha ON auditoria_login(fecha_hora);
CREATE INDEX idx_audit_login_exitoso ON auditoria_login(exitoso);
CREATE INDEX idx_audit_login_ip ON auditoria_login(ip_address);
CREATE INDEX idx_audit_login_evento ON auditoria_login(tipo_evento, exitoso, fecha_hora);
CREATE INDEX idx_audit_login_user_fecha ON auditoria_login(user_id, fecha_hora DESC);

CREATE SEQUENCE seq_clientes_id START WITH 1 INCREMENT BY 1;

CREATE TABLE clientes (
    cliente_id INTEGER NOT NULL DEFAULT nextval('seq_clientes_id'),
    tipo_cliente VARCHAR(1) NOT NULL DEFAULT '1',
    tipo_documento VARCHAR(1) NOT NULL,
    numero_documento VARCHAR(20) NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellido_paterno VARCHAR(50),
    apellido_materno VARCHAR(50),
    razon_social VARCHAR(200),
    nombre_comercial VARCHAR(200),
    fecha_nacimiento DATE,
    sexo SMALLINT,
    telefono VARCHAR(20),
    telefono_secundario VARCHAR(20),
    email VARCHAR(100),
    direccion VARCHAR(500),
    referencia VARCHAR(500),
    departamento VARCHAR(50),
    provincia VARCHAR(50),
    distrito VARCHAR(50),
    ubigeo VARCHAR(6),
    es_asegurado BOOLEAN DEFAULT FALSE,
    codigo_asegurado VARCHAR(50),
    tipo_seguro VARCHAR(50),
    empresa_seguro VARCHAR(200),
    fecha_afiliacion DATE,
    fecha_vencimiento_seguro DATE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_clientes PRIMARY KEY (cliente_id),
    CONSTRAINT uq_cliente_documento UNIQUE (tipo_documento, numero_documento),
    CONSTRAINT chk_cliente_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_cliente_tipo_cliente CHECK (tipo_cliente IN ('1', '2')),
    CONSTRAINT chk_cliente_tipo_doc CHECK (tipo_documento IN ('1', '4', '6', '7')),
    CONSTRAINT chk_cliente_sexo CHECK (sexo IN (1, 2)),
    CONSTRAINT chk_cliente_seguro CHECK (fecha_vencimiento_seguro IS NULL OR fecha_vencimiento_seguro >= fecha_afiliacion)
);

CREATE INDEX idx_clientes_documento ON clientes(tipo_documento, numero_documento);
CREATE INDEX idx_clientes_nombres ON clientes(nombres, apellido_paterno, apellido_materno);
CREATE INDEX idx_clientes_razon_social ON clientes(razon_social);
CREATE INDEX idx_clientes_estado ON clientes(estado);
CREATE INDEX idx_clientes_tipo ON clientes(tipo_cliente);
CREATE INDEX idx_clientes_asegurado ON clientes(es_asegurado);
CREATE INDEX idx_clientes_codigo_asegurado ON clientes(codigo_asegurado);
CREATE INDEX idx_clientes_activos ON clientes(estado, tipo_cliente);
CREATE INDEX idx_clientes_email ON clientes(email);

CREATE SEQUENCE seq_empleados_id START WITH 1 INCREMENT BY 1;

CREATE TABLE empleados (
    empleado_id INTEGER NOT NULL DEFAULT nextval('seq_empleados_id'),
    user_id INTEGER,
    codigo_empleado VARCHAR(20) NOT NULL UNIQUE,
    tipo_documento VARCHAR(1) NOT NULL,
    numero_documento VARCHAR(20) NOT NULL UNIQUE,
    nombres VARCHAR(100) NOT NULL,
    apellido_paterno VARCHAR(50) NOT NULL,
    apellido_materno VARCHAR(50),
    fecha_nacimiento DATE NOT NULL,
    sexo SMALLINT NOT NULL,
    telefono VARCHAR(20),
    telefono_emergencia VARCHAR(20),
    email VARCHAR(100),
    direccion VARCHAR(500) NOT NULL,
    referencia VARCHAR(500),
    departamento VARCHAR(50) NOT NULL,
    provincia VARCHAR(50) NOT NULL,
    distrito VARCHAR(50) NOT NULL,
    ubigeo VARCHAR(6) NOT NULL,
    tipo_empleado VARCHAR(2) NOT NULL,
    area_trabajo VARCHAR(50) NOT NULL,
    cargo VARCHAR(100) NOT NULL,
    sucursal_id INTEGER NOT NULL,
    fecha_ingreso DATE NOT NULL,
    fecha_cese DATE,
    motivo_cese VARCHAR(500),
    tipo_contrato VARCHAR(2) NOT NULL,
    es_profesional_salud BOOLEAN DEFAULT FALSE,
    numero_colegiatura VARCHAR(20),
    colegio_profesional VARCHAR(100),
    fecha_vencimiento_colegiatura DATE,
    especialidad VARCHAR(100),
    cuenta_banco VARCHAR(50),
    banco VARCHAR(50),
    cci VARCHAR(20),
    salario_base DECIMAL(12, 2),
    moneda VARCHAR(3) DEFAULT 'PEN',
    contacto_emergencia VARCHAR(200),
    parentesco_emergencia VARCHAR(50),
    grupo_sanguineo VARCHAR(5),
    alergias VARCHAR(500),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    foto_url VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_empleados PRIMARY KEY (empleado_id),
    CONSTRAINT fk_empleado_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_empleado_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT uq_empleado_documento UNIQUE (tipo_documento, numero_documento),
    CONSTRAINT chk_empleado_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_empleado_tipo_doc CHECK (tipo_documento IN ('1', '4', '6', '7')),
    CONSTRAINT chk_empleado_sexo CHECK (sexo IN (1, 2)),
    CONSTRAINT chk_empleado_tipo CHECK (tipo_empleado IN ('01', '02', '03', '04', '05', '06')),
    CONSTRAINT chk_empleado_tipo_contrato CHECK (tipo_contrato IN ('01', '02', '03', '04', '05')),
    CONSTRAINT chk_empleado_fechas CHECK (fecha_cese IS NULL OR fecha_cese >= fecha_ingreso),
    CONSTRAINT chk_empleado_moneda CHECK (moneda IN ('PEN', 'USD'))
);

CREATE INDEX idx_empleados_codigo ON empleados(codigo_empleado);
CREATE INDEX idx_empleados_documento ON empleados(tipo_documento, numero_documento);
CREATE INDEX idx_empleados_nombres ON empleados(nombres, apellido_paterno, apellido_materno);
CREATE INDEX idx_empleados_user ON empleados(user_id);
CREATE INDEX idx_empleados_sucursal ON empleados(sucursal_id);
CREATE INDEX idx_empleados_estado ON empleados(estado);
CREATE INDEX idx_empleados_tipo ON empleados(tipo_empleado);
CREATE INDEX idx_empleados_area ON empleados(area_trabajo);
CREATE INDEX idx_empleados_profesional ON empleados(es_profesional_salud);
CREATE INDEX idx_empleados_activos ON empleados(estado, sucursal_id);
CREATE INDEX idx_empleados_colegiatura ON empleados(numero_colegiatura);

CREATE SEQUENCE seq_categorias_id START WITH 1 INCREMENT BY 1;

CREATE TABLE categorias (
    categoria_id INTEGER NOT NULL DEFAULT nextval('seq_categorias_id'),
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(200) NOT NULL,
    descripcion VARCHAR(500),
    categoria_padre_id INTEGER,
    nivel_jerarquia SMALLINT NOT NULL DEFAULT 1,
    ruta_jerarquia VARCHAR(500),
    orden_visualizacion SMALLINT,
    tipo_producto VARCHAR(2) NOT NULL DEFAULT '01',
    aplica_receta BOOLEAN DEFAULT FALSE,
    aplica_control_especial BOOLEAN DEFAULT FALSE,
    requiere_refrigeracion BOOLEAN DEFAULT FALSE,
    es_controlado BOOLEAN DEFAULT FALSE,
    es_medicamento BOOLEAN DEFAULT TRUE,
    icono_categoria VARCHAR(100),
    color_categoria VARCHAR(7),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_categorias PRIMARY KEY (categoria_id),
    CONSTRAINT fk_categoria_padre FOREIGN KEY (categoria_padre_id) REFERENCES categorias(categoria_id),
    CONSTRAINT chk_categoria_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_categoria_nivel CHECK (nivel_jerarquia BETWEEN 1 AND 5),
    CONSTRAINT chk_categoria_tipo_producto CHECK (tipo_producto IN ('01', '02', '03', '04', '05', '06', '07', '99'))
);

CREATE INDEX idx_categorias_codigo ON categorias(codigo);
CREATE INDEX idx_categorias_nombre ON categorias(nombre);
CREATE INDEX idx_categorias_padre ON categorias(categoria_padre_id);
CREATE INDEX idx_categorias_estado ON categorias(estado);
CREATE INDEX idx_categorias_tipo_producto ON categorias(tipo_producto);
CREATE INDEX idx_categorias_jerarquia ON categorias(nivel_jerarquia, ruta_jerarquia);
CREATE INDEX idx_categorias_activas ON categorias(estado, es_medicamento);
CREATE INDEX idx_categorias_receta ON categorias(aplica_receta);
CREATE INDEX idx_categorias_controlado ON categorias(es_controlado);

CREATE SEQUENCE seq_productos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE productos (
    producto_id INTEGER NOT NULL DEFAULT nextval('seq_productos_id'),
    codigo VARCHAR(50) NOT NULL UNIQUE,
    codigo_barras VARCHAR(50) UNIQUE,
    codigo_alterno VARCHAR(50),
    nombre_comercial VARCHAR(300) NOT NULL,
    nombre_generico VARCHAR(300),
    categoria_id INTEGER NOT NULL,
    descripcion VARCHAR(1000),
    presentacion VARCHAR(200) NOT NULL,
    concentracion VARCHAR(200),
    forma_farmaceutica VARCHAR(100),
    via_administracion VARCHAR(100),
    unidad_medida VARCHAR(20) NOT NULL,
    unidades_por_empaque INTEGER NOT NULL DEFAULT 1,
    laboratorio VARCHAR(200),
    fabricante VARCHAR(200),
    pais_origen VARCHAR(100),
    principio_activo VARCHAR(500),
    composicion VARCHAR(2000),
    registro_sanitario VARCHAR(100),
    fecha_vencimiento_reg_sanitario DATE,
    requiere_receta BOOLEAN DEFAULT FALSE,
    es_controlado BOOLEAN DEFAULT FALSE,
    tipo_control VARCHAR(2),
    es_refrigerado BOOLEAN DEFAULT FALSE,
    temperatura_min DECIMAL(5, 2),
    temperatura_max DECIMAL(5, 2),
    es_generico BOOLEAN DEFAULT FALSE,
    es_biosimilar BOOLEAN DEFAULT FALSE,
    es_fraccionable BOOLEAN DEFAULT FALSE,
    stock_minimo INTEGER NOT NULL DEFAULT 0,
    stock_maximo INTEGER NOT NULL DEFAULT 0,
    punto_reorden INTEGER NOT NULL DEFAULT 0,
    dias_vencimiento_alerta INTEGER NOT NULL DEFAULT 90,
    lote_requerido BOOLEAN DEFAULT TRUE,
    precio_compra DECIMAL(12, 4),
    precio_venta DECIMAL(12, 4) NOT NULL,
    precio_venta_minimo DECIMAL(12, 4),
    margen_utilidad DECIMAL(5, 2),
    moneda VARCHAR(3) DEFAULT 'PEN',
    aplica_igv BOOLEAN DEFAULT TRUE,
    porcentaje_igv DECIMAL(5, 2) DEFAULT 18.00,
    peso_gramos DECIMAL(10, 3),
    volumen_ml DECIMAL(10, 3),
    alto_cm DECIMAL(10, 2),
    ancho_cm DECIMAL(10, 2),
    largo_cm DECIMAL(10, 2),
    indicaciones VARCHAR(2000),
    contraindicaciones VARCHAR(2000),
    efectos_adversos VARCHAR(2000),
    interacciones VARCHAR(2000),
    dosis_recomendada VARCHAR(500),
    advertencias VARCHAR(2000),
    condiciones_almacenamiento VARCHAR(500),
    imagen_url VARCHAR(500),
    ficha_tecnica_url VARCHAR(500),
    talla VARCHAR(50),
    color VARCHAR(50),
    material VARCHAR(200),
    genero VARCHAR(1),
    edad_minima SMALLINT,
    edad_maxima SMALLINT,
    peso_neto DECIMAL(10, 3),
    volumen_neto DECIMAL(10, 3),
    certificaciones VARCHAR(500),
    requiere_pilas BOOLEAN DEFAULT FALSE,
    tipo_pilas VARCHAR(50),
    dimensiones VARCHAR(100),
    es_activo_venta BOOLEAN DEFAULT TRUE,
    es_activo_compra BOOLEAN DEFAULT TRUE,
    fecha_ingreso_catalogo DATE NOT NULL DEFAULT CURRENT_DATE,
    fecha_descontinuacion DATE,
    motivo_descontinuacion VARCHAR(500),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(2000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_productos PRIMARY KEY (producto_id),
    CONSTRAINT fk_producto_categoria FOREIGN KEY (categoria_id) REFERENCES categorias(categoria_id),
    CONSTRAINT chk_producto_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_producto_unidad_medida CHECK (unidad_medida IN ('UNI', 'CAJ', 'FRA', 'AMP', 'TAB', 'CAP', 'SOB', 'SUP', 'OVU', 'TUB', 'BOL', 'BLS', 'KIT', 'SET', 'FCO')),
    CONSTRAINT chk_producto_tipo_control CHECK (tipo_control IS NULL OR tipo_control IN ('I', 'II', 'III', 'IV', 'V')),
    CONSTRAINT chk_producto_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_producto_stock CHECK (stock_minimo >= 0 AND stock_maximo >= stock_minimo),
    CONSTRAINT chk_producto_precios CHECK (precio_venta > 0 AND (precio_venta_minimo IS NULL OR precio_venta_minimo <= precio_venta)),
    CONSTRAINT chk_producto_temperatura CHECK ((temperatura_min IS NULL AND temperatura_max IS NULL) OR (temperatura_min <= temperatura_max)),
    CONSTRAINT chk_producto_unidades CHECK (unidades_por_empaque > 0),
    CONSTRAINT chk_producto_fechas CHECK (fecha_descontinuacion IS NULL OR fecha_descontinuacion >= fecha_ingreso_catalogo),
    CONSTRAINT chk_producto_genero CHECK (genero IS NULL OR genero IN ('M', 'F', 'U', 'N')),
    CONSTRAINT chk_producto_edad CHECK (edad_minima IS NULL OR edad_maxima IS NULL OR edad_minima <= edad_maxima)
);

CREATE INDEX idx_productos_codigo ON productos(codigo);
CREATE INDEX idx_productos_codigo_barras ON productos(codigo_barras);
CREATE INDEX idx_productos_codigo_alterno ON productos(codigo_alterno);
CREATE INDEX idx_productos_nombre_comercial ON productos(nombre_comercial);
CREATE INDEX idx_productos_nombre_generico ON productos(nombre_generico);
CREATE INDEX idx_productos_categoria ON productos(categoria_id);
CREATE INDEX idx_productos_laboratorio ON productos(laboratorio);
CREATE INDEX idx_productos_principio_activo ON productos(principio_activo);
CREATE INDEX idx_productos_estado ON productos(estado);
CREATE INDEX idx_productos_receta ON productos(requiere_receta);
CREATE INDEX idx_productos_controlado ON productos(es_controlado);
CREATE INDEX idx_productos_generico ON productos(es_generico);
CREATE INDEX idx_productos_activo_venta ON productos(es_activo_venta, estado);
CREATE INDEX idx_productos_registro ON productos(registro_sanitario);
CREATE INDEX idx_productos_vencimiento_reg ON productos(fecha_vencimiento_reg_sanitario);
CREATE INDEX idx_productos_busqueda ON productos(nombre_comercial, nombre_generico, principio_activo);
CREATE INDEX idx_productos_precio ON productos(precio_venta);
CREATE INDEX idx_productos_stock_alerta ON productos(stock_minimo, punto_reorden);
CREATE INDEX idx_productos_talla ON productos(talla) WHERE talla IS NOT NULL;
CREATE INDEX idx_productos_color ON productos(color) WHERE color IS NOT NULL;
CREATE INDEX idx_productos_genero ON productos(genero) WHERE genero IS NOT NULL;
CREATE INDEX idx_productos_edad ON productos(edad_minima, edad_maxima) WHERE edad_minima IS NOT NULL;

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


INSERT INTO users (username, email, password_hash, nombres, apellido_paterno, tipo_documento, numero_documento, estado, email_verificado, created_by)
VALUES ('admin', 'admin@pharmasuite.com', '$2a$10$rO8K9HzqXzqXkP.9i5K8LuP8K7X.QZ8Z8Z8Z8Z8Z8Z8Z8Z8Z8Z8Z8', 'Administrador', 'Sistema', '1', '00000001', '1', TRUE, 'SYSTEM');

INSERT INTO roles (codigo, nombre, descripcion, nivel_jerarquia, es_sistema, estado, created_by) VALUES
('SUPER_ADMIN', 'Super Administrador', 'Acceso total al sistema', 1, TRUE, '1', 'SYSTEM'),
('ADMIN', 'Administrador', 'Administrador general', 2, TRUE, '1', 'SYSTEM'),
('DIRECTOR_TECNICO', 'Director Técnico', 'Director Técnico Farmacéutico', 3, TRUE, '1', 'SYSTEM'),
('FARMACEUTICO', 'Farmacéutico', 'Químico Farmacéutico', 4, TRUE, '1', 'SYSTEM'),
('TECNICO_FARMACIA', 'Técnico en Farmacia', 'Técnico en Farmacia', 5, TRUE, '1', 'SYSTEM'),
('VENDEDOR', 'Vendedor', 'Vendedor de mostrador', 6, TRUE, '1', 'SYSTEM'),
('CAJERO', 'Cajero', 'Cajero de farmacia', 6, TRUE, '1', 'SYSTEM'),
('ALMACENERO', 'Almacenero', 'Encargado de almacén', 6, TRUE, '1', 'SYSTEM'),
('COMPRADOR', 'Comprador', 'Encargado de compras', 5, TRUE, '1', 'SYSTEM'),
('AUDITOR', 'Auditor', 'Auditor del sistema', 3, TRUE, '1', 'SYSTEM');

INSERT INTO user_role (user_id, role_id, fecha_vigencia_desde, estado, asignado_por, created_by)
VALUES (1, 1, CURRENT_DATE, '1', 'SYSTEM', 'SYSTEM');

INSERT INTO permisos (codigo, nombre, descripcion, modulo, recurso, accion, created_by) VALUES
('SEGURIDAD.USUARIO.CREAR', 'Crear Usuario', 'Permite crear nuevos usuarios', 'SEGURIDAD', 'USUARIO', 'CREAR', 'SYSTEM'),
('SEGURIDAD.USUARIO.LEER', 'Consultar Usuario', 'Permite consultar usuarios', 'SEGURIDAD', 'USUARIO', 'LEER', 'SYSTEM'),
('SEGURIDAD.USUARIO.ACTUALIZAR', 'Actualizar Usuario', 'Permite actualizar usuarios', 'SEGURIDAD', 'USUARIO', 'ACTUALIZAR', 'SYSTEM'),
('SEGURIDAD.USUARIO.ELIMINAR', 'Eliminar Usuario', 'Permite eliminar usuarios', 'SEGURIDAD', 'USUARIO', 'ELIMINAR', 'SYSTEM'),
('SEGURIDAD.ROLE.CREAR', 'Crear Rol', 'Permite crear nuevos roles', 'SEGURIDAD', 'ROLE', 'CREAR', 'SYSTEM'),
('VENTAS.RECETA.CREAR', 'Dispensar Receta', 'Permite dispensar recetas', 'VENTAS', 'RECETA', 'CREAR', 'SYSTEM'),
('VENTAS.VENTA.CREAR', 'Registrar Venta', 'Permite registrar ventas', 'VENTAS', 'VENTA', 'CREAR', 'SYSTEM'),
('INVENTARIO.PRODUCTO.LEER', 'Consultar Producto', 'Permite consultar productos', 'INVENTARIO', 'PRODUCTO', 'LEER', 'SYSTEM');

INSERT INTO role_permiso (role_id, permiso_id, asignado_por, created_by) VALUES
(1, 1, 'SYSTEM', 'SYSTEM'),
(1, 2, 'SYSTEM', 'SYSTEM'),
(1, 3, 'SYSTEM', 'SYSTEM'),
(1, 4, 'SYSTEM', 'SYSTEM'),
(1, 5, 'SYSTEM', 'SYSTEM'),
(1, 6, 'SYSTEM', 'SYSTEM'),
(1, 7, 'SYSTEM', 'SYSTEM'),
(1, 8, 'SYSTEM', 'SYSTEM');

INSERT INTO sucursales (codigo, nombre, nombre_comercial, tipo_establecimiento, ruc, direccion, departamento, provincia, distrito, ubigeo, telefono_principal, email, director_tecnico, colegiatura_director, es_principal, fecha_apertura, estado, created_by)
VALUES ('SUC-001', 'Farmacia Central - Sede Principal', 'Pharma Suite Central', 'FARMACIA', '20123456789', 'Av. Principal 123', 'LIMA', 'LIMA', 'LIMA', '150101', '01-1234567', 'central@pharmasuite.com', 'Q.F. Juan Pérez García', 'QF-12345', TRUE, CURRENT_DATE, '1', 'SYSTEM');

INSERT INTO user_sucursal (user_id, sucursal_id, es_sucursal_defecto, fecha_vigencia_desde, estado, asignado_por, created_by)
VALUES (1, 1, TRUE, CURRENT_DATE, '1', 'SYSTEM', 'SYSTEM');

INSERT INTO clientes (tipo_cliente, tipo_documento, numero_documento, nombres, apellido_paterno, apellido_materno, sexo, telefono, email, direccion, departamento, provincia, distrito, ubigeo, es_asegurado, estado, created_by) VALUES
('1', '1', '12345678', 'Juan Carlos', 'Pérez', 'García', 1, '987654321', 'juan.perez@email.com', 'Av. Los Olivos 123', 'LIMA', 'LIMA', 'SAN ISIDRO', '150131', FALSE, '1', 'SYSTEM'),
('1', '1', '87654321', 'María Elena', 'Rodríguez', 'Torres', 2, '912345678', 'maria.rodriguez@email.com', 'Jr. Las Flores 456', 'LIMA', 'LIMA', 'MIRAFLORES', '150122', TRUE, '1', 'SYSTEM');

UPDATE clientes SET codigo_asegurado = 'ASEG-001', tipo_seguro = 'EPS', empresa_seguro = 'ESSALUD', fecha_afiliacion = CURRENT_DATE WHERE numero_documento = '87654321';

INSERT INTO categorias (codigo, nombre, descripcion, nivel_jerarquia, tipo_producto, aplica_receta, es_controlado, es_medicamento, estado, created_by) VALUES
('CAT-001', 'Analgésicos y Antipiréticos', 'Medicamentos para aliviar el dolor y reducir la fiebre', 1, '01', FALSE, FALSE, TRUE, '1', 'SYSTEM'),
('CAT-002', 'Antibióticos', 'Medicamentos para tratar infecciones bacterianas', 1, '01', TRUE, FALSE, TRUE, '1', 'SYSTEM'),
('CAT-003', 'Antiinflamatorios', 'Medicamentos para reducir la inflamación', 1, '01', FALSE, FALSE, TRUE, '1', 'SYSTEM'),
('CAT-004', 'Vitaminas y Suplementos', 'Complementos vitamínicos y nutricionales', 1, '07', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('CAT-005', 'Medicamentos Controlados', 'Sustancias bajo control especial', 1, '01', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('CAT-006', 'Productos de Higiene y Cuidado Personal', 'Productos de cuidado e higiene personal', 1, '03', FALSE, FALSE, FALSE, '1', 'SYSTEM'),
('CAT-007', 'Antihistamínicos', 'Medicamentos para alergias', 1, '01', FALSE, FALSE, TRUE, '1', 'SYSTEM'),
('CAT-008', 'Antidiabéticos', 'Medicamentos para control de diabetes', 1, '01', TRUE, FALSE, TRUE, '1', 'SYSTEM'),
('CAT-009', 'Antihipertensivos', 'Medicamentos para control de presión arterial', 1, '01', TRUE, FALSE, TRUE, '1', 'SYSTEM'),
('CAT-010', 'Dermatológicos', 'Medicamentos para tratamiento de piel', 1, '01', FALSE, FALSE, TRUE, '1', 'SYSTEM'),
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

INSERT INTO productos (codigo, codigo_barras, nombre_comercial, nombre_generico, categoria_id, presentacion, concentracion, forma_farmaceutica, via_administracion, unidad_medida, unidades_por_empaque, laboratorio, principio_activo, requiere_receta, es_generico, stock_minimo, stock_maximo, punto_reorden, precio_compra, precio_venta, precio_venta_minimo, moneda, aplica_igv, es_activo_venta, es_activo_compra, estado, created_by) VALUES
('PROD-001', '7501234567890', 'PARACETAMOL 500MG', 'Paracetamol', 1, 'Caja x 100 Tabletas', '500mg', 'Tableta', 'Oral', 'CAJ', 100, 'Laboratorios ABC', 'Paracetamol', FALSE, TRUE, 50, 500, 100, 15.50, 25.00, 20.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('PROD-002', '7501234567891', 'AMOXICILINA 500MG', 'Amoxicilina', 2, 'Caja x 12 Cápsulas', '500mg', 'Cápsula', 'Oral', 'CAJ', 12, 'Laboratorios XYZ', 'Amoxicilina', TRUE, TRUE, 30, 300, 60, 8.50, 15.00, 12.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('PROD-003', '7501234567892', 'IBUPROFENO 400MG', 'Ibuprofeno', 3, 'Caja x 20 Tabletas', '400mg', 'Tableta', 'Oral', 'CAJ', 20, 'Farma Plus', 'Ibuprofeno', FALSE, TRUE, 40, 400, 80, 6.00, 10.50, 8.50, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('PROD-004', '7501234567893', 'COMPLEJO B', 'Complejo Vitamínico B', 4, 'Frasco x 60 Cápsulas', 'Multivitamínico', 'Cápsula', 'Oral', 'FCO', 60, 'Vitaminas SA', 'Vitaminas B1, B6, B12', FALSE, FALSE, 20, 200, 40, 12.00, 22.00, 18.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('PROD-005', '7501234567894', 'LORATADINA 10MG', 'Loratadina', 7, 'Caja x 10 Tabletas', '10mg', 'Tableta', 'Oral', 'CAJ', 10, 'Antialergia Lab', 'Loratadina', FALSE, TRUE, 35, 350, 70, 4.50, 8.00, 6.50, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM');

INSERT INTO productos (codigo, codigo_barras, nombre_comercial, categoria_id, presentacion, fabricante, lote_requerido, unidad_medida, stock_minimo, stock_maximo, punto_reorden, precio_compra, precio_venta, moneda, aplica_igv, es_activo_venta, es_activo_compra, estado, created_by) VALUES
('INS-001', '7750001000001', 'GASA ESTÉRIL 10x10cm x100', 11, 'Paquete x 100 unidades', 'Medical Supplies SAC', TRUE, 'PKT', 30, 300, 60, 12.00, 18.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('INS-002', '7750001000002', 'JERINGA DESCARTABLE 5ml x100', 12, 'Caja x 100 unidades', 'MedEquip Peru', TRUE, 'CAJ', 20, 200, 40, 65.00, 95.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('INS-003', '7750001000003', 'ALCOHOL GEL 500ml', 13, 'Frasco x 500ml', 'Antiseptic SAC', FALSE, 'UNI', 50, 500, 100, 12.00, 19.50, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('INS-004', '7750001000004', 'TERMÓMETRO DIGITAL', 14, 'Unidad', 'MedTech Peru', FALSE, 'UNI', 10, 100, 20, 25.00, 42.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('CUI-001', '7750002000001', 'PAÑALES HUGGIES TALLA M x36', 18, 'Paquete x 36 unidades', 'Kimberly-Clark', FALSE, 'PKT', 30, 300, 60, 32.00, 48.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('CUI-002', '7750002000002', 'SHAMPOO JOHNSON''S BABY 400ml', 15, 'Frasco x 400ml', 'Johnson & Johnson', FALSE, 'UNI', 25, 250, 50, 12.50, 19.90, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('CUI-003', '7750002000003', 'CREMA NIVEA BABY 200ml', 15, 'Frasco x 200ml', 'Nivea', FALSE, 'UNI', 20, 200, 40, 15.00, 24.50, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('CUI-004', '7750002000004', 'BLOQUEADOR SOLAR FPS 50+ 120ml', 17, 'Frasco x 120ml', 'Hawaiian Tropic', FALSE, 'UNI', 15, 150, 30, 28.00, 45.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM');

INSERT INTO productos (codigo, codigo_barras, nombre_comercial, categoria_id, presentacion, fabricante, lote_requerido, unidad_medida, stock_minimo, stock_maximo, punto_reorden, precio_compra, precio_venta, moneda, aplica_igv, edad_minima, edad_maxima, certificaciones, material, peso_neto, es_activo_venta, es_activo_compra, estado, created_by) VALUES
('JUG-001', '7750003000001', 'SONAJERO FISHER-PRICE', 20, 'Unidad', 'Mattel', FALSE, 'UNI', 15, 150, 30, 24.00, 38.00, 'PEN', TRUE, 0, 12, 'CE, ASTM F963', 'Plástico no tóxico', 0.150, TRUE, TRUE, '1', 'SYSTEM'),
('JUG-002', '7750003000002', 'CUBOS APILABLES x10', 21, 'Set x 10 piezas', 'Toys & Fun SAC', FALSE, 'SET', 12, 120, 24, 18.00, 32.00, 'PEN', TRUE, 6, 36, 'CE, EN71', 'Plástico ABS', 0.300, TRUE, TRUE, '1', 'SYSTEM'),
('JUG-003', '7750003000003', 'PELUCHE OSO TEDDY 30cm', 22, 'Unidad', 'Toys & Bears SAC', FALSE, 'UNI', 10, 100, 20, 28.00, 48.00, 'PEN', TRUE, 0, 999, 'CE', 'Peluche hipoalergénico', 0.200, TRUE, TRUE, '1', 'SYSTEM'),
('JUG-004', '7750003000004', 'LIBRO DE TELA ANIMALES', 23, 'Unidad', 'Baby Books', FALSE, 'UNI', 8, 80, 16, 15.00, 28.00, 'PEN', TRUE, 0, 24, 'CE', 'Tela hipoalergénica', 0.100, TRUE, TRUE, '1', 'SYSTEM');

INSERT INTO productos (codigo, codigo_barras, nombre_comercial, categoria_id, presentacion, fabricante, lote_requerido, unidad_medida, stock_minimo, stock_maximo, punto_reorden, precio_compra, precio_venta, moneda, aplica_igv, talla, color, material, genero, es_activo_venta, es_activo_compra, estado, created_by) VALUES
('ROP-001', '7750004000001', 'BODY BEBÉ M/L TALLA 6-12M', 25, 'Unidad', 'Baby Clothes SAC', FALSE, 'UNI', 15, 150, 30, 16.00, 28.00, 'PEN', TRUE, '6-12 meses', 'Celeste', 'Algodón 100%', 'M', TRUE, TRUE, '1', 'SYSTEM'),
('ROP-002', '7750004000002', 'PIJAMA ENTERIZO TALLA 12-18M', 25, 'Unidad', 'Baby Fashion', FALSE, 'UNI', 12, 120, 24, 25.00, 42.00, 'PEN', TRUE, '12-18 meses', 'Rosado', 'Algodón/Poliéster', 'F', TRUE, TRUE, '1', 'SYSTEM'),
('ROP-003', '7750004000003', 'PACK MEDIAS x6 PARES', 26, 'Pack x 6 pares', 'Baby Socks', FALSE, 'PKT', 20, 200, 40, 10.00, 18.00, 'PEN', TRUE, '0-12 meses', 'Surtido', 'Algodón', 'U', TRUE, TRUE, '1', 'SYSTEM'),
('ROP-004', '7750004000004', 'GORRITO BEBÉ', 26, 'Unidad', 'Baby Accessories', FALSE, 'UNI', 18, 180, 36, 8.00, 15.00, 'PEN', TRUE, 'Único', 'Blanco', 'Algodón suave', 'U', TRUE, TRUE, '1', 'SYSTEM'),
('ROP-005', '7750004000005', 'MANTA POLAR BEBÉ', 28, 'Unidad', 'Baby Comfort', FALSE, 'UNI', 10, 100, 20, 28.00, 48.00, 'PEN', TRUE, '80x100cm', 'Azul', 'Polar suave', 'M', TRUE, TRUE, '1', 'SYSTEM');

INSERT INTO productos (codigo, codigo_barras, nombre_comercial, categoria_id, presentacion, fabricante, lote_requerido, unidad_medida, stock_minimo, stock_maximo, punto_reorden, precio_compra, precio_venta, moneda, aplica_igv, es_activo_venta, es_activo_compra, estado, created_by) VALUES
('ALI-001', '7750005000001', 'LECHE NAN 1 OPTIPRO 800g', 29, 'Lata x 800g', 'Nestlé', TRUE, 'UNI', 25, 250, 50, 52.00, 75.00, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('ALI-002', '7750005000002', 'PAPILLA GERBER MANZANA 113g', 30, 'Frasco x 113g', 'Gerber', TRUE, 'UNI', 40, 400, 80, 2.50, 4.20, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM'),
('ALI-003', '7750005000003', 'CEREAL NESTUM 5 CEREALES 250g', 31, 'Caja x 250g', 'Nestlé', TRUE, 'CAJ', 30, 300, 60, 8.50, 14.90, 'PEN', TRUE, TRUE, TRUE, '1', 'SYSTEM');

INSERT INTO producto_atributos (producto_id, nombre_atributo, valor_atributo, tipo_dato, orden_visualizacion, es_filtrable, created_by)
SELECT p.producto_id, 'LAVABLE_MAQUINA', 'SI', 'BOOLEAN', 1, TRUE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'ROP-001'
UNION ALL
SELECT p.producto_id, 'TIPO_CIERRE', 'Broches', 'STRING', 2, TRUE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'ROP-001'
UNION ALL
SELECT p.producto_id, 'CUELLO', 'Redondo', 'STRING', 3, TRUE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'ROP-001'
UNION ALL
SELECT p.producto_id, 'SONIDO', 'SI', 'BOOLEAN', 1, TRUE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'JUG-001'
UNION ALL
SELECT p.producto_id, 'TEXTURA', 'Suave', 'STRING', 1, FALSE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'JUG-003'
UNION ALL
SELECT p.producto_id, 'RELLENO', 'Fibra sintética', 'STRING', 2, FALSE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'JUG-003'
UNION ALL
SELECT p.producto_id, 'ETAPA', '1 (0-6 meses)', 'STRING', 1, TRUE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'ALI-001'
UNION ALL
SELECT p.producto_id, 'PESO_MINIMO_KG', '3.5', 'NUMBER', 2, FALSE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'ALI-001'
UNION ALL
SELECT p.producto_id, 'PESO_MAXIMO_KG', '6.0', 'NUMBER', 3, FALSE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'ALI-001'
UNION ALL
SELECT p.producto_id, 'SABOR', 'Manzana', 'STRING', 1, TRUE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'ALI-002'
UNION ALL
SELECT p.producto_id, 'SIN_AZUCAR_AÑADIDA', 'SI', 'BOOLEAN', 2, TRUE, 'SYSTEM'
FROM productos p WHERE p.codigo = 'ALI-002';


CREATE SEQUENCE seq_proveedores_id START WITH 1 INCREMENT BY 1;

CREATE TABLE proveedores (
    proveedor_id INTEGER NOT NULL DEFAULT nextval('seq_proveedores_id'),
    codigo VARCHAR(20) NOT NULL UNIQUE,
    tipo_proveedor VARCHAR(1) NOT NULL,
    tipo_documento VARCHAR(1) NOT NULL,
    numero_documento VARCHAR(20) NOT NULL UNIQUE,
    razon_social VARCHAR(200) NOT NULL,
    nombre_comercial VARCHAR(200),
    telefono VARCHAR(20),
    telefono_secundario VARCHAR(20),
    email VARCHAR(100),
    sitio_web VARCHAR(200),
    direccion VARCHAR(500) NOT NULL,
    referencia VARCHAR(500),
    departamento VARCHAR(50) NOT NULL,
    provincia VARCHAR(50) NOT NULL,
    distrito VARCHAR(50) NOT NULL,
    ubigeo VARCHAR(6) NOT NULL,
    contacto_nombre VARCHAR(200),
    contacto_cargo VARCHAR(100),
    contacto_telefono VARCHAR(20),
    contacto_email VARCHAR(100),
    dias_credito INTEGER DEFAULT 0,
    limite_credito DECIMAL(12, 2),
    moneda_credito VARCHAR(3) DEFAULT 'PEN',
    condiciones_comerciales VARCHAR(1000),
    cuenta_banco VARCHAR(50),
    banco VARCHAR(50),
    cci VARCHAR(20),
    cuenta_detraccion VARCHAR(50),
    porcentaje_detraccion DECIMAL(5, 2),
    es_agente_retencion BOOLEAN DEFAULT FALSE,
    es_buen_contribuyente BOOLEAN DEFAULT FALSE,
    calificacion SMALLINT,
    observaciones VARCHAR(1000),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_proveedores PRIMARY KEY (proveedor_id),
    CONSTRAINT chk_proveedor_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_proveedor_tipo CHECK (tipo_proveedor IN ('1', '2', '3')),
    CONSTRAINT chk_proveedor_tipo_doc CHECK (tipo_documento IN ('6', '7')),
    CONSTRAINT chk_proveedor_credito CHECK (dias_credito >= 0),
    CONSTRAINT chk_proveedor_moneda CHECK (moneda_credito IN ('PEN', 'USD')),
    CONSTRAINT chk_proveedor_calificacion CHECK (calificacion IS NULL OR calificacion BETWEEN 1 AND 5)
);

CREATE INDEX idx_proveedores_codigo ON proveedores(codigo);
CREATE INDEX idx_proveedores_documento ON proveedores(tipo_documento, numero_documento);
CREATE INDEX idx_proveedores_razon_social ON proveedores(razon_social);
CREATE INDEX idx_proveedores_estado ON proveedores(estado);
CREATE INDEX idx_proveedores_tipo ON proveedores(tipo_proveedor);
CREATE INDEX idx_proveedores_activos ON proveedores(estado, tipo_proveedor);

CREATE SEQUENCE seq_lotes_id START WITH 1 INCREMENT BY 1;

CREATE TABLE lotes (
    lote_id INTEGER NOT NULL DEFAULT nextval('seq_lotes_id'),
    producto_id INTEGER NOT NULL,
    numero_lote VARCHAR(50) NOT NULL,
    fecha_fabricacion DATE,
    fecha_vencimiento DATE NOT NULL,
    registro_sanitario VARCHAR(100),
    certificado_calidad VARCHAR(200),
    proveedor_id INTEGER,
    precio_compra DECIMAL(12, 4),
    moneda VARCHAR(3) DEFAULT 'PEN',
    cantidad_inicial INTEGER NOT NULL,
    cantidad_disponible INTEGER NOT NULL,
    temperatura_almacenamiento VARCHAR(100),
    observaciones VARCHAR(1000),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_lotes PRIMARY KEY (lote_id),
    CONSTRAINT fk_lote_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_lote_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedores(proveedor_id),
    CONSTRAINT uq_lote UNIQUE (producto_id, numero_lote),
    CONSTRAINT chk_lote_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_lote_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_lote_fechas CHECK (fecha_fabricacion IS NULL OR fecha_vencimiento > fecha_fabricacion),
    CONSTRAINT chk_lote_cantidades CHECK (cantidad_disponible >= 0 AND cantidad_disponible <= cantidad_inicial)
);

CREATE INDEX idx_lotes_producto ON lotes(producto_id);
CREATE INDEX idx_lotes_numero ON lotes(numero_lote);
CREATE INDEX idx_lotes_vencimiento ON lotes(fecha_vencimiento);
CREATE INDEX idx_lotes_estado ON lotes(estado);
CREATE INDEX idx_lotes_proveedor ON lotes(proveedor_id);
CREATE INDEX idx_lotes_producto_activos ON lotes(producto_id, estado, fecha_vencimiento);
CREATE INDEX idx_lotes_proximos_vencer ON lotes(fecha_vencimiento, estado, producto_id);

CREATE SEQUENCE seq_ubicaciones_almacen_id START WITH 1 INCREMENT BY 1;

CREATE TABLE ubicaciones_almacen (
    ubicacion_id INTEGER NOT NULL DEFAULT nextval('seq_ubicaciones_almacen_id'),
    sucursal_id INTEGER NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    pasillo VARCHAR(10),
    estante VARCHAR(10),
    nivel VARCHAR(10),
    zona VARCHAR(50),
    tipo_zona VARCHAR(2) NOT NULL,
    requiere_refrigeracion BOOLEAN DEFAULT FALSE,
    temperatura_min DECIMAL(5, 2),
    temperatura_max DECIMAL(5, 2),
    capacidad_maxima INTEGER,
    unidad_capacidad VARCHAR(20),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_ubicaciones_almacen PRIMARY KEY (ubicacion_id),
    CONSTRAINT fk_ubicacion_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT uq_ubicacion UNIQUE (sucursal_id, codigo),
    CONSTRAINT chk_ubicacion_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_ubicacion_tipo_zona CHECK (tipo_zona IN ('01', '02', '03', '04', '05')),
    CONSTRAINT chk_ubicacion_temperatura CHECK ((temperatura_min IS NULL AND temperatura_max IS NULL) OR (temperatura_min <= temperatura_max))
);

CREATE INDEX idx_ubicaciones_sucursal ON ubicaciones_almacen(sucursal_id);
CREATE INDEX idx_ubicaciones_codigo ON ubicaciones_almacen(codigo);
CREATE INDEX idx_ubicaciones_zona ON ubicaciones_almacen(zona);
CREATE INDEX idx_ubicaciones_tipo ON ubicaciones_almacen(tipo_zona);
CREATE INDEX idx_ubicaciones_activas ON ubicaciones_almacen(sucursal_id, estado);

CREATE SEQUENCE seq_stock_productos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE stock_productos (
    stock_id INTEGER NOT NULL DEFAULT nextval('seq_stock_productos_id'),
    producto_id INTEGER NOT NULL,
    lote_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    ubicacion_id INTEGER,
    stock_disponible INTEGER NOT NULL DEFAULT 0,
    stock_reservado INTEGER NOT NULL DEFAULT 0,
    stock_comprometido INTEGER NOT NULL DEFAULT 0,
    stock_fisico INTEGER NOT NULL DEFAULT 0,
    stock_minimo INTEGER NOT NULL DEFAULT 0,
    stock_maximo INTEGER NOT NULL DEFAULT 0,
    punto_reorden INTEGER NOT NULL DEFAULT 0,
    fecha_ultimo_movimiento TIMESTAMP,
    fecha_ultima_venta TIMESTAMP,
    fecha_ultimo_ingreso TIMESTAMP,
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_stock_productos PRIMARY KEY (stock_id),
    CONSTRAINT fk_stock_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_stock_lote FOREIGN KEY (lote_id) REFERENCES lotes(lote_id),
    CONSTRAINT fk_stock_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_stock_ubicacion FOREIGN KEY (ubicacion_id) REFERENCES ubicaciones_almacen(ubicacion_id),
    CONSTRAINT uq_stock UNIQUE (producto_id, lote_id, sucursal_id, ubicacion_id),
    CONSTRAINT chk_stock_disponible CHECK (stock_disponible >= 0),
    CONSTRAINT chk_stock_reservado CHECK (stock_reservado >= 0),
    CONSTRAINT chk_stock_comprometido CHECK (stock_comprometido >= 0),
    CONSTRAINT chk_stock_fisico CHECK (stock_fisico >= 0),
    CONSTRAINT chk_stock_consistencia CHECK (stock_fisico = stock_disponible + stock_reservado + stock_comprometido)
);

CREATE INDEX idx_stock_producto ON stock_productos(producto_id);
CREATE INDEX idx_stock_lote ON stock_productos(lote_id);
CREATE INDEX idx_stock_sucursal ON stock_productos(sucursal_id);
CREATE INDEX idx_stock_ubicacion ON stock_productos(ubicacion_id);
CREATE INDEX idx_stock_producto_sucursal ON stock_productos(producto_id, sucursal_id);
CREATE INDEX idx_stock_disponible ON stock_productos(stock_disponible, producto_id);
CREATE INDEX idx_stock_bajo_minimo ON stock_productos(producto_id, sucursal_id) WHERE stock_disponible < stock_minimo;

CREATE SEQUENCE seq_movimientos_inventario_id START WITH 1 INCREMENT BY 1;

CREATE TABLE movimientos_inventario (
    movimiento_id INTEGER NOT NULL DEFAULT nextval('seq_movimientos_inventario_id'),
    tipo_movimiento VARCHAR(2) NOT NULL,
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    producto_id INTEGER NOT NULL,
    lote_id INTEGER NOT NULL,
    sucursal_origen_id INTEGER,
    sucursal_destino_id INTEGER,
    ubicacion_origen_id INTEGER,
    ubicacion_destino_id INTEGER,
    cantidad INTEGER NOT NULL,
    tipo_documento VARCHAR(3),
    numero_documento VARCHAR(50),
    referencia VARCHAR(200),
    costo_unitario DECIMAL(12, 4),
    valor_total DECIMAL(12, 2),
    moneda VARCHAR(3) DEFAULT 'PEN',
    motivo VARCHAR(500),
    usuario_responsable_id INTEGER NOT NULL,
    aprobado_por_id INTEGER,
    fecha_aprobacion TIMESTAMP,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_movimientos_inventario PRIMARY KEY (movimiento_id),
    CONSTRAINT fk_mov_inv_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_mov_inv_lote FOREIGN KEY (lote_id) REFERENCES lotes(lote_id),
    CONSTRAINT fk_mov_inv_suc_origen FOREIGN KEY (sucursal_origen_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_mov_inv_suc_destino FOREIGN KEY (sucursal_destino_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_mov_inv_ubicacion_origen FOREIGN KEY (ubicacion_origen_id) REFERENCES ubicaciones_almacen(ubicacion_id),
    CONSTRAINT fk_mov_inv_ubicacion_destino FOREIGN KEY (ubicacion_destino_id) REFERENCES ubicaciones_almacen(ubicacion_id),
    CONSTRAINT fk_mov_inv_usuario FOREIGN KEY (usuario_responsable_id) REFERENCES users(user_id),
    CONSTRAINT fk_mov_inv_aprobador FOREIGN KEY (aprobado_por_id) REFERENCES users(user_id),
    CONSTRAINT chk_mov_inv_tipo CHECK (tipo_movimiento IN ('01', '02', '03', '04', '05', '06', '07', '08')),
    CONSTRAINT chk_mov_inv_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_mov_inv_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_mov_inv_estado CHECK (estado IN ('1', '0'))
);

CREATE INDEX idx_mov_inv_fecha ON movimientos_inventario(fecha_movimiento DESC);
CREATE INDEX idx_mov_inv_producto ON movimientos_inventario(producto_id);
CREATE INDEX idx_mov_inv_lote ON movimientos_inventario(lote_id);
CREATE INDEX idx_mov_inv_tipo ON movimientos_inventario(tipo_movimiento);
CREATE INDEX idx_mov_inv_sucursal_origen ON movimientos_inventario(sucursal_origen_id);
CREATE INDEX idx_mov_inv_sucursal_destino ON movimientos_inventario(sucursal_destino_id);
CREATE INDEX idx_mov_inv_documento ON movimientos_inventario(tipo_documento, numero_documento);
CREATE INDEX idx_mov_inv_usuario ON movimientos_inventario(usuario_responsable_id);
CREATE INDEX idx_mov_inv_kardex ON movimientos_inventario(producto_id, lote_id, fecha_movimiento DESC);

CREATE SEQUENCE seq_ajustes_inventario_id START WITH 1 INCREMENT BY 1;

CREATE TABLE ajustes_inventario (
    ajuste_id INTEGER NOT NULL DEFAULT nextval('seq_ajustes_inventario_id'),
    sucursal_id INTEGER NOT NULL,
    tipo_ajuste VARCHAR(2) NOT NULL,
    fecha_ajuste TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    numero_documento VARCHAR(50) NOT NULL,
    motivo VARCHAR(500) NOT NULL,
    usuario_solicita_id INTEGER NOT NULL,
    usuario_autoriza_id INTEGER,
    fecha_autorizacion TIMESTAMP,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_ajustes_inventario PRIMARY KEY (ajuste_id),
    CONSTRAINT fk_ajuste_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_ajuste_solicita FOREIGN KEY (usuario_solicita_id) REFERENCES users(user_id),
    CONSTRAINT fk_ajuste_autoriza FOREIGN KEY (usuario_autoriza_id) REFERENCES users(user_id),
    CONSTRAINT uq_ajuste_documento UNIQUE (sucursal_id, numero_documento),
    CONSTRAINT chk_ajuste_tipo CHECK (tipo_ajuste IN ('01', '02', '03', '04', '05')),
    CONSTRAINT chk_ajuste_estado CHECK (estado IN ('1', '2', '3', '9'))
);

CREATE INDEX idx_ajuste_sucursal ON ajustes_inventario(sucursal_id);
CREATE INDEX idx_ajuste_fecha ON ajustes_inventario(fecha_ajuste DESC);
CREATE INDEX idx_ajuste_tipo ON ajustes_inventario(tipo_ajuste);
CREATE INDEX idx_ajuste_estado ON ajustes_inventario(estado);
CREATE INDEX idx_ajuste_documento ON ajustes_inventario(numero_documento);

CREATE SEQUENCE seq_ajuste_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE ajuste_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_ajuste_detalle_id'),
    ajuste_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    lote_id INTEGER NOT NULL,
    stock_sistema INTEGER NOT NULL,
    stock_fisico INTEGER NOT NULL,
    diferencia INTEGER NOT NULL,
    costo_unitario DECIMAL(12, 4),
    valor_ajuste DECIMAL(12, 2),
    motivo VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_ajuste_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_ajuste_det_cabecera FOREIGN KEY (ajuste_id) REFERENCES ajustes_inventario(ajuste_id),
    CONSTRAINT fk_ajuste_det_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_ajuste_det_lote FOREIGN KEY (lote_id) REFERENCES lotes(lote_id)
);

CREATE INDEX idx_ajuste_det_ajuste ON ajuste_detalle(ajuste_id);
CREATE INDEX idx_ajuste_det_producto ON ajuste_detalle(producto_id);
CREATE INDEX idx_ajuste_det_lote ON ajuste_detalle(lote_id);

CREATE SEQUENCE seq_transferencias_stock_id START WITH 1 INCREMENT BY 1;

CREATE TABLE transferencias_stock (
    transferencia_id INTEGER NOT NULL DEFAULT nextval('seq_transferencias_stock_id'),
    numero_transferencia VARCHAR(50) NOT NULL UNIQUE,
    fecha_transferencia TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sucursal_origen_id INTEGER NOT NULL,
    sucursal_destino_id INTEGER NOT NULL,
    usuario_solicita_id INTEGER NOT NULL,
    usuario_autoriza_id INTEGER,
    fecha_autorizacion TIMESTAMP,
    usuario_envia_id INTEGER,
    fecha_envio TIMESTAMP,
    usuario_recibe_id INTEGER,
    fecha_recepcion TIMESTAMP,
    motivo VARCHAR(500),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_transferencias_stock PRIMARY KEY (transferencia_id),
    CONSTRAINT fk_transf_suc_origen FOREIGN KEY (sucursal_origen_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_transf_suc_destino FOREIGN KEY (sucursal_destino_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_transf_solicita FOREIGN KEY (usuario_solicita_id) REFERENCES users(user_id),
    CONSTRAINT fk_transf_autoriza FOREIGN KEY (usuario_autoriza_id) REFERENCES users(user_id),
    CONSTRAINT fk_transf_envia FOREIGN KEY (usuario_envia_id) REFERENCES users(user_id),
    CONSTRAINT fk_transf_recibe FOREIGN KEY (usuario_recibe_id) REFERENCES users(user_id),
    CONSTRAINT chk_transf_estado CHECK (estado IN ('1', '2', '3', '4', '9')),
    CONSTRAINT chk_transf_sucursales CHECK (sucursal_origen_id <> sucursal_destino_id)
);

CREATE INDEX idx_transf_numero ON transferencias_stock(numero_transferencia);
CREATE INDEX idx_transf_fecha ON transferencias_stock(fecha_transferencia DESC);
CREATE INDEX idx_transf_origen ON transferencias_stock(sucursal_origen_id);
CREATE INDEX idx_transf_destino ON transferencias_stock(sucursal_destino_id);
CREATE INDEX idx_transf_estado ON transferencias_stock(estado);
CREATE INDEX idx_transf_solicita ON transferencias_stock(usuario_solicita_id);

CREATE SEQUENCE seq_transferencia_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE transferencia_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_transferencia_detalle_id'),
    transferencia_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    lote_id INTEGER NOT NULL,
    cantidad_solicitada INTEGER NOT NULL,
    cantidad_enviada INTEGER,
    cantidad_recibida INTEGER,
    diferencia INTEGER DEFAULT 0,
    motivo_diferencia VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_transferencia_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_transf_det_cabecera FOREIGN KEY (transferencia_id) REFERENCES transferencias_stock(transferencia_id),
    CONSTRAINT fk_transf_det_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_transf_det_lote FOREIGN KEY (lote_id) REFERENCES lotes(lote_id),
    CONSTRAINT chk_transf_det_cantidad CHECK (cantidad_solicitada > 0)
);

CREATE INDEX idx_transf_det_transferencia ON transferencia_detalle(transferencia_id);
CREATE INDEX idx_transf_det_producto ON transferencia_detalle(producto_id);
CREATE INDEX idx_transf_det_lote ON transferencia_detalle(lote_id);

CREATE SEQUENCE seq_ordenes_compra_id START WITH 1 INCREMENT BY 1;

CREATE TABLE ordenes_compra (
    orden_compra_id INTEGER NOT NULL DEFAULT nextval('seq_ordenes_compra_id'),
    numero_orden VARCHAR(50) NOT NULL UNIQUE,
    fecha_orden TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_requerida DATE NOT NULL,
    proveedor_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    tipo_orden VARCHAR(2) NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    tipo_cambio DECIMAL(10, 4) DEFAULT 1.0000,
    subtotal DECIMAL(12, 2) NOT NULL DEFAULT 0,
    descuento DECIMAL(12, 2) DEFAULT 0,
    igv DECIMAL(12, 2) NOT NULL DEFAULT 0,
    total DECIMAL(12, 2) NOT NULL DEFAULT 0,
    forma_pago VARCHAR(2) NOT NULL,
    dias_credito INTEGER DEFAULT 0,
    fecha_vencimiento_pago DATE,
    usuario_solicita_id INTEGER NOT NULL,
    usuario_aprueba_id INTEGER,
    fecha_aprobacion TIMESTAMP,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_ordenes_compra PRIMARY KEY (orden_compra_id),
    CONSTRAINT fk_orden_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedores(proveedor_id),
    CONSTRAINT fk_orden_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_orden_solicita FOREIGN KEY (usuario_solicita_id) REFERENCES users(user_id),
    CONSTRAINT fk_orden_aprueba FOREIGN KEY (usuario_aprueba_id) REFERENCES users(user_id),
    CONSTRAINT chk_orden_tipo CHECK (tipo_orden IN ('01', '02', '03')),
    CONSTRAINT chk_orden_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_orden_estado CHECK (estado IN ('1', '2', '3', '4', '5', '9')),
    CONSTRAINT chk_orden_forma_pago CHECK (forma_pago IN ('01', '02', '03')),
    CONSTRAINT chk_orden_totales CHECK (total >= 0 AND subtotal >= 0)
);

CREATE INDEX idx_orden_numero ON ordenes_compra(numero_orden);
CREATE INDEX idx_orden_fecha ON ordenes_compra(fecha_orden DESC);
CREATE INDEX idx_orden_proveedor ON ordenes_compra(proveedor_id);
CREATE INDEX idx_orden_sucursal ON ordenes_compra(sucursal_id);
CREATE INDEX idx_orden_estado ON ordenes_compra(estado);
CREATE INDEX idx_orden_solicita ON ordenes_compra(usuario_solicita_id);
CREATE INDEX idx_orden_requerida ON ordenes_compra(fecha_requerida);

CREATE SEQUENCE seq_orden_compra_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE orden_compra_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_orden_compra_detalle_id'),
    orden_compra_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    cantidad INTEGER NOT NULL,
    precio_unitario DECIMAL(12, 4) NOT NULL,
    descuento_porcentaje DECIMAL(5, 2) DEFAULT 0,
    descuento_monto DECIMAL(12, 2) DEFAULT 0,
    subtotal DECIMAL(12, 2) NOT NULL,
    igv DECIMAL(12, 2) NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    cantidad_recibida INTEGER DEFAULT 0,
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_orden_compra_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_orden_det_cabecera FOREIGN KEY (orden_compra_id) REFERENCES ordenes_compra(orden_compra_id),
    CONSTRAINT fk_orden_det_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT chk_orden_det_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_orden_det_precio CHECK (precio_unitario >= 0),
    CONSTRAINT chk_orden_det_recibida CHECK (cantidad_recibida >= 0 AND cantidad_recibida <= cantidad)
);

CREATE INDEX idx_orden_det_orden ON orden_compra_detalle(orden_compra_id);
CREATE INDEX idx_orden_det_producto ON orden_compra_detalle(producto_id);

CREATE SEQUENCE seq_recepciones_compra_id START WITH 1 INCREMENT BY 1;

CREATE TABLE recepciones_compra (
    recepcion_id INTEGER NOT NULL DEFAULT nextval('seq_recepciones_compra_id'),
    numero_recepcion VARCHAR(50) NOT NULL UNIQUE,
    fecha_recepcion TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    orden_compra_id INTEGER,
    proveedor_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    tipo_documento VARCHAR(3) NOT NULL,
    serie_documento VARCHAR(10),
    numero_documento VARCHAR(20) NOT NULL,
    fecha_emision DATE NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    tipo_cambio DECIMAL(10, 4) DEFAULT 1.0000,
    subtotal DECIMAL(12, 2) NOT NULL,
    descuento DECIMAL(12, 2) DEFAULT 0,
    igv DECIMAL(12, 2) NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    guia_remision VARCHAR(50),
    fecha_guia DATE,
    usuario_recepciona_id INTEGER NOT NULL,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_recepciones_compra PRIMARY KEY (recepcion_id),
    CONSTRAINT fk_recepcion_orden FOREIGN KEY (orden_compra_id) REFERENCES ordenes_compra(orden_compra_id),
    CONSTRAINT fk_recepcion_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedores(proveedor_id),
    CONSTRAINT fk_recepcion_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_recepcion_usuario FOREIGN KEY (usuario_recepciona_id) REFERENCES users(user_id),
    CONSTRAINT uq_recepcion_documento UNIQUE (proveedor_id, tipo_documento, serie_documento, numero_documento),
    CONSTRAINT chk_recepcion_tipo_doc CHECK (tipo_documento IN ('001', '002', '003')),
    CONSTRAINT chk_recepcion_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_recepcion_estado CHECK (estado IN ('1', '2', '9'))
);

CREATE INDEX idx_recepcion_numero ON recepciones_compra(numero_recepcion);
CREATE INDEX idx_recepcion_fecha ON recepciones_compra(fecha_recepcion DESC);
CREATE INDEX idx_recepcion_orden ON recepciones_compra(orden_compra_id);
CREATE INDEX idx_recepcion_proveedor ON recepciones_compra(proveedor_id);
CREATE INDEX idx_recepcion_sucursal ON recepciones_compra(sucursal_id);
CREATE INDEX idx_recepcion_documento ON recepciones_compra(tipo_documento, serie_documento, numero_documento);
CREATE INDEX idx_recepcion_estado ON recepciones_compra(estado);

CREATE SEQUENCE seq_recepcion_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE recepcion_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_recepcion_detalle_id'),
    recepcion_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    numero_lote VARCHAR(50) NOT NULL,
    fecha_fabricacion DATE,
    fecha_vencimiento DATE NOT NULL,
    cantidad INTEGER NOT NULL,
    precio_unitario DECIMAL(12, 4) NOT NULL,
    descuento DECIMAL(12, 2) DEFAULT 0,
    subtotal DECIMAL(12, 2) NOT NULL,
    igv DECIMAL(12, 2) NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    ubicacion_id INTEGER,
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_recepcion_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_recep_det_cabecera FOREIGN KEY (recepcion_id) REFERENCES recepciones_compra(recepcion_id),
    CONSTRAINT fk_recep_det_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_recep_det_ubicacion FOREIGN KEY (ubicacion_id) REFERENCES ubicaciones_almacen(ubicacion_id),
    CONSTRAINT chk_recep_det_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_recep_det_precio CHECK (precio_unitario >= 0)
);

CREATE INDEX idx_recep_det_recepcion ON recepcion_detalle(recepcion_id);
CREATE INDEX idx_recep_det_producto ON recepcion_detalle(producto_id);
CREATE INDEX idx_recep_det_lote ON recepcion_detalle(numero_lote);

CREATE SEQUENCE seq_cuentas_por_pagar_id START WITH 1 INCREMENT BY 1;

CREATE TABLE cuentas_por_pagar (
    cuenta_pagar_id INTEGER NOT NULL DEFAULT nextval('seq_cuentas_por_pagar_id'),
    recepcion_id INTEGER NOT NULL,
    proveedor_id INTEGER NOT NULL,
    tipo_documento VARCHAR(3) NOT NULL,
    serie_documento VARCHAR(10),
    numero_documento VARCHAR(20) NOT NULL,
    fecha_emision DATE NOT NULL,
    fecha_vencimiento DATE NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    tipo_cambio DECIMAL(10, 4) DEFAULT 1.0000,
    monto_total DECIMAL(12, 2) NOT NULL,
    monto_pagado DECIMAL(12, 2) DEFAULT 0,
    saldo_pendiente DECIMAL(12, 2) NOT NULL,
    dias_vencidos INTEGER DEFAULT 0,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_cuentas_por_pagar PRIMARY KEY (cuenta_pagar_id),
    CONSTRAINT fk_cuenta_pagar_recepcion FOREIGN KEY (recepcion_id) REFERENCES recepciones_compra(recepcion_id),
    CONSTRAINT fk_cuenta_pagar_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedores(proveedor_id),
    CONSTRAINT uq_cuenta_pagar_doc UNIQUE (proveedor_id, tipo_documento, serie_documento, numero_documento),
    CONSTRAINT chk_cuenta_pagar_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_cuenta_pagar_estado CHECK (estado IN ('1', '2', '3', '9')),
    CONSTRAINT chk_cuenta_pagar_saldo CHECK (saldo_pendiente >= 0 AND monto_pagado >= 0 AND saldo_pendiente = monto_total - monto_pagado)
);

CREATE INDEX idx_cuenta_pagar_recepcion ON cuentas_por_pagar(recepcion_id);
CREATE INDEX idx_cuenta_pagar_proveedor ON cuentas_por_pagar(proveedor_id);
CREATE INDEX idx_cuenta_pagar_vencimiento ON cuentas_por_pagar(fecha_vencimiento);
CREATE INDEX idx_cuenta_pagar_estado ON cuentas_por_pagar(estado);
CREATE INDEX idx_cuenta_pagar_pendientes ON cuentas_por_pagar(proveedor_id, estado, fecha_vencimiento);

CREATE SEQUENCE seq_pagos_proveedores_id START WITH 1 INCREMENT BY 1;

CREATE TABLE pagos_proveedores (
    pago_id INTEGER NOT NULL DEFAULT nextval('seq_pagos_proveedores_id'),
    numero_pago VARCHAR(50) NOT NULL UNIQUE,
    fecha_pago TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    proveedor_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    tipo_cambio DECIMAL(10, 4) DEFAULT 1.0000,
    monto_total DECIMAL(12, 2) NOT NULL,
    medio_pago VARCHAR(2) NOT NULL,
    banco VARCHAR(100),
    numero_operacion VARCHAR(50),
    fecha_operacion DATE,
    cuenta_bancaria VARCHAR(50),
    usuario_registra_id INTEGER NOT NULL,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_pagos_proveedores PRIMARY KEY (pago_id),
    CONSTRAINT fk_pago_prov_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedores(proveedor_id),
    CONSTRAINT fk_pago_prov_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_pago_prov_usuario FOREIGN KEY (usuario_registra_id) REFERENCES users(user_id),
    CONSTRAINT chk_pago_prov_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_pago_prov_medio CHECK (medio_pago IN ('01', '02', '03', '04', '05')),
    CONSTRAINT chk_pago_prov_estado CHECK (estado IN ('1', '9')),
    CONSTRAINT chk_pago_prov_monto CHECK (monto_total > 0)
);

CREATE INDEX idx_pago_prov_numero ON pagos_proveedores(numero_pago);
CREATE INDEX idx_pago_prov_fecha ON pagos_proveedores(fecha_pago DESC);
CREATE INDEX idx_pago_prov_proveedor ON pagos_proveedores(proveedor_id);
CREATE INDEX idx_pago_prov_sucursal ON pagos_proveedores(sucursal_id);
CREATE INDEX idx_pago_prov_estado ON pagos_proveedores(estado);

CREATE SEQUENCE seq_pago_proveedor_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE pago_proveedor_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_pago_proveedor_detalle_id'),
    pago_id INTEGER NOT NULL,
    cuenta_pagar_id INTEGER NOT NULL,
    monto_aplicado DECIMAL(12, 2) NOT NULL,
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_pago_proveedor_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_pago_det_pago FOREIGN KEY (pago_id) REFERENCES pagos_proveedores(pago_id),
    CONSTRAINT fk_pago_det_cuenta FOREIGN KEY (cuenta_pagar_id) REFERENCES cuentas_por_pagar(cuenta_pagar_id),
    CONSTRAINT chk_pago_det_monto CHECK (monto_aplicado > 0)
);

CREATE INDEX idx_pago_det_pago ON pago_proveedor_detalle(pago_id);
CREATE INDEX idx_pago_det_cuenta ON pago_proveedor_detalle(cuenta_pagar_id);

CREATE SEQUENCE seq_caja_id START WITH 1 INCREMENT BY 1;

CREATE TABLE caja (
    caja_id INTEGER NOT NULL DEFAULT nextval('seq_caja_id'),
    sucursal_id INTEGER NOT NULL,
    numero_caja VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    tipo_caja VARCHAR(1) NOT NULL,
    usuario_responsable_id INTEGER,
    fecha_apertura TIMESTAMP,
    fecha_cierre TIMESTAMP,
    monto_inicial DECIMAL(12, 2),
    monto_final DECIMAL(12, 2),
    monto_calculado DECIMAL(12, 2),
    diferencia DECIMAL(12, 2),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_caja PRIMARY KEY (caja_id),
    CONSTRAINT fk_caja_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_caja_usuario FOREIGN KEY (usuario_responsable_id) REFERENCES users(user_id),
    CONSTRAINT uq_caja UNIQUE (sucursal_id, numero_caja),
    CONSTRAINT chk_caja_tipo CHECK (tipo_caja IN ('1', '2')),
    CONSTRAINT chk_caja_estado CHECK (estado IN ('1', '2', '3', '9'))
);

CREATE INDEX idx_caja_sucursal ON caja(sucursal_id);
CREATE INDEX idx_caja_numero ON caja(numero_caja);
CREATE INDEX idx_caja_usuario ON caja(usuario_responsable_id);
CREATE INDEX idx_caja_estado ON caja(estado);
CREATE INDEX idx_caja_apertura ON caja(fecha_apertura DESC);
CREATE INDEX idx_caja_activa ON caja(sucursal_id, estado, usuario_responsable_id);

CREATE SEQUENCE seq_movimientos_caja_id START WITH 1 INCREMENT BY 1;

CREATE TABLE movimientos_caja (
    movimiento_caja_id INTEGER NOT NULL DEFAULT nextval('seq_movimientos_caja_id'),
    caja_id INTEGER NOT NULL,
    tipo_movimiento VARCHAR(2) NOT NULL,
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    tipo_operacion VARCHAR(1) NOT NULL,
    monto DECIMAL(12, 2) NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    tipo_cambio DECIMAL(10, 4) DEFAULT 1.0000,
    medio_pago VARCHAR(2) NOT NULL,
    numero_operacion VARCHAR(50),
    referencia VARCHAR(200),
    concepto VARCHAR(500) NOT NULL,
    venta_id INTEGER,
    usuario_responsable_id INTEGER NOT NULL,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_movimientos_caja PRIMARY KEY (movimiento_caja_id),
    CONSTRAINT fk_mov_caja_caja FOREIGN KEY (caja_id) REFERENCES caja(caja_id),
    CONSTRAINT fk_mov_caja_usuario FOREIGN KEY (usuario_responsable_id) REFERENCES users(user_id),
    CONSTRAINT chk_mov_caja_tipo CHECK (tipo_movimiento IN ('01', '02', '03', '04', '05')),
    CONSTRAINT chk_mov_caja_operacion CHECK (tipo_operacion IN ('I', 'E')),
    CONSTRAINT chk_mov_caja_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_mov_caja_medio CHECK (medio_pago IN ('01', '02', '03', '04', '05', '06', '07')),
    CONSTRAINT chk_mov_caja_estado CHECK (estado IN ('1', '9')),
    CONSTRAINT chk_mov_caja_monto CHECK (monto > 0)
);

CREATE INDEX idx_mov_caja_caja ON movimientos_caja(caja_id);
CREATE INDEX idx_mov_caja_fecha ON movimientos_caja(fecha_movimiento DESC);
CREATE INDEX idx_mov_caja_tipo ON movimientos_caja(tipo_movimiento);
CREATE INDEX idx_mov_caja_operacion ON movimientos_caja(tipo_operacion);
CREATE INDEX idx_mov_caja_venta ON movimientos_caja(venta_id);
CREATE INDEX idx_mov_caja_usuario ON movimientos_caja(usuario_responsable_id);

CREATE SEQUENCE seq_ventas_id START WITH 1 INCREMENT BY 1;

CREATE TABLE ventas (
    venta_id INTEGER NOT NULL DEFAULT nextval('seq_ventas_id'),
    numero_venta VARCHAR(50) NOT NULL UNIQUE,
    fecha_venta TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sucursal_id INTEGER NOT NULL,
    caja_id INTEGER NOT NULL,
    tipo_comprobante VARCHAR(3) NOT NULL,
    serie VARCHAR(10) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    cliente_id INTEGER,
    tipo_cliente VARCHAR(1) NOT NULL DEFAULT '1',
    tipo_documento_cliente VARCHAR(1),
    numero_documento_cliente VARCHAR(20),
    nombre_cliente VARCHAR(300),
    direccion_cliente VARCHAR(500),
    email_cliente VARCHAR(100),
    receta_id INTEGER,
    tipo_venta VARCHAR(1) NOT NULL DEFAULT '1',
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    tipo_cambio DECIMAL(10, 4) DEFAULT 1.0000,
    subtotal DECIMAL(12, 2) NOT NULL,
    descuento_global DECIMAL(12, 2) DEFAULT 0,
    igv DECIMAL(12, 2) NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    redondeo DECIMAL(12, 2) DEFAULT 0,
    monto_pagado DECIMAL(12, 2) NOT NULL,
    vuelto DECIMAL(12, 2) DEFAULT 0,
    usuario_vende_id INTEGER NOT NULL,
    farmaceutico_id INTEGER,
    forma_pago VARCHAR(2) NOT NULL DEFAULT '01',
    es_delivery BOOLEAN DEFAULT FALSE,
    direccion_entrega VARCHAR(500),
    costo_delivery DECIMAL(12, 2) DEFAULT 0,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    fecha_anulacion TIMESTAMP,
    motivo_anulacion VARCHAR(500),
    usuario_anula_id INTEGER,
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_ventas PRIMARY KEY (venta_id),
    CONSTRAINT fk_venta_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_venta_caja FOREIGN KEY (caja_id) REFERENCES caja(caja_id),
    CONSTRAINT fk_venta_cliente FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    CONSTRAINT fk_venta_usuario FOREIGN KEY (usuario_vende_id) REFERENCES users(user_id),
    CONSTRAINT fk_venta_farmaceutico FOREIGN KEY (farmaceutico_id) REFERENCES empleados(empleado_id),
    CONSTRAINT fk_venta_anula FOREIGN KEY (usuario_anula_id) REFERENCES users(user_id),
    CONSTRAINT uq_venta_comprobante UNIQUE (sucursal_id, tipo_comprobante, serie, numero),
    CONSTRAINT chk_venta_tipo_comprobante CHECK (tipo_comprobante IN ('001', '003', '007', '999')),
    CONSTRAINT chk_venta_tipo_cliente CHECK (tipo_cliente IN ('1', '2')),
    CONSTRAINT chk_venta_tipo_venta CHECK (tipo_venta IN ('1', '2', '3')),
    CONSTRAINT chk_venta_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_venta_forma_pago CHECK (forma_pago IN ('01', '02', '03')),
    CONSTRAINT chk_venta_estado CHECK (estado IN ('1', '2', '9')),
    CONSTRAINT chk_venta_totales CHECK (total > 0 AND subtotal >= 0)
);

CREATE INDEX idx_venta_numero ON ventas(numero_venta);
CREATE INDEX idx_venta_fecha ON ventas(fecha_venta DESC);
CREATE INDEX idx_venta_sucursal ON ventas(sucursal_id);
CREATE INDEX idx_venta_caja ON ventas(caja_id);
CREATE INDEX idx_venta_comprobante ON ventas(tipo_comprobante, serie, numero);
CREATE INDEX idx_venta_cliente ON ventas(cliente_id);
CREATE INDEX idx_venta_usuario ON ventas(usuario_vende_id);
CREATE INDEX idx_venta_estado ON ventas(estado);
CREATE INDEX idx_venta_tipo ON ventas(tipo_venta);
CREATE INDEX idx_venta_documento_cliente ON ventas(tipo_documento_cliente, numero_documento_cliente);

CREATE SEQUENCE seq_venta_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE venta_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_venta_detalle_id'),
    venta_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    lote_id INTEGER NOT NULL,
    cantidad INTEGER NOT NULL,
    precio_unitario DECIMAL(12, 4) NOT NULL,
    descuento_porcentaje DECIMAL(5, 2) DEFAULT 0,
    descuento_monto DECIMAL(12, 2) DEFAULT 0,
    subtotal DECIMAL(12, 2) NOT NULL,
    igv DECIMAL(12, 2) NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    costo_unitario DECIMAL(12, 4),
    margen_utilidad DECIMAL(12, 2),
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_venta_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_venta_det_venta FOREIGN KEY (venta_id) REFERENCES ventas(venta_id),
    CONSTRAINT fk_venta_det_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_venta_det_lote FOREIGN KEY (lote_id) REFERENCES lotes(lote_id),
    CONSTRAINT chk_venta_det_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_venta_det_precio CHECK (precio_unitario >= 0)
);

CREATE INDEX idx_venta_det_venta ON venta_detalle(venta_id);
CREATE INDEX idx_venta_det_producto ON venta_detalle(producto_id);
CREATE INDEX idx_venta_det_lote ON venta_detalle(lote_id);

CREATE SEQUENCE seq_venta_pago_id START WITH 1 INCREMENT BY 1;

CREATE TABLE venta_pago (
    pago_id INTEGER NOT NULL DEFAULT nextval('seq_venta_pago_id'),
    venta_id INTEGER NOT NULL,
    medio_pago VARCHAR(2) NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    tipo_cambio DECIMAL(10, 4) DEFAULT 1.0000,
    monto DECIMAL(12, 2) NOT NULL,
    banco VARCHAR(100),
    numero_operacion VARCHAR(50),
    numero_tarjeta VARCHAR(20),
    numero_autorizacion VARCHAR(50),
    fecha_operacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_venta_pago PRIMARY KEY (pago_id),
    CONSTRAINT fk_venta_pago_venta FOREIGN KEY (venta_id) REFERENCES ventas(venta_id),
    CONSTRAINT chk_venta_pago_medio CHECK (medio_pago IN ('01', '02', '03', '04', '05', '06', '07')),
    CONSTRAINT chk_venta_pago_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_venta_pago_estado CHECK (estado IN ('1', '9')),
    CONSTRAINT chk_venta_pago_monto CHECK (monto > 0)
);

CREATE INDEX idx_venta_pago_venta ON venta_pago(venta_id);
CREATE INDEX idx_venta_pago_medio ON venta_pago(medio_pago);
CREATE INDEX idx_venta_pago_fecha ON venta_pago(fecha_operacion DESC);

CREATE SEQUENCE seq_recetas_medicas_id START WITH 1 INCREMENT BY 1;

CREATE TABLE recetas_medicas (
    receta_id INTEGER NOT NULL DEFAULT nextval('seq_recetas_medicas_id'),
    numero_receta VARCHAR(50) NOT NULL UNIQUE,
    fecha_receta DATE NOT NULL,
    tipo_receta VARCHAR(1) NOT NULL,
    cliente_id INTEGER NOT NULL,
    medico_nombre VARCHAR(200) NOT NULL,
    medico_cmp VARCHAR(20),
    medico_especialidad VARCHAR(100),
    institucion VARCHAR(200),
    diagnostico VARCHAR(500),
    cie10 VARCHAR(20),
    observaciones_medicas VARCHAR(1000),
    fecha_validacion TIMESTAMP,
    farmaceutico_valida_id INTEGER,
    estado_validacion VARCHAR(1) DEFAULT '1',
    observaciones_validacion VARCHAR(500),
    es_controlado BOOLEAN DEFAULT FALSE,
    fecha_dispensacion TIMESTAMP,
    farmaceutico_dispensa_id INTEGER,
    venta_id INTEGER,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_recetas_medicas PRIMARY KEY (receta_id),
    CONSTRAINT fk_receta_cliente FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    CONSTRAINT fk_receta_valida FOREIGN KEY (farmaceutico_valida_id) REFERENCES empleados(empleado_id),
    CONSTRAINT fk_receta_dispensa FOREIGN KEY (farmaceutico_dispensa_id) REFERENCES empleados(empleado_id),
    CONSTRAINT fk_receta_venta FOREIGN KEY (venta_id) REFERENCES ventas(venta_id),
    CONSTRAINT chk_receta_tipo CHECK (tipo_receta IN ('1', '2', '3')),
    CONSTRAINT chk_receta_validacion CHECK (estado_validacion IN ('1', '2', '3')),
    CONSTRAINT chk_receta_estado CHECK (estado IN ('1', '2', '3', '9'))
);

CREATE INDEX idx_receta_numero ON recetas_medicas(numero_receta);
CREATE INDEX idx_receta_fecha ON recetas_medicas(fecha_receta DESC);
CREATE INDEX idx_receta_cliente ON recetas_medicas(cliente_id);
CREATE INDEX idx_receta_medico ON recetas_medicas(medico_cmp);
CREATE INDEX idx_receta_estado ON recetas_medicas(estado);
CREATE INDEX idx_receta_validacion ON recetas_medicas(estado_validacion);
CREATE INDEX idx_receta_venta ON recetas_medicas(venta_id);

CREATE SEQUENCE seq_receta_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE receta_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_receta_detalle_id'),
    receta_id INTEGER NOT NULL,
    producto_id INTEGER,
    nombre_medicamento VARCHAR(300) NOT NULL,
    concentracion VARCHAR(100),
    forma_farmaceutica VARCHAR(100),
    cantidad_prescrita INTEGER NOT NULL,
    cantidad_dispensada INTEGER DEFAULT 0,
    dosis VARCHAR(200),
    frecuencia VARCHAR(200),
    duracion VARCHAR(100),
    via_administracion VARCHAR(100),
    indicaciones VARCHAR(500),
    es_sustituido BOOLEAN DEFAULT FALSE,
    producto_sustituido_id INTEGER,
    motivo_sustitucion VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_receta_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_receta_det_receta FOREIGN KEY (receta_id) REFERENCES recetas_medicas(receta_id),
    CONSTRAINT fk_receta_det_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_receta_det_sustituido FOREIGN KEY (producto_sustituido_id) REFERENCES productos(producto_id),
    CONSTRAINT chk_receta_det_cantidad CHECK (cantidad_prescrita > 0),
    CONSTRAINT chk_receta_det_dispensada CHECK (cantidad_dispensada >= 0 AND cantidad_dispensada <= cantidad_prescrita)
);

CREATE INDEX idx_receta_det_receta ON receta_detalle(receta_id);
CREATE INDEX idx_receta_det_producto ON receta_detalle(producto_id);

CREATE SEQUENCE seq_comprobantes_electronicos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE comprobantes_electronicos (
    comprobante_id INTEGER NOT NULL DEFAULT nextval('seq_comprobantes_electronicos_id'),
    venta_id INTEGER NOT NULL,
    tipo_comprobante VARCHAR(3) NOT NULL,
    serie VARCHAR(10) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    fecha_emision TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ruc_emisor VARCHAR(11) NOT NULL,
    razon_social_emisor VARCHAR(200) NOT NULL,
    tipo_documento_receptor VARCHAR(1) NOT NULL,
    numero_documento_receptor VARCHAR(20) NOT NULL,
    razon_social_receptor VARCHAR(300) NOT NULL,
    monto_total DECIMAL(12, 2) NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    xml_generado TEXT,
    xml_firmado TEXT,
    hash_cpe VARCHAR(200),
    fecha_envio_sunat TIMESTAMP,
    codigo_respuesta_sunat VARCHAR(10),
    descripcion_respuesta_sunat VARCHAR(500),
    cdr_sunat TEXT,
    pdf_generado TEXT,
    url_pdf VARCHAR(500),
    qr_code TEXT,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    intentos_envio INTEGER DEFAULT 0,
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_comprobantes_electronicos PRIMARY KEY (comprobante_id),
    CONSTRAINT fk_comp_elec_venta FOREIGN KEY (venta_id) REFERENCES ventas(venta_id),
    CONSTRAINT uq_comp_elec UNIQUE (tipo_comprobante, serie, numero),
    CONSTRAINT chk_comp_elec_tipo CHECK (tipo_comprobante IN ('001', '003', '007', '008')),
    CONSTRAINT chk_comp_elec_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_comp_elec_estado CHECK (estado IN ('1', '2', '3', '9'))
);

CREATE INDEX idx_comp_elec_venta ON comprobantes_electronicos(venta_id);
CREATE INDEX idx_comp_elec_comprobante ON comprobantes_electronicos(tipo_comprobante, serie, numero);
CREATE INDEX idx_comp_elec_fecha ON comprobantes_electronicos(fecha_emision DESC);
CREATE INDEX idx_comp_elec_receptor ON comprobantes_electronicos(tipo_documento_receptor, numero_documento_receptor);
CREATE INDEX idx_comp_elec_estado ON comprobantes_electronicos(estado);
CREATE INDEX idx_comp_elec_pendientes ON comprobantes_electronicos(estado, fecha_emision);

CREATE SEQUENCE seq_notas_credito_id START WITH 1 INCREMENT BY 1;

CREATE TABLE notas_credito (
    nota_credito_id INTEGER NOT NULL DEFAULT nextval('seq_notas_credito_id'),
    venta_id INTEGER NOT NULL,
    comprobante_afectado_id INTEGER NOT NULL,
    tipo_nota VARCHAR(3) NOT NULL DEFAULT '007',
    serie VARCHAR(10) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    fecha_emision TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    tipo_documento_afectado VARCHAR(3) NOT NULL,
    serie_afectado VARCHAR(10) NOT NULL,
    numero_afectado VARCHAR(20) NOT NULL,
    motivo_tipo VARCHAR(2) NOT NULL,
    motivo_descripcion VARCHAR(500) NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    subtotal DECIMAL(12, 2) NOT NULL,
    igv DECIMAL(12, 2) NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    usuario_emite_id INTEGER NOT NULL,
    usuario_autoriza_id INTEGER,
    fecha_autorizacion TIMESTAMP,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_notas_credito PRIMARY KEY (nota_credito_id),
    CONSTRAINT fk_nota_cred_venta FOREIGN KEY (venta_id) REFERENCES ventas(venta_id),
    CONSTRAINT fk_nota_cred_comp FOREIGN KEY (comprobante_afectado_id) REFERENCES comprobantes_electronicos(comprobante_id),
    CONSTRAINT fk_nota_cred_usuario FOREIGN KEY (usuario_emite_id) REFERENCES users(user_id),
    CONSTRAINT fk_nota_cred_autoriza FOREIGN KEY (usuario_autoriza_id) REFERENCES users(user_id),
    CONSTRAINT uq_nota_credito UNIQUE (tipo_nota, serie, numero),
    CONSTRAINT chk_nota_cred_tipo CHECK (tipo_nota IN ('007')),
    CONSTRAINT chk_nota_cred_motivo CHECK (motivo_tipo IN ('01', '02', '03', '04', '05', '06', '07')),
    CONSTRAINT chk_nota_cred_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_nota_cred_estado CHECK (estado IN ('1', '2', '9'))
);

CREATE INDEX idx_nota_cred_venta ON notas_credito(venta_id);
CREATE INDEX idx_nota_cred_comprobante ON notas_credito(comprobante_afectado_id);
CREATE INDEX idx_nota_cred_serie_num ON notas_credito(serie, numero);
CREATE INDEX idx_nota_cred_fecha ON notas_credito(fecha_emision DESC);
CREATE INDEX idx_nota_cred_estado ON notas_credito(estado);

CREATE SEQUENCE seq_nota_credito_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE nota_credito_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_nota_credito_detalle_id'),
    nota_credito_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    cantidad INTEGER NOT NULL,
    precio_unitario DECIMAL(12, 4) NOT NULL,
    subtotal DECIMAL(12, 2) NOT NULL,
    igv DECIMAL(12, 2) NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_nota_credito_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_nota_cred_det_nota FOREIGN KEY (nota_credito_id) REFERENCES notas_credito(nota_credito_id),
    CONSTRAINT fk_nota_cred_det_prod FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT chk_nota_cred_det_cantidad CHECK (cantidad > 0)
);

CREATE INDEX idx_nota_cred_det_nota ON nota_credito_detalle(nota_credito_id);
CREATE INDEX idx_nota_cred_det_producto ON nota_credito_detalle(producto_id);

CREATE SEQUENCE seq_listas_precios_id START WITH 1 INCREMENT BY 1;

CREATE TABLE listas_precios (
    lista_precio_id INTEGER NOT NULL DEFAULT nextval('seq_listas_precios_id'),
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(500),
    tipo_lista VARCHAR(2) NOT NULL,
    prioridad SMALLINT NOT NULL DEFAULT 1,
    margen_utilidad DECIMAL(5, 2),
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    fecha_vigencia_desde DATE NOT NULL,
    fecha_vigencia_hasta DATE,
    aplica_descuento BOOLEAN DEFAULT FALSE,
    porcentaje_descuento DECIMAL(5, 2),
    es_lista_defecto BOOLEAN DEFAULT FALSE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_listas_precios PRIMARY KEY (lista_precio_id),
    CONSTRAINT chk_lista_tipo CHECK (tipo_lista IN ('01', '02', '03', '04', '05')),
    CONSTRAINT chk_lista_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_lista_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_lista_fechas CHECK (fecha_vigencia_hasta IS NULL OR fecha_vigencia_hasta >= fecha_vigencia_desde)
);

CREATE INDEX idx_lista_precio_codigo ON listas_precios(codigo);
CREATE INDEX idx_lista_precio_nombre ON listas_precios(nombre);
CREATE INDEX idx_lista_precio_tipo ON listas_precios(tipo_lista);
CREATE INDEX idx_lista_precio_vigencia ON listas_precios(fecha_vigencia_desde, fecha_vigencia_hasta);
CREATE INDEX idx_lista_precio_estado ON listas_precios(estado);

CREATE SEQUENCE seq_precio_producto_id START WITH 1 INCREMENT BY 1;

CREATE TABLE precio_producto (
    precio_id INTEGER NOT NULL DEFAULT nextval('seq_precio_producto_id'),
    lista_precio_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    sucursal_id INTEGER,
    precio DECIMAL(12, 4) NOT NULL,
    precio_minimo DECIMAL(12, 4),
    precio_maximo DECIMAL(12, 4),
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    fecha_vigencia_desde DATE NOT NULL,
    fecha_vigencia_hasta DATE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_precio_producto PRIMARY KEY (precio_id),
    CONSTRAINT fk_precio_lista FOREIGN KEY (lista_precio_id) REFERENCES listas_precios(lista_precio_id),
    CONSTRAINT fk_precio_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_precio_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT chk_precio_moneda CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT chk_precio_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_precio_valor CHECK (precio > 0),
    CONSTRAINT chk_precio_rango CHECK (precio_minimo IS NULL OR precio_maximo IS NULL OR precio_minimo <= precio_maximo)
);

CREATE INDEX idx_precio_lista ON precio_producto(lista_precio_id);
CREATE INDEX idx_precio_producto ON precio_producto(producto_id);
CREATE INDEX idx_precio_sucursal ON precio_producto(sucursal_id);
CREATE INDEX idx_precio_vigencia ON precio_producto(fecha_vigencia_desde, fecha_vigencia_hasta);
CREATE INDEX idx_precio_activos ON precio_producto(producto_id, lista_precio_id, estado);

CREATE SEQUENCE seq_promociones_id START WITH 1 INCREMENT BY 1;

CREATE TABLE promociones (
    promocion_id INTEGER NOT NULL DEFAULT nextval('seq_promociones_id'),
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(200) NOT NULL,
    descripcion VARCHAR(1000),
    tipo_promocion VARCHAR(2) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    hora_inicio TIME,
    hora_fin TIME,
    dias_semana VARCHAR(20),
    aplica_todas_sucursales BOOLEAN DEFAULT TRUE,
    tipo_descuento VARCHAR(1) NOT NULL,
    valor_descuento DECIMAL(12, 4) NOT NULL,
    cantidad_minima INTEGER,
    monto_minimo_compra DECIMAL(12, 2),
    limite_uso_total INTEGER,
    limite_uso_cliente INTEGER,
    usos_realizados INTEGER DEFAULT 0,
    prioridad SMALLINT DEFAULT 1,
    es_acumulable BOOLEAN DEFAULT FALSE,
    requiere_codigo BOOLEAN DEFAULT FALSE,
    codigo_promocional VARCHAR(50),
    imagen_url VARCHAR(500),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(1000),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_promociones PRIMARY KEY (promocion_id),
    CONSTRAINT chk_promo_tipo CHECK (tipo_promocion IN ('01', '02', '03', '04', '05')),
    CONSTRAINT chk_promo_tipo_desc CHECK (tipo_descuento IN ('P', 'M')),
    CONSTRAINT chk_promo_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_promo_fechas CHECK (fecha_fin >= fecha_inicio)
);

CREATE INDEX idx_promo_codigo ON promociones(codigo);
CREATE INDEX idx_promo_nombre ON promociones(nombre);
CREATE INDEX idx_promo_tipo ON promociones(tipo_promocion);
CREATE INDEX idx_promo_vigencia ON promociones(fecha_inicio, fecha_fin);
CREATE INDEX idx_promo_estado ON promociones(estado);
CREATE INDEX idx_promo_activas ON promociones(estado, fecha_inicio, fecha_fin);

CREATE SEQUENCE seq_promocion_detalle_id START WITH 1 INCREMENT BY 1;

CREATE TABLE promocion_detalle (
    detalle_id INTEGER NOT NULL DEFAULT nextval('seq_promocion_detalle_id'),
    promocion_id INTEGER NOT NULL,
    tipo_aplicacion VARCHAR(1) NOT NULL,
    producto_id INTEGER,
    categoria_id INTEGER,
    cantidad_requerida INTEGER,
    producto_bonificacion_id INTEGER,
    cantidad_bonificacion INTEGER,
    descuento_especifico DECIMAL(12, 4),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_promocion_detalle PRIMARY KEY (detalle_id),
    CONSTRAINT fk_promo_det_promocion FOREIGN KEY (promocion_id) REFERENCES promociones(promocion_id),
    CONSTRAINT fk_promo_det_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_promo_det_categoria FOREIGN KEY (categoria_id) REFERENCES categorias(categoria_id),
    CONSTRAINT fk_promo_det_bonif FOREIGN KEY (producto_bonificacion_id) REFERENCES productos(producto_id),
    CONSTRAINT chk_promo_det_tipo CHECK (tipo_aplicacion IN ('P', 'C'))
);

CREATE INDEX idx_promo_det_promocion ON promocion_detalle(promocion_id);
CREATE INDEX idx_promo_det_producto ON promocion_detalle(producto_id);
CREATE INDEX idx_promo_det_categoria ON promocion_detalle(categoria_id);

CREATE SEQUENCE seq_promocion_sucursal_id START WITH 1 INCREMENT BY 1;

CREATE TABLE promocion_sucursal (
    promocion_sucursal_id INTEGER NOT NULL DEFAULT nextval('seq_promocion_sucursal_id'),
    promocion_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_promocion_sucursal PRIMARY KEY (promocion_sucursal_id),
    CONSTRAINT fk_promo_suc_promocion FOREIGN KEY (promocion_id) REFERENCES promociones(promocion_id),
    CONSTRAINT fk_promo_suc_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT uq_promo_sucursal UNIQUE (promocion_id, sucursal_id)
);

CREATE INDEX idx_promo_suc_promocion ON promocion_sucursal(promocion_id);
CREATE INDEX idx_promo_suc_sucursal ON promocion_sucursal(sucursal_id);

CREATE SEQUENCE seq_parametros_sistema_id START WITH 1 INCREMENT BY 1;

CREATE TABLE parametros_sistema (
    parametro_id INTEGER NOT NULL DEFAULT nextval('seq_parametros_sistema_id'),
    codigo VARCHAR(50) NOT NULL UNIQUE,
    nombre VARCHAR(200) NOT NULL,
    descripcion VARCHAR(500),
    categoria VARCHAR(50) NOT NULL,
    tipo_dato VARCHAR(20) NOT NULL,
    valor VARCHAR(500) NOT NULL,
    valor_defecto VARCHAR(500),
    es_editable BOOLEAN DEFAULT TRUE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_parametros_sistema PRIMARY KEY (parametro_id),
    CONSTRAINT chk_param_tipo CHECK (tipo_dato IN ('STRING', 'INTEGER', 'DECIMAL', 'BOOLEAN', 'DATE')),
    CONSTRAINT chk_param_estado CHECK (estado IN ('1', '0'))
);

CREATE INDEX idx_param_codigo ON parametros_sistema(codigo);
CREATE INDEX idx_param_categoria ON parametros_sistema(categoria);
CREATE INDEX idx_param_estado ON parametros_sistema(estado);

CREATE SEQUENCE seq_series_documentos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE series_documentos (
    serie_id INTEGER NOT NULL DEFAULT nextval('seq_series_documentos_id'),
    sucursal_id INTEGER NOT NULL,
    tipo_comprobante VARCHAR(3) NOT NULL,
    serie VARCHAR(10) NOT NULL,
    numero_actual INTEGER NOT NULL DEFAULT 0,
    numero_inicio INTEGER NOT NULL DEFAULT 1,
    numero_fin INTEGER NOT NULL,
    es_serie_defecto BOOLEAN DEFAULT FALSE,
    es_electronico BOOLEAN DEFAULT TRUE,
    fecha_activacion DATE NOT NULL,
    fecha_desactivacion DATE,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_series_documentos PRIMARY KEY (serie_id),
    CONSTRAINT fk_serie_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT uq_serie UNIQUE (sucursal_id, tipo_comprobante, serie),
    CONSTRAINT chk_serie_tipo CHECK (tipo_comprobante IN ('001', '003', '007', '008', '999')),
    CONSTRAINT chk_serie_estado CHECK (estado IN ('1', '0')),
    CONSTRAINT chk_serie_numeros CHECK (numero_actual >= numero_inicio AND numero_actual <= numero_fin AND numero_inicio < numero_fin)
);

CREATE INDEX idx_serie_sucursal ON series_documentos(sucursal_id);
CREATE INDEX idx_serie_tipo ON series_documentos(tipo_comprobante);
CREATE INDEX idx_serie_serie ON series_documentos(serie);
CREATE INDEX idx_serie_defecto ON series_documentos(sucursal_id, tipo_comprobante, es_serie_defecto);
CREATE INDEX idx_serie_activas ON series_documentos(sucursal_id, estado);

CREATE SEQUENCE seq_tipos_cambio_id START WITH 1 INCREMENT BY 1;

CREATE TABLE tipos_cambio (
    tipo_cambio_id INTEGER NOT NULL DEFAULT nextval('seq_tipos_cambio_id'),
    fecha DATE NOT NULL UNIQUE,
    moneda_origen VARCHAR(3) NOT NULL DEFAULT 'USD',
    moneda_destino VARCHAR(3) NOT NULL DEFAULT 'PEN',
    tipo_cambio_compra DECIMAL(10, 4) NOT NULL,
    tipo_cambio_venta DECIMAL(10, 4) NOT NULL,
    fuente VARCHAR(50),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by VARCHAR(12),
    updated_at TIMESTAMP,
    CONSTRAINT pk_tipos_cambio PRIMARY KEY (tipo_cambio_id),
    CONSTRAINT chk_tc_monedas CHECK (moneda_origen IN ('USD', 'EUR') AND moneda_destino = 'PEN'),
    CONSTRAINT chk_tc_valores CHECK (tipo_cambio_compra > 0 AND tipo_cambio_venta > 0),
    CONSTRAINT chk_tc_estado CHECK (estado IN ('1', '0'))
);

CREATE INDEX idx_tc_fecha ON tipos_cambio(fecha DESC);
CREATE INDEX idx_tc_monedas ON tipos_cambio(moneda_origen, moneda_destino);
CREATE INDEX idx_tc_activos ON tipos_cambio(fecha, estado);

CREATE SEQUENCE seq_alertas_vencimientos_id START WITH 1 INCREMENT BY 1;

CREATE TABLE alertas_vencimientos (
    alerta_id INTEGER NOT NULL DEFAULT nextval('seq_alertas_vencimientos_id'),
    tipo_alerta VARCHAR(2) NOT NULL DEFAULT '01',
    producto_id INTEGER NOT NULL,
    lote_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    fecha_vencimiento DATE NOT NULL,
    dias_para_vencer INTEGER NOT NULL,
    cantidad_stock INTEGER NOT NULL,
    fecha_alerta TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    usuario_revisa_id INTEGER,
    fecha_revision TIMESTAMP,
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    observaciones VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_alertas_vencimientos PRIMARY KEY (alerta_id),
    CONSTRAINT fk_alerta_venc_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_alerta_venc_lote FOREIGN KEY (lote_id) REFERENCES lotes(lote_id),
    CONSTRAINT fk_alerta_venc_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_alerta_venc_usuario FOREIGN KEY (usuario_revisa_id) REFERENCES users(user_id),
    CONSTRAINT chk_alerta_venc_tipo CHECK (tipo_alerta IN ('01', '02', '03')),
    CONSTRAINT chk_alerta_venc_estado CHECK (estado IN ('1', '2', '3'))
);

CREATE INDEX idx_alerta_venc_producto ON alertas_vencimientos(producto_id);
CREATE INDEX idx_alerta_venc_lote ON alertas_vencimientos(lote_id);
CREATE INDEX idx_alerta_venc_sucursal ON alertas_vencimientos(sucursal_id);
CREATE INDEX idx_alerta_venc_fecha ON alertas_vencimientos(fecha_vencimiento);
CREATE INDEX idx_alerta_venc_estado ON alertas_vencimientos(estado);
CREATE INDEX idx_alerta_venc_pendientes ON alertas_vencimientos(estado, sucursal_id, fecha_vencimiento);

CREATE SEQUENCE seq_alertas_stock_minimo_id START WITH 1 INCREMENT BY 1;

CREATE TABLE alertas_stock_minimo (
    alerta_id INTEGER NOT NULL DEFAULT nextval('seq_alertas_stock_minimo_id'),
    producto_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    stock_actual INTEGER NOT NULL,
    stock_minimo INTEGER NOT NULL,
    punto_reorden INTEGER NOT NULL,
    diferencia INTEGER NOT NULL,
    fecha_alerta TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    usuario_revisa_id INTEGER,
    fecha_revision TIMESTAMP,
    accion_tomada VARCHAR(500),
    estado VARCHAR(1) NOT NULL DEFAULT '1',
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_alertas_stock_minimo PRIMARY KEY (alerta_id),
    CONSTRAINT fk_alerta_stock_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT fk_alerta_stock_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT fk_alerta_stock_usuario FOREIGN KEY (usuario_revisa_id) REFERENCES users(user_id),
    CONSTRAINT chk_alerta_stock_estado CHECK (estado IN ('1', '2', '3'))
);

CREATE INDEX idx_alerta_stock_producto ON alertas_stock_minimo(producto_id);
CREATE INDEX idx_alerta_stock_sucursal ON alertas_stock_minimo(sucursal_id);
CREATE INDEX idx_alerta_stock_fecha ON alertas_stock_minimo(fecha_alerta DESC);
CREATE INDEX idx_alerta_stock_estado ON alertas_stock_minimo(estado);
CREATE INDEX idx_alerta_stock_pendientes ON alertas_stock_minimo(estado, sucursal_id);

CREATE SEQUENCE seq_auditoria_operaciones_id START WITH 1 INCREMENT BY 1;

CREATE TABLE auditoria_operaciones (
    auditoria_id INTEGER NOT NULL DEFAULT nextval('seq_auditoria_operaciones_id'),
    tabla VARCHAR(100) NOT NULL,
    operacion VARCHAR(20) NOT NULL,
    registro_id VARCHAR(50) NOT NULL,
    fecha_operacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    usuario_id INTEGER NOT NULL,
    sucursal_id INTEGER,
    ip_address VARCHAR(50),
    datos_anteriores TEXT,
    datos_nuevos TEXT,
    campos_modificados VARCHAR(1000),
    motivo VARCHAR(500),
    created_by VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_auditoria_operaciones PRIMARY KEY (auditoria_id),
    CONSTRAINT fk_audit_op_usuario FOREIGN KEY (usuario_id) REFERENCES users(user_id),
    CONSTRAINT fk_audit_op_sucursal FOREIGN KEY (sucursal_id) REFERENCES sucursales(sucursal_id),
    CONSTRAINT chk_audit_op_operacion CHECK (operacion IN ('INSERT', 'UPDATE', 'DELETE', 'SELECT'))
);

CREATE INDEX idx_audit_op_tabla ON auditoria_operaciones(tabla);
CREATE INDEX idx_audit_op_fecha ON auditoria_operaciones(fecha_operacion DESC);
CREATE INDEX idx_audit_op_usuario ON auditoria_operaciones(usuario_id);
CREATE INDEX idx_audit_op_registro ON auditoria_operaciones(tabla, registro_id);
CREATE INDEX idx_audit_op_operacion ON auditoria_operaciones(operacion, fecha_operacion DESC);

INSERT INTO parametros_sistema (codigo, nombre, descripcion, categoria, tipo_dato, valor, valor_defecto, es_editable, estado, created_by) VALUES
('IGV_PORCENTAJE', 'Porcentaje de IGV', 'Porcentaje de IGV aplicable a ventas', 'IMPUESTOS', 'DECIMAL', '18.00', '18.00', TRUE, '1', 'SYSTEM'),
('MONEDA_BASE', 'Moneda Base del Sistema', 'Moneda principal para operaciones', 'GENERAL', 'STRING', 'PEN', 'PEN', FALSE, '1', 'SYSTEM'),
('DIAS_ALERTA_VENCIMIENTO', 'Días para Alerta de Vencimiento', 'Días antes del vencimiento para generar alerta', 'INVENTARIO', 'INTEGER', '90', '90', TRUE, '1', 'SYSTEM'),
('PERMITE_VENTA_SIN_STOCK', 'Permite Venta sin Stock', 'Permitir ventas aunque no haya stock disponible', 'VENTAS', 'BOOLEAN', 'false', 'false', TRUE, '1', 'SYSTEM'),
('REDONDEO_AUTOMATICO', 'Redondeo Automático', 'Aplicar redondeo automático en ventas', 'VENTAS', 'BOOLEAN', 'true', 'true', TRUE, '1', 'SYSTEM'),
('DIAS_CREDITO_DEFECTO', 'Días de Crédito por Defecto', 'Días de crédito predeterminados para clientes', 'VENTAS', 'INTEGER', '30', '30', TRUE, '1', 'SYSTEM'),
('REQUIERE_AUTORIZACION_DESCUENTO', 'Requiere Autorización para Descuentos', 'Los descuentos mayores requieren autorización', 'VENTAS', 'BOOLEAN', 'true', 'true', TRUE, '1', 'SYSTEM'),
('PORCENTAJE_DESCUENTO_MAXIMO', 'Porcentaje Máximo de Descuento', 'Descuento máximo sin autorización', 'VENTAS', 'DECIMAL', '10.00', '10.00', TRUE, '1', 'SYSTEM');



