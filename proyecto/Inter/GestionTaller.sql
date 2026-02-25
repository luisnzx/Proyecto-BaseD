--  Script MySQL - Adaptado desde SQL Server
--  Proyecto Intermodular 1º DAM

-- ============================================================

-- Crear base de datos (si no existe)
CREATE DATABASE IF NOT EXISTS GestionTaller
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE GestionTaller;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
-- ELIMINACIÓN DE TABLAS (en orden inverso por FK)
-- ============================================================
DROP TABLE IF EXISTS analisis_maquinas;
DROP TABLE IF EXISTS tareas_proyecto;
DROP TABLE IF EXISTS proyectos_gantt;
DROP TABLE IF EXISTS horarios_trabajo;
DROP TABLE IF EXISTS pedidos_detalle;
DROP TABLE IF EXISTS pedidos_compra;
DROP TABLE IF EXISTS archivos_adjuntos;
DROP TABLE IF EXISTS incidencias;
DROP TABLE IF EXISTS tareas_ejecutadas;
DROP TABLE IF EXISTS ejecuciones_mantenimiento;
DROP TABLE IF EXISTS ordenes_trabajo;
DROP TABLE IF EXISTS maquinas_piezas;
DROP TABLE IF EXISTS piezas_repuesto;
DROP TABLE IF EXISTS tareas_herramientas;
DROP TABLE IF EXISTS herramientas;
DROP TABLE IF EXISTS tareas_mantenimiento;
DROP TABLE IF EXISTS planes_mantenimiento;
DROP TABLE IF EXISTS gamas_mantenimiento;
DROP TABLE IF EXISTS maquinas;
DROP TABLE IF EXISTS proveedores_maquinas;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS definiciones;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- TABLA DE DEFINICIONES (catálogo de valores para ENUMs)
-- ============================================================
CREATE TABLE definiciones (
    id_definicion   INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    categoria       VARCHAR(50)    NOT NULL,
    codigo          VARCHAR(50)    NOT NULL,
    descripcion     VARCHAR(200)   NOT NULL,
    orden_visual    INT            NOT NULL DEFAULT 0,
    activo          TINYINT(1)     NOT NULL DEFAULT 1,
    UNIQUE KEY uq_definicion (categoria, codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 1. TABLA: usuarios
-- ============================================================
CREATE TABLE usuarios (
    id_usuario      INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100)   NOT NULL,
    apellidos       VARCHAR(150)   NOT NULL,
    email           VARCHAR(200)   NOT NULL UNIQUE,
    password_hash   VARCHAR(255)   NOT NULL,
    rol             VARCHAR(20)    NOT NULL,
    activo          TINYINT(1)     NOT NULL DEFAULT 1,
    fecha_creacion  DATETIME       NOT NULL DEFAULT NOW(),
    ultimo_acceso   DATETIME       NULL,
    CONSTRAINT CK_usuarios_rol CHECK (rol IN ('administrador','responsable','tecnico','lector'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 2. TABLA: proveedores_maquinas
-- ============================================================
CREATE TABLE proveedores_maquinas (
    id_proveedor    INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(200)   NOT NULL,
    contacto        VARCHAR(150)   NULL,
    telefono        VARCHAR(20)    NULL,
    email           VARCHAR(200)   NULL,
    direccion       VARCHAR(300)   NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 3. TABLA: maquinas
-- ============================================================
CREATE TABLE maquinas (
    id_maquina      INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(200)   NOT NULL,
    tipo            VARCHAR(100)   NOT NULL,
    numero_serie    VARCHAR(100)   NULL UNIQUE,
    ubicacion       VARCHAR(200)   NULL,
    fabricante      VARCHAR(150)   NULL,
    fecha_compra    DATE           NULL,
    estado          VARCHAR(30)    NOT NULL DEFAULT 'disponible',
    qr_code         VARCHAR(100)   NULL UNIQUE,
    proveedor_id    INT            NULL,
    activa          TINYINT(1)     NOT NULL DEFAULT 1,
    fecha_registro  DATETIME       NOT NULL DEFAULT NOW(),
    CONSTRAINT CK_maquinas_estado CHECK (estado IN
        ('disponible','en_mantenimiento','en_espera','necesita_material','averia','desactivada')),
    CONSTRAINT FK_maquinas_proveedor FOREIGN KEY (proveedor_id)
        REFERENCES proveedores_maquinas(id_proveedor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 4. TABLA: gamas_mantenimiento
-- ============================================================
CREATE TABLE gamas_mantenimiento (
    id_gama             INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nombre              VARCHAR(200)   NOT NULL,
    tipo_mantenimiento  VARCHAR(20)    NOT NULL,
    tipo_gama           VARCHAR(20)    NOT NULL,
    descripcion         TEXT           NULL,
    CONSTRAINT CK_gamas_tipo_mant CHECK (tipo_mantenimiento IN ('preventivo','correctivo','predictivo')),
    CONSTRAINT CK_gamas_tipo_gama CHECK (tipo_gama IN ('neumatico','electrico','mecanico'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 5. TABLA: planes_mantenimiento
-- ============================================================
CREATE TABLE planes_mantenimiento (
    id_plan             INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_maquina          INT            NOT NULL,
    id_gama             INT            NOT NULL,
    id_frecuencia       INT            NOT NULL,
    horas_intervalo     INT            NULL,
    id_dificultad       INT            NOT NULL,
    duracion_estimada   INT            NULL,
    activo              TINYINT(1)     NOT NULL DEFAULT 1,
    fecha_creacion      DATETIME       NOT NULL DEFAULT NOW(),
    CONSTRAINT FK_planes_maquina    FOREIGN KEY (id_maquina)    REFERENCES maquinas(id_maquina),
    CONSTRAINT FK_planes_gama       FOREIGN KEY (id_gama)       REFERENCES gamas_mantenimiento(id_gama),
    CONSTRAINT FK_planes_frecuencia FOREIGN KEY (id_frecuencia) REFERENCES definiciones(id_definicion),
    CONSTRAINT FK_planes_dificultad FOREIGN KEY (id_dificultad) REFERENCES definiciones(id_definicion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 6. TABLA: tareas_mantenimiento
-- ============================================================
CREATE TABLE tareas_mantenimiento (
    id_tarea                INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_plan                 INT            NOT NULL,
    descripcion             VARCHAR(500)   NOT NULL,
    orden                   INT            NOT NULL,
    instrucciones_detalladas TEXT           NULL,
    requiere_epi            TINYINT(1)     NOT NULL DEFAULT 0,
    epis_necesarios         VARCHAR(500)   NULL,
    reglas_seguridad        TEXT           NULL,
    reglas_medio_ambiente   TEXT           NULL,
    CONSTRAINT FK_tareas_plan FOREIGN KEY (id_plan) REFERENCES planes_mantenimiento(id_plan)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 7. TABLA: herramientas
-- ============================================================
CREATE TABLE herramientas (
    id_herramienta  INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(200)   NOT NULL,
    tipo            VARCHAR(100)   NULL,
    codigo_interno  VARCHAR(50)    NULL UNIQUE,
    estado          VARCHAR(20)    NOT NULL DEFAULT 'disponible',
    ubicacion       VARCHAR(200)   NULL,
    activa          TINYINT(1)     NOT NULL DEFAULT 1,
    CONSTRAINT CK_herramientas_estado CHECK (estado IN
        ('disponible','en_uso','en_reparacion','no_disponible'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 8. TABLA: tareas_herramientas (N:M)
-- ============================================================
CREATE TABLE tareas_herramientas (
    id_tarea            INT            NOT NULL,
    id_herramienta      INT            NOT NULL,
    cantidad_necesaria  INT            NOT NULL DEFAULT 1,
    PRIMARY KEY (id_tarea, id_herramienta),
    CONSTRAINT FK_th_tarea       FOREIGN KEY (id_tarea)       REFERENCES tareas_mantenimiento(id_tarea),
    CONSTRAINT FK_th_herramienta FOREIGN KEY (id_herramienta) REFERENCES herramientas(id_herramienta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 9. TABLA: piezas_repuesto
-- ============================================================
CREATE TABLE piezas_repuesto (
    id_pieza            INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    codigo_proveedor    VARCHAR(100)   NULL,
    codigo_interno      VARCHAR(100)   NULL UNIQUE,
    nombre              VARCHAR(300)   NOT NULL,
    descripcion         TEXT           NULL,
    stock_actual        INT            NOT NULL DEFAULT 0,
    stock_minimo        INT            NOT NULL DEFAULT 0,
    stock_maximo        INT            NULL,
    precio_unitario     DECIMAL(10,2)  NULL,
    ubicacion_almacen   VARCHAR(200)   NULL,
    id_proveedor        INT            NULL,
    CONSTRAINT FK_piezas_proveedor FOREIGN KEY (id_proveedor)
        REFERENCES proveedores_maquinas(id_proveedor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 10. TABLA: maquinas_piezas (N:M)
-- ============================================================
CREATE TABLE maquinas_piezas (
    id_maquina  INT NOT NULL,
    id_pieza    INT NOT NULL,
    PRIMARY KEY (id_maquina, id_pieza),
    CONSTRAINT FK_mp_maquina FOREIGN KEY (id_maquina) REFERENCES maquinas(id_maquina),
    CONSTRAINT FK_mp_pieza   FOREIGN KEY (id_pieza)   REFERENCES piezas_repuesto(id_pieza)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 11. TABLA: ordenes_trabajo
-- ============================================================
CREATE TABLE ordenes_trabajo (
    id_orden            INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_maquina          INT            NOT NULL,
    id_plan             INT            NULL,
    id_tipo             INT            NOT NULL,
    id_estado           INT            NOT NULL,
    id_prioridad        INT            NOT NULL,
    id_rol_asignado     INT            NULL,
    fecha_programada    DATE           NULL,
    fecha_inicio        DATETIME       NULL,
    fecha_finalizacion  DATETIME       NULL,
    tiempo_estimado     INT            NULL,
    tiempo_real         INT            NULL,
    observaciones       TEXT           NULL,
    CONSTRAINT FK_ordenes_maquina    FOREIGN KEY (id_maquina)        REFERENCES maquinas(id_maquina),
    CONSTRAINT FK_ordenes_plan       FOREIGN KEY (id_plan)           REFERENCES planes_mantenimiento(id_plan),
    CONSTRAINT FK_ordenes_tipo       FOREIGN KEY (id_tipo)           REFERENCES definiciones(id_definicion),
    CONSTRAINT FK_ordenes_estado     FOREIGN KEY (id_estado)         REFERENCES definiciones(id_definicion),
    CONSTRAINT FK_ordenes_prioridad  FOREIGN KEY (id_prioridad)      REFERENCES definiciones(id_definicion),
    CONSTRAINT FK_ordenes_rol        FOREIGN KEY (id_rol_asignado)   REFERENCES definiciones(id_definicion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 12. TABLA: ejecuciones_mantenimiento
-- ============================================================
CREATE TABLE ejecuciones_mantenimiento (
    id_ejecucion    INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_orden        INT            NOT NULL,
    fecha_ejecucion DATE           NOT NULL,
    hora_inicio     TIME           NULL,
    hora_fin        TIME           NULL,
    id_tecnico      INT            NOT NULL,
    observaciones   TEXT           NULL,
    resultado       VARCHAR(20)    NOT NULL DEFAULT 'exitoso',
    CONSTRAINT CK_ejecuciones_resultado CHECK (resultado IN ('exitoso','con_incidencias','fallido')),
    CONSTRAINT FK_ejec_orden   FOREIGN KEY (id_orden)   REFERENCES ordenes_trabajo(id_orden),
    CONSTRAINT FK_ejec_tecnico FOREIGN KEY (id_tecnico) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 13. TABLA: tareas_ejecutadas
-- ============================================================
CREATE TABLE tareas_ejecutadas (
    id_tarea_ejecutada  INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_ejecucion        INT            NOT NULL,
    id_tarea            INT            NOT NULL,
    completada          TINYINT(1)     NOT NULL DEFAULT 0,
    observaciones       TEXT           NULL,
    tiempo_empleado     INT            NULL,
    CONSTRAINT FK_te_ejecucion FOREIGN KEY (id_ejecucion) REFERENCES ejecuciones_mantenimiento(id_ejecucion),
    CONSTRAINT FK_te_tarea     FOREIGN KEY (id_tarea)     REFERENCES tareas_mantenimiento(id_tarea)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 14. TABLA: incidencias
-- ============================================================
CREATE TABLE incidencias (
    id_incidencia       INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_maquina          INT            NOT NULL,
    id_usuario_reporta  INT            NOT NULL,
    fecha_reporte       DATETIME       NOT NULL DEFAULT NOW(),
    descripcion         TEXT           NOT NULL,
    tipo                VARCHAR(20)    NOT NULL,
    prioridad           VARCHAR(10)    NOT NULL DEFAULT 'media',
    estado              VARCHAR(15)    NOT NULL DEFAULT 'abierta',
    id_tecnico_asignado INT            NULL,
    fecha_resolucion    DATETIME       NULL,
    solucion_aplicada   TEXT           NULL,
    CONSTRAINT CK_incidencias_tipo     CHECK (tipo     IN ('averia','falta_material','anomalia','otro')),
    CONSTRAINT CK_incidencias_prioridad CHECK (prioridad IN ('baja','media','alta','critica')),
    CONSTRAINT CK_incidencias_estado   CHECK (estado   IN ('abierta','en_curso','resuelta','cerrada')),
    CONSTRAINT FK_inc_maquina   FOREIGN KEY (id_maquina)          REFERENCES maquinas(id_maquina),
    CONSTRAINT FK_inc_reporta   FOREIGN KEY (id_usuario_reporta)  REFERENCES usuarios(id_usuario),
    CONSTRAINT FK_inc_tecnico   FOREIGN KEY (id_tecnico_asignado) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 15. TABLA: archivos_adjuntos
-- ============================================================
CREATE TABLE archivos_adjuntos (
    id_archivo          INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tipo_referencia     VARCHAR(20)    NOT NULL,
    id_referencia       INT            NOT NULL,
    nombre_archivo      VARCHAR(300)   NOT NULL,
    ruta_archivo        VARCHAR(500)   NOT NULL,
    fecha_subida        DATETIME       NOT NULL DEFAULT NOW(),
    id_usuario_subida   INT            NOT NULL,
    CONSTRAINT CK_archivos_tipo_ref CHECK (tipo_referencia IN ('maquina','ejecucion','incidencia','orden')),
    CONSTRAINT FK_arch_usuario FOREIGN KEY (id_usuario_subida) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 16. TABLA: pedidos_compra
-- ============================================================
CREATE TABLE pedidos_compra (
    id_pedido               INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    fecha_pedido            DATE           NOT NULL DEFAULT (CURDATE()),
    id_proveedor            INT            NOT NULL,
    id_estado               INT            NOT NULL,
    fecha_entrega_esperada  DATE           NULL,
    fecha_entrega_real      DATE           NULL,
    observaciones           TEXT           NULL,
    CONSTRAINT FK_pedidos_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedores_maquinas(id_proveedor),
    CONSTRAINT FK_pedidos_estado    FOREIGN KEY (id_estado)    REFERENCES definiciones(id_definicion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 17. TABLA: pedidos_detalle
-- ============================================================
CREATE TABLE pedidos_detalle (
    id_detalle          INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_pedido           INT            NOT NULL,
    id_pieza            INT            NOT NULL,
    cantidad_solicitada INT            NOT NULL,
    cantidad_recibida   INT            NOT NULL DEFAULT 0,
    precio_unitario     DECIMAL(10,2)  NULL,
    CONSTRAINT FK_detalle_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos_compra(id_pedido),
    CONSTRAINT FK_detalle_pieza  FOREIGN KEY (id_pieza)  REFERENCES piezas_repuesto(id_pieza)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 18. TABLA: analisis_maquinas
-- ============================================================
CREATE TABLE analisis_maquinas (
    id_analisis     INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_maquina      INT            NOT NULL,
    id_ejecucion    INT            NULL,
    nombre_variable VARCHAR(100)   NOT NULL,
    valor           DECIMAL(10,4)  NOT NULL,
    unidad_medida   VARCHAR(50)    NULL,
    fecha_registro  DATETIME       NOT NULL DEFAULT NOW(),
    dentro_rango    TINYINT(1)     NOT NULL DEFAULT 1,
    CONSTRAINT FK_analisis_maquina   FOREIGN KEY (id_maquina)   REFERENCES maquinas(id_maquina),
    CONSTRAINT FK_analisis_ejecucion FOREIGN KEY (id_ejecucion) REFERENCES ejecuciones_mantenimiento(id_ejecucion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 19. TABLA: horarios_trabajo
-- ============================================================
CREATE TABLE horarios_trabajo (
    id_horario      INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100)   NOT NULL,
    hora_inicio     TIME           NOT NULL,
    hora_fin        TIME           NOT NULL,
    lunes           TINYINT(1)     NOT NULL DEFAULT 0,
    martes          TINYINT(1)     NOT NULL DEFAULT 0,
    miercoles       TINYINT(1)     NOT NULL DEFAULT 0,
    jueves          TINYINT(1)     NOT NULL DEFAULT 0,
    viernes         TINYINT(1)     NOT NULL DEFAULT 0,
    sabado          TINYINT(1)     NOT NULL DEFAULT 0,
    domingo         TINYINT(1)     NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 20. TABLA: proyectos_gantt
-- ============================================================
CREATE TABLE proyectos_gantt (
    id_proyecto     INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(300)   NOT NULL,
    descripcion     TEXT           NULL,
    fecha_inicio    DATE           NOT NULL,
    fecha_fin       DATE           NOT NULL,
    estado          VARCHAR(15)    NOT NULL DEFAULT 'planificado',
    id_responsable  INT            NOT NULL,
    CONSTRAINT CK_gantt_estado CHECK (estado IN ('planificado','en_curso','completado','cancelado')),
    CONSTRAINT FK_gantt_responsable FOREIGN KEY (id_responsable) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 21. TABLA: tareas_proyecto
-- ============================================================
CREATE TABLE tareas_proyecto (
    id_tarea_proyecto   INT            NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_proyecto         INT            NOT NULL,
    nombre              VARCHAR(300)   NOT NULL,
    descripcion         TEXT           NULL,
    fecha_inicio        DATE           NOT NULL,
    fecha_fin           DATE           NOT NULL,
    dependencias        VARCHAR(500)   NULL,
    id_responsable      INT            NOT NULL,
    progreso            TINYINT        NOT NULL DEFAULT 0,
    estado              VARCHAR(15)    NOT NULL DEFAULT 'planificado',
    CONSTRAINT CK_tareas_proy_progreso CHECK (progreso BETWEEN 0 AND 100),
    CONSTRAINT CK_tareas_proy_estado   CHECK (estado IN ('planificado','en_curso','completado','cancelado')),
    CONSTRAINT FK_tp_proyecto    FOREIGN KEY (id_proyecto)   REFERENCES proyectos_gantt(id_proyecto),
    CONSTRAINT FK_tp_responsable FOREIGN KEY (id_responsable) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
-- DATOS DE PRUEBA
-- ============================================================

-- DEFINICIONES
INSERT INTO definiciones (categoria, codigo, descripcion, orden_visual) VALUES
('ordenes_tipo',     'preventivo',         'Mantenimiento Preventivo',     1),
('ordenes_tipo',     'correctivo',         'Mantenimiento Correctivo',     2),
('ordenes_estado',   'pendiente',          'Pendiente',                    1),
('ordenes_estado',   'en_proceso',         'En Proceso',                   2),
('ordenes_estado',   'completada',         'Completada',                   3),
('ordenes_estado',   'cancelada',          'Cancelada',                    4),
('ordenes_estado',   'necesita_material',  'Necesita Material',            5),
('ordenes_prioridad','baja',               'Baja',                         1),
('ordenes_prioridad','media',              'Media',                        2),
('ordenes_prioridad','alta',               'Alta',                         3),
('ordenes_prioridad','urgente',            'Urgente',                      4),
('usuarios_rol',     'administrador',      'Administrador',                1),
('usuarios_rol',     'responsable',        'Responsable',                  2),
('usuarios_rol',     'tecnico',            'Técnico',                      3),
('usuarios_rol',     'lector',             'Lector',                       4),
('planes_frecuencia','diaria',             'Diaria',                       1),
('planes_frecuencia','semanal',            'Semanal',                      2),
('planes_frecuencia','mensual',            'Mensual',                      3),
('planes_frecuencia','trimestral',         'Trimestral',                   4),
('planes_frecuencia','semestral',          'Semestral',                    5),
('planes_frecuencia','anual',              'Anual',                        6),
('planes_frecuencia','por_horas',          'Por Horas',                    7),
('planes_dificultad','baja',              'Baja',                          1),
('planes_dificultad','media',             'Media',                         2),
('planes_dificultad','alta',              'Alta',                          3),
('pedidos_estado',   'borrador',           'Borrador',                     1),
('pedidos_estado',   'enviado',            'Enviado',                      2),
('pedidos_estado',   'recibido_parcial',   'Recibido Parcialmente',        3),
('pedidos_estado',   'recibido_completo',  'Recibido Completo',            4),
('pedidos_estado',   'cancelado',          'Cancelado',                    5);

-- USUARIOS
INSERT INTO usuarios (nombre, apellidos, email, password_hash, rol, activo) VALUES
('Admin',     'Sistema',        'admin@taller.com',      '$2b$10$hashadmin123',    'administrador', 1),
('Laura',     'Martínez Ruiz',  'laura@taller.com',      '$2b$10$hashlaura456',   'responsable',   1),
('Carlos',    'García López',   'carlos@taller.com',     '$2b$10$hashcarlos789',  'tecnico',       1),
('Marta',     'Sánchez Pérez',  'marta@taller.com',      '$2b$10$hashmarta012',   'tecnico',       1),
('Pedro',     'Fernández Gil',  'pedro@taller.com',      '$2b$10$hashpedro345',   'tecnico',       1),
('Ana',       'Torres Vidal',   'ana@taller.com',        '$2b$10$hashana678',     'lector',        1),
('Jorge',     'Díaz Moreno',    'jorge@taller.com',      '$2b$10$hashjorge901',   'tecnico',       0);

-- PROVEEDORES
INSERT INTO proveedores_maquinas (nombre, contacto, telefono, email, direccion) VALUES
('Maquinaria Ibérica S.L.',     'Juan Rodríguez',   '912345678', 'contacto@maqiber.es',    'Calle Industrial 12, Madrid'),
('TecnoMaq Europa',             'Sophie Müller',    '934567890', 'info@tecnomaq.eu',        'Polígono Sur 5, Barcelona'),
('Herramientas Del Norte S.A.', 'Mikel Etxebarria', '944123456', 'ventas@herdelnorte.com',  'Av. Metalurgia 8, Bilbao'),
('Repuestos FastParts',         'Carmen Delgado',   '963789012', 'pedidos@fastparts.es',    'Zona Logística 3, Valencia');

-- MÁQUINAS
INSERT INTO maquinas (nombre, tipo, numero_serie, ubicacion, fabricante, fecha_compra, estado, qr_code, proveedor_id, activa) VALUES
('Plegadora Hidráulica HPS-300',    'plegadora',    'SN-PLG-2019-001', 'Nave A - Sector 1',   'Amada',       '2019-03-15', 'disponible',          'QR-MAQ-001', 1, 1),
('Punzonadora CNC TruPunch 3000',   'punzonadora',  'SN-PUN-2020-002', 'Nave A - Sector 2',   'Trumpf',      '2020-07-22', 'en_mantenimiento',    'QR-MAQ-002', 2, 1),
('Torno CNC HAAS ST-20',            'torno',        'SN-TOR-2018-003', 'Nave B - Sector 1',   'Haas',        '2018-11-10', 'disponible',          'QR-MAQ-003', 2, 1),
('Fresadora CNC DMG Mori 635V',     'fresadora',    'SN-FRE-2021-004', 'Nave B - Sector 2',   'DMG Mori',    '2021-01-08', 'disponible',          'QR-MAQ-004', 1, 1),
('Compresor Atlas Copco GA15',      'compresor',    'SN-COM-2017-005', 'Sala de Compresores', 'Atlas Copco', '2017-06-30', 'disponible',          'QR-MAQ-005', 3, 1),
('Sierra de Cinta Beka-Mak',        'sierra',       'SN-SIE-2022-006', 'Nave A - Sector 3',   'Beka-Mak',    '2022-04-12', 'averia',              'QR-MAQ-006', 3, 1),
('Soldadora MIG Lincoln Electric',  'soldadora',    'SN-SOL-2020-007', 'Zona Soldadura',      'Lincoln',     '2020-09-01', 'disponible',          'QR-MAQ-007', 4, 1),
('Taladradora Columna Knuth',       'taladradora',  'SN-TAL-2016-008', 'Nave B - Sector 3',   'Knuth',       '2016-02-14', 'desactivada',         'QR-MAQ-008', 4, 0);

-- GAMAS DE MANTENIMIENTO
INSERT INTO gamas_mantenimiento (nombre, tipo_mantenimiento, tipo_gama, descripcion) VALUES
('Mantenimiento Neumático Preventivo', 'preventivo', 'neumatico', 'Revisión y mantenimiento de sistemas de aire comprimido'),
('Mantenimiento Eléctrico Preventivo', 'preventivo', 'electrico', 'Revisión de motores, cuadros eléctricos, sensores y cableado'),
('Mantenimiento Mecánico Preventivo',  'preventivo', 'mecanico',  'Revisión de rodamientos, transmisiones, lubricación y ajustes mecánicos'),
('Intervención Correctiva Mecánica',   'correctivo', 'mecanico',  'Reparación de fallos mecánicos detectados'),
('Intervención Correctiva Eléctrica',  'correctivo', 'electrico', 'Reparación de fallos eléctricos y electrónicos'),
('Diagnóstico Predictivo Vibración',   'predictivo', 'mecanico',  'Análisis de vibraciones para detección temprana de fallos');

-- PLANES DE MANTENIMIENTO
INSERT INTO planes_mantenimiento (id_maquina, id_gama, id_frecuencia, horas_intervalo, id_dificultad, duracion_estimada, activo) VALUES
(1, 3, 19, NULL, 25, 120, 1),
(1, 2, 20, NULL, 26, 180, 1),
(2, 1, 18, NULL, 24,  60, 1),
(2, 3, 23,  500, 26, 240, 1),
(3, 3, 19, NULL, 25, 150, 1),
(3, 2, 21, NULL, 26, 300, 1),
(4, 3, 19, NULL, 25, 120, 1),
(5, 1, 18, NULL, 24,  45, 1),
(5, 3, 22, NULL, 26, 480, 1),
(7, 2, 21, NULL, 25,  90, 1);

-- TAREAS DE MANTENIMIENTO - Plan 1
INSERT INTO tareas_mantenimiento (id_plan, descripcion, orden, instrucciones_detalladas, requiere_epi, epis_necesarios, reglas_seguridad) VALUES
(1, 'Inspección visual del bastidor y bancada', 1, 'Revisar visualmente toda la estructura.', 0, NULL, 'Máquina parada y bloqueada (LOTO).'),
(1, 'Lubricación de guías y husillos', 2, 'Aplicar grasa NLGI 2 en guías laterales y husillo central.', 1, 'Guantes nitrilo, gafas', 'Limpiar el exceso de grasa.'),
(1, 'Verificación del sistema hidráulico', 3, 'Comprobar nivel de aceite hidráulico. Presión: 180-200 bar.', 1, 'Guantes, gafas, ropa de trabajo', 'No aflojar conexiones con el sistema presurizado.'),
(1, 'Ajuste de topes y escuadras', 4, 'Verificar topes traseros. Tolerancia ± 0,05 mm.', 0, NULL, 'No poner manos bajo la viga.'),
(1, 'Limpieza general de la máquina', 5, 'Limpiar viruta, polvo y suciedad.', 1, 'Gafas, mascarilla FFP2', 'Presión máx. 3 bar.');

-- TAREAS DE MANTENIMIENTO - Plan 3
INSERT INTO tareas_mantenimiento (id_plan, descripcion, orden, instrucciones_detalladas, requiere_epi, epis_necesarios, reglas_seguridad) VALUES
(3, 'Purga del sistema neumático', 1, 'Abrir válvula de purga manual.', 1, 'Guantes, gafas', 'No dirigir el chorro hacia personas.'),
(3, 'Inspección de mangueras y racores', 2, 'Revisar mangueras en busca de rozaduras o fugas.', 0, NULL, 'Máquina en funcionamiento con precaución.'),
(3, 'Verificar presión de trabajo', 3, 'Comprobar manómetros: red 6 bar, trabajo 4,5 bar.', 0, NULL, 'No superar presión máxima.'),
(3, 'Lubricación unitaria de actuadores', 4, 'Verificar nivel de lubricador. Aceite ISO VG32.', 1, 'Guantes nitrilo', 'No mezclar tipos de aceite.');

-- HERRAMIENTAS
INSERT INTO herramientas (nombre, tipo, codigo_interno, estado, ubicacion, activa) VALUES
('Llave dinamométrica 10-100 Nm',        'llave',       'HER-001', 'disponible',   'Armario A - Cajón 1',   1),
('Calibre digital Mitutoyo 150 mm',      'medicion',    'HER-002', 'disponible',   'Armario A - Cajón 2',   1),
('Pistola de grasa neumática',           'lubricacion', 'HER-003', 'disponible',   'Armario B - Estante 1', 1),
('Multímetro digital Fluke 117',         'electrico',   'HER-004', 'disponible',   'Armario C - Cajón 1',   1),
('Vibrómetro portátil SKF CMAS 100-SL', 'medicion',    'HER-005', 'en_uso',       'Nave B',                1),
('Manguera de aire comprimido 10m',      'neumatico',   'HER-006', 'disponible',   'Zona Compresores',      1),
('Juego llaves Allen métrico',           'llave',       'HER-007', 'disponible',   'Armario A - Cajón 3',   1),
('Lámpara de inspección LED',            'inspeccion',  'HER-008', 'disponible',   'Armario D',             1),
('Analizador de redes eléctricas',       'electrico',   'HER-009', 'en_reparacion','Taller Eléctrico',      1),
('Bomba de vacío manual',                'neumatico',   'HER-010', 'disponible',   'Armario B - Estante 2', 1);

INSERT INTO tareas_herramientas (id_tarea, id_herramienta, cantidad_necesaria) VALUES
(2, 3, 1), (2, 8, 1), (3, 1, 1), (4, 2, 1), (4, 7, 1), (5, 6, 1), (6, 6, 1), (8, 4, 1);

-- PIEZAS DE REPUESTO
INSERT INTO piezas_repuesto (codigo_proveedor, codigo_interno, nombre, descripcion, stock_actual, stock_minimo, stock_maximo, precio_unitario, ubicacion_almacen, id_proveedor) VALUES
('AMADA-F023',  'PIE-001', 'Filtro aceite hidráulico plegadora',  'Filtro retorno 10 micras',        3, 2,  6,  45.50, 'Estante A1', 1),
('AMADA-S115',  'PIE-002', 'Sello hidráulico cilindro principal', 'Kit de juntas tóricas',            1, 2,  4,  78.00, 'Estante A1', 1),
('HAAS-BRG-12', 'PIE-003', 'Rodamiento FAG 6205-2RS torno',       'Rodamiento bolas ranura profunda', 6, 4, 10,  12.80, 'Estante B2', 2),
('HAAS-LUB-01', 'PIE-004', 'Aceite lubricante ISO VG68 5L',       'Aceite de guías para torno CNC',   2, 2,  8,  22.00, 'Estante B3', 2),
('ATLC-FIL-01', 'PIE-005', 'Filtro aire compresor Atlas GA15',    'Filtro aspiración compresor',      4, 2,  8,  35.00, 'Estante C1', 3),
('ATLC-SEP-01', 'PIE-006', 'Separador aceite-aire Atlas GA15',    'Cartucho separador',               1, 1,  3, 145.00, 'Estante C1', 3),
('TRMP-NOZ-05', 'PIE-007', 'Boquilla punzonado Trumpf 5mm',       'Boquilla punzonado estándar',     12, 6, 20,   8.50, 'Estante D1', 2),
('TRMP-STR-02', 'PIE-008', 'Extractor punzón Trumpf',             'Muelle extractor de punzón',       8, 4, 15,  18.20, 'Estante D1', 2),
('GEN-GREA-01', 'PIE-009', 'Grasa NLGI 2 cartucho 400g',          'Grasa multiusos',                  5, 3, 10,   6.90, 'Estante E1', 4),
('GEN-FUSE-16', 'PIE-010', 'Fusible cerámico 16A 250V',           'Fusible cartucho cerámico',       30,10, 50,   0.85, 'Estante F1', 4);

INSERT INTO maquinas_piezas (id_maquina, id_pieza) VALUES
(1, 1), (1, 2), (1, 9), (2, 7), (2, 8), (3, 3), (3, 4), (3, 9), (4, 9), (5, 5), (5, 6);

-- ÓRDENES DE TRABAJO
INSERT INTO ordenes_trabajo (id_maquina, id_plan, id_tipo, id_estado, id_prioridad, id_rol_asignado, fecha_programada, fecha_inicio, fecha_finalizacion, tiempo_estimado, tiempo_real, observaciones) VALUES
(1, 1, 1, 5,  9,  15, '2025-01-10', '2025-01-10 08:00', '2025-01-10 10:15', 120, 135, 'Mantenimiento mensual realizado correctamente.'),
(2, 3, 1, 5,  8,  15, '2025-01-13', '2025-01-13 07:30', '2025-01-13 08:20',  60,  50, 'Revisión neumática sin incidencias.'),
(1, 1, 1, 5,  9,  15, '2025-02-10', '2025-02-10 08:00', '2025-02-10 10:30', 120, 150, 'Se sustituyó el filtro hidráulico.'),
(6, NULL, 2, 4, 11, 15, '2025-02-15', '2025-02-15 11:00', NULL, 180, NULL, 'Sierra parada por rotura de la cinta.'),
(2, 4, 1, 3,  10, 15, '2025-03-01', NULL, NULL, 240, NULL, 'Pendiente programación.'),
(3, 5, 1, 4,  9,  15, '2025-02-20', '2025-02-20 09:00', NULL, 150, NULL, 'En curso, pendiente ajuste guías.'),
(5, 8, 1, 5,  8,  15, '2025-01-06', '2025-01-06 07:00', '2025-01-06 07:50',  45,  48, 'Purga semanal compresor OK.'),
(4, 7, 1, 7,  10, 15, '2025-02-18', '2025-02-18 08:30', NULL, 120, NULL, 'Falta grasa NLGI 2.');

-- EJECUCIONES DE MANTENIMIENTO
INSERT INTO ejecuciones_mantenimiento (id_orden, fecha_ejecucion, hora_inicio, hora_fin, id_tecnico, observaciones, resultado) VALUES
(1, '2025-01-10', '08:00', '10:15', 3, 'Fuga menor sellada con cinta PTFE.', 'con_incidencias'),
(2, '2025-01-13', '07:30', '08:20', 4, 'Revisión neumática completa OK.', 'exitoso'),
(3, '2025-02-10', '08:00', '10:30', 3, 'Sustitución filtro aceite hidráulico.', 'exitoso'),
(7, '2025-01-06', '07:00', '07:50', 5, 'Purga condensados: 250ml.', 'exitoso');

-- TAREAS EJECUTADAS
INSERT INTO tareas_ejecutadas (id_ejecucion, id_tarea, completada, observaciones, tiempo_empleado) VALUES
(1, 1, 1, 'Bastidor sin anomalías.', 15),
(1, 2, 1, 'Grasa aplicada en 4 puntos.', 25),
(1, 3, 1, 'Fuga menor detectada y sellada.', 40),
(1, 4, 1, 'Topes ajustados. Desviación: 0,03 mm.', 30),
(1, 5, 1, 'Limpieza completa.', 25),
(2, 6, 1, 'Condensados purgados.', 10),
(2, 7, 1, 'Mangueras en buen estado.', 15),
(2, 8, 1, 'Presión red 6,1 bar.', 10),
(2, 9, 1, 'Nivel lubricador al 80%.', 15),
(3, 1, 1, NULL, 15),
(3, 2, 1, NULL, 25),
(3, 3, 1, 'Filtro hidráulico sustituido.', 50),
(3, 4, 1, NULL, 30),
(3, 5, 1, NULL, 30);

-- INCIDENCIAS
INSERT INTO incidencias (id_maquina, id_usuario_reporta, descripcion, tipo, prioridad, estado, id_tecnico_asignado, fecha_resolucion, solucion_aplicada) VALUES
(6, 5, 'Sierra parada. Cinta rota.', 'averia', 'critica', 'en_curso', 5, NULL, NULL),
(2, 3, 'Ruido anormal en cabezal punzonado.', 'anomalia', 'alta', 'en_curso', 3, NULL, NULL),
(4, 4, 'Stock grasa NLGI 2 bajo mínimo.', 'falta_material', 'media', 'abierta', NULL, NULL, NULL),
(1, 3, 'Fuga leve en racor hidráulico.', 'anomalia', 'baja', 'resuelta', 3, '2025-01-25', 'Sustituido racor hidráulico 1/4".'),
(3, 4, 'Torno no alcanza velocidad programada.', 'averia', 'alta', 'cerrada', 5, '2025-02-05', 'Reinicio variador de frecuencia.');

-- ARCHIVOS ADJUNTOS
INSERT INTO archivos_adjuntos (tipo_referencia, id_referencia, nombre_archivo, ruta_archivo, id_usuario_subida) VALUES
('maquina',    1, 'Manual_Amada_HPS300.pdf',           '/archivos/maquinas/1/Manual_Amada_HPS300.pdf',           1),
('maquina',    2, 'Manual_TruPunch3000_ES.pdf',         '/archivos/maquinas/2/Manual_TruPunch3000_ES.pdf',        1),
('ejecucion',  1, 'foto_fuga_hidraulica_ene.jpg',       '/archivos/ejecuciones/1/foto_fuga_hidraulica_ene.jpg',   3),
('ejecucion',  3, 'foto_cambio_filtro_feb.jpg',         '/archivos/ejecuciones/3/foto_cambio_filtro_feb.jpg',     3),
('incidencia', 1, 'foto_cinta_rota_sierra.jpg',         '/archivos/incidencias/1/foto_cinta_rota_sierra.jpg',     5),
('incidencia', 5, 'informe_reparacion_torno.pdf',       '/archivos/incidencias/5/informe_reparacion_torno.pdf',   5),
('orden',      4, 'foto_cinta_rotura_detalle.jpg',      '/archivos/ordenes/4/foto_cinta_rotura_detalle.jpg',      5);

-- PEDIDOS DE COMPRA
INSERT INTO pedidos_compra (fecha_pedido, id_proveedor, id_estado, fecha_entrega_esperada, fecha_entrega_real, observaciones) VALUES
('2025-01-20', 1, 30, '2025-01-27', '2025-01-25', 'Pedido urgente plegadora.'),
('2025-02-16', 4, 28, '2025-02-23', NULL, 'Pedido grasa NLGI 2.'),
('2025-02-15', 3, 27, NULL, NULL, 'Pendiente aprobación.');

INSERT INTO pedidos_detalle (id_pedido, id_pieza, cantidad_solicitada, cantidad_recibida, precio_unitario) VALUES
(1, 1, 2, 2, 45.50), (1, 2, 1, 1, 32.50), (2, 9, 6, 0, 6.90), (3, 9, 4, 0, 6.90);

-- ANÁLISIS MÁQUINAS
INSERT INTO analisis_maquinas (id_maquina, id_ejecucion, nombre_variable, valor, unidad_medida, fecha_registro, dentro_rango) VALUES
(1, 1, 'presion_hidraulica', 192.50, 'bar',  '2025-01-10 09:00', 1),
(1, 1, 'temperatura_aceite',  48.20, '°C',   '2025-01-10 09:00', 1),
(1, 3, 'presion_hidraulica', 195.00, 'bar',  '2025-02-10 09:30', 1),
(1, 3, 'temperatura_aceite',  52.10, '°C',   '2025-02-10 09:30', 1),
(2, NULL,'presion_neumatica',  4.50, 'bar',  '2025-02-18 07:15', 1),
(5, 4, 'presion_red',          6.10, 'bar',  '2025-01-06 07:30', 1),
(5, 4, 'temperatura_descarga',78.30, '°C',   '2025-01-06 07:30', 1),
(3, NULL,'vibracion_eje',      2.80, 'mm/s', '2025-02-15 10:00', 1),
(6, NULL,'temperatura_motor',  95.00,'°C',   '2025-02-14 16:45', 0);

-- HORARIOS DE TRABAJO
INSERT INTO horarios_trabajo (nombre, hora_inicio, hora_fin, lunes, martes, miercoles, jueves, viernes, sabado, domingo) VALUES
('Turno Mañana',    '06:00', '14:00', 1, 1, 1, 1, 1, 0, 0),
('Turno Tarde',     '14:00', '22:00', 1, 1, 1, 1, 1, 0, 0),
('Turno Noche',     '22:00', '06:00', 1, 1, 1, 1, 1, 0, 0),
('Fines de Semana', '07:00', '19:00', 0, 0, 0, 0, 0, 1, 1);

-- PROYECTOS GANTT
INSERT INTO proyectos_gantt (nombre, descripcion, fecha_inicio, fecha_fin, estado, id_responsable) VALUES
('Revisión General Línea A', 'Mantenimiento mayor Nave A.', '2025-07-01', '2025-07-25', 'planificado', 2),
('Actualización Cuadros Eléctricos', 'Sustitución cuadros eléctricos Nave B.', '2025-04-01', '2025-05-15', 'planificado', 2);

INSERT INTO tareas_proyecto (id_proyecto, nombre, descripcion, fecha_inicio, fecha_fin, dependencias, id_responsable, progreso, estado) VALUES
(1, 'Planificación y materiales', 'Listar materiales y pedidos.', '2025-07-01', '2025-07-03', NULL, 2, 0, 'planificado'),
(1, 'Mantenimiento Plegadora', 'Revisión mayor HPS-300.', '2025-07-04', '2025-07-07', '[1]', 3, 0, 'planificado'),
(1, 'Mantenimiento Punzonadora', 'Revisión mayor TruPunch 3000.', '2025-07-08', '2025-07-11', '[2]', 4, 0, 'planificado'),
(1, 'Mantenimiento Sierra de Cinta', 'Sustitución cinta y rodamientos.', '2025-07-14', '2025-07-16', '[2]', 5, 0, 'planificado'),
(1, 'Pruebas y verificación final', 'Puesta en marcha y cierre.', '2025-07-21', '2025-07-25', '[3,4]', 2, 0, 'planificado'),
(2, 'Diseño y pedido de materiales', 'Esquema eléctrico y pedidos.', '2025-04-01', '2025-04-07', NULL, 2, 0, 'planificado'),
(2, 'Instalación Nave B Sector 1', 'Cuadro eléctrico torno y fresadora.', '2025-04-14', '2025-04-25', '[6]', 5, 0, 'planificado'),
(2, 'Instalación Nave B Sector 2', 'Cuadro eléctrico taladradora y soldadura.', '2025-04-28', '2025-05-09', '[7]', 5, 0, 'planificado'),
(2, 'Pruebas y legalización', 'Pruebas aislamiento y certificación.', '2025-05-12', '2025-05-15', '[7,8]', 2, 0, 'planificado');

-- VISTAS
CREATE OR REPLACE VIEW v_maquinas_detalle AS
SELECT m.id_maquina, m.nombre, m.tipo, m.numero_serie, m.ubicacion, m.fabricante, m.fecha_compra, m.estado, m.qr_code, m.activa, p.nombre AS proveedor
FROM maquinas m LEFT JOIN proveedores_maquinas p ON m.proveedor_id = p.id_proveedor;

CREATE OR REPLACE VIEW v_ordenes_activas AS
SELECT ot.id_orden, m.nombre AS maquina, m.ubicacion, dt.descripcion AS tipo, de.descripcion AS estado, dp.descripcion AS prioridad, dr.descripcion AS rol_asignado, ot.fecha_programada, ot.tiempo_estimado, ot.observaciones
FROM ordenes_trabajo ot
INNER JOIN maquinas m ON ot.id_maquina = m.id_maquina
LEFT JOIN definiciones dt ON ot.id_tipo = dt.id_definicion
LEFT JOIN definiciones de ON ot.id_estado = de.id_definicion
LEFT JOIN definiciones dp ON ot.id_prioridad = dp.id_definicion
LEFT JOIN definiciones dr ON ot.id_rol_asignado = dr.id_definicion
WHERE de.codigo IN ('pendiente','en_proceso','necesita_material');

CREATE OR REPLACE VIEW v_stock_alertas AS
SELECT p.id_pieza, p.codigo_interno, p.nombre, p.stock_actual, p.stock_minimo, p.stock_maximo, p.precio_unitario, p.ubicacion_almacen,
CASE WHEN p.stock_actual <= p.stock_minimo THEN 'ALERTA - REPONER' ELSE 'OK' END AS estado_stock, pr.nombre AS proveedor
FROM piezas_repuesto p LEFT JOIN proveedores_maquinas pr ON p.id_proveedor = pr.id_proveedor;

CREATE OR REPLACE VIEW v_incidencias_activas AS
SELECT i.id_incidencia, m.nombre AS maquina, m.ubicacion, i.tipo, i.prioridad, i.estado, i.fecha_reporte, i.descripcion,
CONCAT(ur.nombre, ' ', ur.apellidos) AS reportado_por, CONCAT(ut.nombre, ' ', ut.apellidos) AS tecnico_asignado
FROM incidencias i
INNER JOIN maquinas m ON i.id_maquina = m.id_maquina
INNER JOIN usuarios ur ON i.id_usuario_reporta = ur.id_usuario
LEFT JOIN usuarios ut ON i.id_tecnico_asignado = ut.id_usuario
WHERE i.estado IN ('abierta','en_curso');

CREATE OR REPLACE VIEW v_historial_mantenimientos AS
SELECT m.nombre AS maquina, dt.descripcion AS tipo_orden, dp.descripcion AS prioridad, ot.fecha_programada, em.fecha_ejecucion, em.hora_inicio, em.hora_fin, em.resultado,
CONCAT(u.nombre, ' ', u.apellidos) AS tecnico, em.observaciones
FROM ejecuciones_mantenimiento em
INNER JOIN ordenes_trabajo ot ON em.id_orden = ot.id_orden
INNER JOIN maquinas m ON ot.id_maquina = m.id_maquina
INNER JOIN usuarios u ON em.id_tecnico = u.id_usuario
LEFT JOIN definiciones dt ON ot.id_tipo = dt.id_definicion
LEFT JOIN definiciones dp ON ot.id_prioridad = dp.id_definicion;

SELECT 'Base de datos GestionTaller (MySQL) creada con éxito.' AS resultado;
