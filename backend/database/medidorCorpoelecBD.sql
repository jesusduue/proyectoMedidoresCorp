-- =====================================================================
-- SISTEMA DE GESTIÓN DE MEDIDORES - CORPOELEC
-- Base de datos unificada y comentada para MySQL 5.7+ / MariaDB
-- Reemplaza a: corpoelec_sistema.sql, medidores_corpoelec.sql,
--              cambios_para_importar*.sql y medidorescorpoelecBD.sql
-- =====================================================================

DROP DATABASE IF EXISTS corpoelec_medidores;
CREATE DATABASE corpoelec_medidores
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE corpoelec_medidores;

-- =====================================================================
-- 1. CIAU  (Centro de Atención Integral - cada uno tiene su página)
-- =====================================================================
CREATE TABLE ciau (
  id     INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL UNIQUE   -- 'La Fría', 'Coloncito'
) ENGINE=InnoDB;

-- =====================================================================
-- 2. CIRCUITOS  (para la totalización CIAU → Circuito)
-- =====================================================================
CREATE TABLE circuitos (
  id       INT AUTO_INCREMENT PRIMARY KEY,
  id_ciau  INT NOT NULL,
  nombre   VARCHAR(100) NOT NULL,
  FOREIGN KEY (id_ciau) REFERENCES ciau(id)
) ENGINE=InnoDB;

-- =====================================================================
-- 3. TARIFAS SIGECOM  (catálogo: residencial por bloques y comercial)
-- =====================================================================
CREATE TABLE tarifas (
  id                 INT AUTO_INCREMENT PRIMARY KEY,
  codigo             VARCHAR(20) NOT NULL UNIQUE,   -- 'RES-SOC', 'COM-GEN'
  nombre             VARCHAR(100) NOT NULL,
  tipo               ENUM('residencial','comercial') NOT NULL,
  cargo_fijo         DECIMAL(12,2) DEFAULT 0,       -- Bs/mes
  precio_kwh         DECIMAL(12,4) DEFAULT 0,       -- Bs/kWh
  cargo_demanda      DECIMAL(12,2) DEFAULT 0,       -- Bs/kW (solo comercial)
  subsidio_porcentaje DECIMAL(5,2) DEFAULT 0,       -- % subsidio estatal
  vigente_desde      DATE NULL,
  activa             TINYINT(1) DEFAULT 1
) ENGINE=InnoDB;

-- =====================================================================
-- 4. UNIDADES DE LECTURA  (CICNOR-ITIN, TAN, RUTA, SECTOR, DÍA TOMA)
-- =====================================================================
CREATE TABLE unidades_lectura (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  cicnor           VARCHAR(100) NOT NULL,   -- 'CCA22002' (UN. LECT.)
  itin             VARCHAR(50)  NULL,       -- ITIN 6/1
  tan              VARCHAR(50)  NULL,       -- TAN 64010
  ruta             VARCHAR(100) NOT NULL,   -- RUTA 703-B
  sector           VARCHAR(150) NULL,       -- DIRECCION/SECTOR
  direccion        VARCHAR(255) NULL,
  dia_toma_lectura INT NULL,                -- 1..31 (día programado)
  id_ciau          INT NOT NULL,
  id_circuito      INT NULL,
  titulo_original  VARCHAR(255) NULL,       -- título tal como venía en el archivo
  archivo_origen   VARCHAR(255) NULL,
  FOREIGN KEY (id_ciau)     REFERENCES ciau(id),
  FOREIGN KEY (id_circuito) REFERENCES circuitos(id)
) ENGINE=InnoDB;

-- =====================================================================
-- 5. USUARIOS DEL SISTEMA  (login del personal de Corpoelec)
-- =====================================================================
CREATE TABLE usuarios_sistema (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  usuario         VARCHAR(100) NOT NULL UNIQUE,
  password        VARCHAR(255) NOT NULL,       -- hash (MD5/SHA)
  nombre_completo VARCHAR(255) NOT NULL,
  rol             ENUM('administrador','supervisor','lector','consulta')
                  DEFAULT 'consulta',
  activo          TINYINT(1) DEFAULT 1,
  fecha_creacion  DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================================
-- 6. INTERLOCUTORES COMERCIALES (IC)  ← lo que te pidieron explicar
--    Es el cliente/ciudadano dueño del suministro.
--    "categoría principal" = persona natural / jurídica / ente público.
-- =====================================================================
CREATE TABLE interlocutores_comerciales (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  cedula          VARCHAR(20)  NULL,           -- puede faltar en archivos
  nombre          VARCHAR(255) NOT NULL,
  categoria_ic    ENUM('persona_natural','persona_juridica',
                       'ente_publico','otro') DEFAULT 'persona_natural',
  telefono        VARCHAR(30)  NULL,
  email           VARCHAR(150) NULL,
  direccion       VARCHAR(255) NULL,
  fecha_registro  DATE NULL,                   -- opcional (archivos no traen)
  observaciones   TEXT NULL
) ENGINE=InnoDB;

-- =====================================================================
-- 7. CONTRATOS
--    Cuenta contrato SAP + CTT SIGECOM + tarifa + tipo + unidad lectura
-- =====================================================================
CREATE TABLE contratos (
  id                  INT AUTO_INCREMENT PRIMARY KEY,
  cuenta_contrato     VARCHAR(30) NOT NULL,    -- SAP (puede repetirse en archivos)
  id_ic               INT NOT NULL,
  tipo                ENUM('residencial','comercial','sin_clasificar')
                      DEFAULT 'sin_clasificar',
  ctto_sigecom        VARCHAR(50)  NULL,       -- CTT SIGECOM (12 dígitos)
  tan                 VARCHAR(50)  NULL,
  itin                VARCHAR(50)  NULL,
  ruta                VARCHAR(100) NULL,
  clave_antigua       VARCHAR(100) NULL,       -- referencia del lector
  id_unidad_lectura   INT NOT NULL,
  id_tarifa           INT NULL,
  actividad_economica VARCHAR(255) NULL,       -- 'carnicería', 'farmacia'...
  fecha_creacion      DATE NULL,
  estado              ENUM('activo','suspendido','cortado','eliminado')
                      DEFAULT 'activo',
  eliminado           TINYINT(1) DEFAULT 0,    -- borrado lógico (no físico)
  archivo_origen      VARCHAR(255) NULL,
  fila_origen         INT NULL,
  FOREIGN KEY (id_ic)             REFERENCES interlocutores_comerciales(id),
  FOREIGN KEY (id_unidad_lectura) REFERENCES unidades_lectura(id),
  FOREIGN KEY (id_tarifa)         REFERENCES tarifas(id)
) ENGINE=InnoDB;

CREATE INDEX idx_contratos_cuenta ON contratos(cuenta_contrato);
CREATE INDEX idx_contratos_tan    ON contratos(tan);
CREATE INDEX idx_contratos_itin   ON contratos(itin);
CREATE INDEX idx_contratos_archivo ON contratos(archivo_origen);

-- =====================================================================
-- 8. MEDIDORES
--    'directo' = M/5 (sin medidor, conexión directa) → clave para
--    explicar por qué "solo aparecen pocos funcionando".
-- =====================================================================
CREATE TABLE medidores (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  numero_serie     VARCHAR(100) NULL,          -- puede repetirse o ser M/5
  numero_medidor   VARCHAR(100) NULL,          -- número interno
  id_contrato      INT NOT NULL,
  marca            VARCHAR(100) NULL,
  modelo           VARCHAR(100) NULL,
  estado           ENUM('funcionando','no_funciona','en_sitio',
                        'retirado','bloqueado','liquidado','directo')
                   NOT NULL,
  fecha_instalacion DATE NULL,
  observaciones    TEXT NULL,
  archivo_origen   VARCHAR(255) NULL,
  FOREIGN KEY (id_contrato) REFERENCES contratos(id)
) ENGINE=InnoDB;

CREATE INDEX idx_medidores_serie  ON medidores(numero_serie);
CREATE INDEX idx_medidores_estado ON medidores(estado);

-- =====================================================================
-- 9. LECTURAS  (día toma, lector, fecha SAP, observación, consumo)
-- =====================================================================
CREATE TABLE lecturas (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  id_medidor       INT NOT NULL,
  fecha_lectura    DATE NOT NULL,              -- fecha real de campo
  dia_toma_lectura INT NULL,                   -- 1..31
  lector           VARCHAR(150) NULL,          -- nombre del lector
  fecha_sap        DATE NULL,                  -- fecha de carga en SAP
  lectura_anterior DECIMAL(12,2) NULL,
  lectura_actual   DECIMAL(12,2) NULL,
  consumo_kwh      DECIMAL(12,2) NULL,         -- actual - anterior
  observacion      TEXT NULL,
  archivo_origen   VARCHAR(255) NULL,
  FOREIGN KEY (id_medidor) REFERENCES medidores(id)
) ENGINE=InnoDB;

CREATE INDEX idx_lecturas_medidor ON lecturas(id_medidor);
CREATE INDEX idx_lecturas_fecha   ON lecturas(fecha_lectura);

-- =====================================================================
-- 10. FACTURACIÓN  (montos de consumo por lectura/contrato)
-- =====================================================================
CREATE TABLE facturacion (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  id_lectura     INT NOT NULL,
  id_contrato    INT NOT NULL,
  periodo        VARCHAR(7) NOT NULL,          -- '2026-11'
  consumo_kwh    DECIMAL(12,2) DEFAULT 0,
  cargo_fijo     DECIMAL(12,2) DEFAULT 0,
  monto_energia  DECIMAL(12,2) DEFAULT 0,
  monto_demanda  DECIMAL(12,2) DEFAULT 0,
  subsidio       DECIMAL(12,2) DEFAULT 0,
  total_factura  DECIMAL(12,2) DEFAULT 0,
  fecha_emision  DATE NULL,
  estado         ENUM('pendiente','pagada','vencida','anulada')
                 DEFAULT 'pendiente',
  FOREIGN KEY (id_lectura)  REFERENCES lecturas(id),
  FOREIGN KEY (id_contrato) REFERENCES contratos(id)
) ENGINE=InnoDB;

-- =====================================================================
-- 11. MOVIMIENTOS  (instalación, retiro, bloqueo, cambio de estado)
-- =====================================================================
CREATE TABLE movimientos (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  id_medidor      INT NOT NULL,
  tipo            ENUM('instalacion','retiro','bloqueo','liquidacion',
                       'cambio_estado','cambio_medidor','reactivacion')
                  NOT NULL,
  fecha           DATE NOT NULL,
  estado_anterior VARCHAR(50) NULL,
  estado_nuevo    VARCHAR(50) NULL,
  motivo          VARCHAR(255) NOT NULL,       -- el "porqué" obligatorio
  usuario_sistema VARCHAR(100) NULL,
  FOREIGN KEY (id_medidor) REFERENCES medidores(id)
) ENGINE=InnoDB;

-- =====================================================================
-- 12. ANOMALÍAS
-- =====================================================================
CREATE TABLE anomalias (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  id_medidor       INT NULL,                   -- puede ser anomalía de contrato
  tipo             ENUM('sin_contrato','sin_medidor','duplicado',
                        'sin_lectura','estado_inconsistente',
                        'medidor_danado','directo','otro') NOT NULL,
  descripcion      VARCHAR(255) NOT NULL,
  observacion      TEXT NULL,
  fecha            DATE NOT NULL,
  resuelta         TINYINT(1) DEFAULT 0,
  fecha_resolucion DATE NULL,
  FOREIGN KEY (id_medidor) REFERENCES medidores(id)
) ENGINE=InnoDB;

-- =====================================================================
-- 13. CAMBIOS DE NOMBRE  (con motivo, para auditoría)
-- =====================================================================
CREATE TABLE cambios_nombre (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  id_contrato      INT NOT NULL,
  nombre_anterior  VARCHAR(255) NOT NULL,
  nombre_nuevo     VARCHAR(255) NOT NULL,
  cedula_anterior  VARCHAR(20) NULL,
  cedula_nueva     VARCHAR(20) NULL,
  motivo           VARCHAR(255) NOT NULL,
  fecha            DATE NOT NULL,
  usuario_sistema  VARCHAR(100) NULL,
  FOREIGN KEY (id_contrato) REFERENCES contratos(id)
) ENGINE=InnoDB;

-- =====================================================================
-- 14. HISTORIAL GENERAL  (auditoría: qué, quién, cuándo y POR QUÉ)
-- =====================================================================
CREATE TABLE historial (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  tabla_afectada  VARCHAR(50) NOT NULL,
  id_registro     INT NOT NULL,
  accion          ENUM('crear','editar','eliminar','cambio_estado',
                       'cambio_nombre','importar','otro') NOT NULL,
  detalle         TEXT NULL,                   -- qué campo cambió, de X a Y
  motivo          VARCHAR(255) NOT NULL,       -- el "porqué" obligatorio
  usuario_sistema VARCHAR(100) NULL,
  fecha           DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE INDEX idx_historial_tabla ON historial(tabla_afectada, id_registro);
CREATE INDEX idx_historial_fecha ON historial(fecha);

