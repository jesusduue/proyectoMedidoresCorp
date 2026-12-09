

SET @motivo          = 'Cliente solicitó corrección de lectura';
SET @usuario_sistema = 'Dayanachacon';
UPDATE lecturas SET lectura_actual = 1500 WHERE id = 42;
SET @motivo = NULL; SET @usuario_sistema = NULL;

-- =====================================================================
-- TRIGGERS DE AUDITORÍA - Sistema de Gestión de Medidores CORPOELEC
-- Cada INSERT / UPDATE / DELETE queda registrado en `historial`.
-- Los triggers leen @motivo y @usuario_sistema (los define la app).
-- =====================================================================

USE corpoelec_medidores;
DELIMITER $$

-- ---------------------------------------------------------------------
-- 1. INTERLOCUTORES COMERCIALES
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_ic_ai$$
CREATE TRIGGER trg_ic_ai AFTER INSERT ON interlocutores_comerciales
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('interlocutores_comerciales', NEW.id, 'crear',
    CONCAT('Nuevo IC: ', NEW.nombre,
           ' | cedula: ', COALESCE(NEW.cedula,'NULL'),
           ' | categoria: ', NEW.categoria_ic),
    COALESCE(@motivo, 'Creación de interlocutor comercial'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_ic_au$$
CREATE TRIGGER trg_ic_au AFTER UPDATE ON interlocutores_comerciales
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.cedula       <=> NEW.cedula),       CONCAT('cedula: ',      COALESCE(OLD.cedula,'NULL'),       ' -> ', COALESCE(NEW.cedula,'NULL')), NULL),
    IF(NOT(OLD.nombre       <=> NEW.nombre),       CONCAT('nombre: ',      OLD.nombre,                        ' -> ', NEW.nombre), NULL),
    IF(NOT(OLD.categoria_ic <=> NEW.categoria_ic), CONCAT('categoria_ic: ',OLD.categoria_ic,                  ' -> ', NEW.categoria_ic), NULL),
    IF(NOT(OLD.telefono     <=> NEW.telefono),     CONCAT('telefono: ',    COALESCE(OLD.telefono,'NULL'),     ' -> ', COALESCE(NEW.telefono,'NULL')), NULL),
    IF(NOT(OLD.email        <=> NEW.email),        CONCAT('email: ',       COALESCE(OLD.email,'NULL'),        ' -> ', COALESCE(NEW.email,'NULL')), NULL),
    IF(NOT(OLD.direccion    <=> NEW.direccion),    CONCAT('direccion: ',   COALESCE(OLD.direccion,'NULL'),    ' -> ', COALESCE(NEW.direccion,'NULL')), NULL)
  );
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('interlocutores_comerciales', NEW.id, 'editar', v_detalle,
      COALESCE(@motivo, 'Edición de interlocutor comercial'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_ic_ad$$
CREATE TRIGGER trg_ic_ad AFTER DELETE ON interlocutores_comerciales
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('interlocutores_comerciales', OLD.id, 'eliminar',
    CONCAT('IC eliminado: ', OLD.nombre, ' | cedula: ', COALESCE(OLD.cedula,'NULL')),
    COALESCE(@motivo, 'Eliminación de interlocutor comercial'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 2. CONTRATOS
--    Si `eliminado` pasa de 0 a 1 -> accion 'eliminar' (borrado lógico).
--    Si `estado` cambia           -> accion 'cambio_estado'.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_contratos_ai$$
CREATE TRIGGER trg_contratos_ai AFTER INSERT ON contratos
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('contratos', NEW.id, 'crear',
    CONCAT('Contrato ', NEW.cuenta_contrato,
           ' | IC id: ', NEW.id_ic,
           ' | tipo: ', NEW.tipo,
           ' | unidad_lectura: ', NEW.id_unidad_lectura),
    COALESCE(@motivo, 'Creación de contrato'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_contratos_au$$
CREATE TRIGGER trg_contratos_au AFTER UPDATE ON contratos
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  DECLARE v_accion  VARCHAR(20) DEFAULT 'editar';
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.cuenta_contrato   <=> NEW.cuenta_contrato),   CONCAT('cuenta_contrato: ',   OLD.cuenta_contrato,   ' -> ', NEW.cuenta_contrato), NULL),
    IF(NOT(OLD.id_ic             <=> NEW.id_ic),             CONCAT('id_ic: ',             OLD.id_ic,             ' -> ', NEW.id_ic), NULL),
    IF(NOT(OLD.tipo              <=> NEW.tipo),              CONCAT('tipo: ',              OLD.tipo,              ' -> ', NEW.tipo), NULL),
    IF(NOT(OLD.ctto_sigecom      <=> NEW.ctto_sigecom),      CONCAT('ctto_sigecom: ',      COALESCE(OLD.ctto_sigecom,'NULL'),      ' -> ', COALESCE(NEW.ctto_sigecom,'NULL')), NULL),
    IF(NOT(OLD.tan               <=> NEW.tan),               CONCAT('tan: ',               COALESCE(OLD.tan,'NULL'),               ' -> ', COALESCE(NEW.tan,'NULL')), NULL),
    IF(NOT(OLD.itin              <=> NEW.itin),              CONCAT('itin: ',              COALESCE(OLD.itin,'NULL'),              ' -> ', COALESCE(NEW.itin,'NULL')), NULL),
    IF(NOT(OLD.ruta              <=> NEW.ruta),              CONCAT('ruta: ',              COALESCE(OLD.ruta,'NULL'),              ' -> ', COALESCE(NEW.ruta,'NULL')), NULL),
    IF(NOT(OLD.id_unidad_lectura <=> NEW.id_unidad_lectura), CONCAT('id_unidad_lectura: ', OLD.id_unidad_lectura, ' -> ', NEW.id_unidad_lectura), NULL),
    IF(NOT(OLD.id_tarifa         <=> NEW.id_tarifa),         CONCAT('id_tarifa: ',         COALESCE(OLD.id_tarifa,'NULL'),         ' -> ', COALESCE(NEW.id_tarifa,'NULL')), NULL),
    IF(NOT(OLD.actividad_economica<=>NEW.actividad_economica),CONCAT('actividad_economica: ', COALESCE(OLD.actividad_economica,'NULL'), ' -> ', COALESCE(NEW.actividad_economica,'NULL')), NULL),
    IF(NOT(OLD.estado            <=> NEW.estado),            CONCAT('estado: ',            OLD.estado,            ' -> ', NEW.estado), NULL),
    IF(NOT(OLD.eliminado         <=> NEW.eliminado),         CONCAT('eliminado: ',         OLD.eliminado,         ' -> ', NEW.eliminado), NULL)
  );
  IF OLD.eliminado = 0 AND NEW.eliminado = 1 THEN
    SET v_accion = 'eliminar';
  ELSEIF NOT(OLD.estado <=> NEW.estado) THEN
    SET v_accion = 'cambio_estado';
  END IF;
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('contratos', NEW.id, v_accion, v_detalle,
      COALESCE(@motivo, 'Edición de contrato'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_contratos_ad$$
CREATE TRIGGER trg_contratos_ad AFTER DELETE ON contratos
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('contratos', OLD.id, 'eliminar',
    CONCAT('Contrato eliminado físicamente: ', OLD.cuenta_contrato, ' | IC id: ', OLD.id_ic),
    COALESCE(@motivo, 'Eliminación física de contrato'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 3. MEDIDORES
--    Si `estado` cambia -> accion 'cambio_estado'.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_medidores_ai$$
CREATE TRIGGER trg_medidores_ai AFTER INSERT ON medidores
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('medidores', NEW.id, 'crear',
    CONCAT('Medidor: ', COALESCE(NEW.numero_serie,'S/N'),
           ' | estado: ', NEW.estado,
           ' | contrato id: ', NEW.id_contrato),
    COALESCE(@motivo, 'Creación de medidor'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_medidores_au$$
CREATE TRIGGER trg_medidores_au AFTER UPDATE ON medidores
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  DECLARE v_accion  VARCHAR(20) DEFAULT 'editar';
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.numero_serie    <=> NEW.numero_serie),    CONCAT('numero_serie: ',    COALESCE(OLD.numero_serie,'NULL'),    ' -> ', COALESCE(NEW.numero_serie,'NULL')), NULL),
    IF(NOT(OLD.numero_medidor  <=> NEW.numero_medidor),  CONCAT('numero_medidor: ',  COALESCE(OLD.numero_medidor,'NULL'),  ' -> ', COALESCE(NEW.numero_medidor,'NULL')), NULL),
    IF(NOT(OLD.id_contrato     <=> NEW.id_contrato),     CONCAT('id_contrato: ',     OLD.id_contrato,     ' -> ', NEW.id_contrato), NULL),
    IF(NOT(OLD.marca           <=> NEW.marca),           CONCAT('marca: ',           COALESCE(OLD.marca,'NULL'),           ' -> ', COALESCE(NEW.marca,'NULL')), NULL),
    IF(NOT(OLD.modelo          <=> NEW.modelo),          CONCAT('modelo: ',          COALESCE(OLD.modelo,'NULL'),          ' -> ', COALESCE(NEW.modelo,'NULL')), NULL),
    IF(NOT(OLD.fecha_instalacion<=>NEW.fecha_instalacion),CONCAT('fecha_instalacion: ',COALESCE(OLD.fecha_instalacion,'NULL'),' -> ', COALESCE(NEW.fecha_instalacion,'NULL')), NULL),
    IF(NOT(OLD.estado          <=> NEW.estado),          CONCAT('estado: ',          OLD.estado,          ' -> ', NEW.estado), NULL)
  );
  IF NOT(OLD.estado <=> NEW.estado) THEN
    SET v_accion = 'cambio_estado';
  END IF;
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('medidores', NEW.id, v_accion, v_detalle,
      COALESCE(@motivo, 'Edición de medidor'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_medidores_ad$$
CREATE TRIGGER trg_medidores_ad AFTER DELETE ON medidores
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('medidores', OLD.id, 'eliminar',
    CONCAT('Medidor eliminado físicamente: ', COALESCE(OLD.numero_serie,'S/N'), ' | estado: ', OLD.estado),
    COALESCE(@motivo, 'Eliminación física de medidor'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 4. LECTURAS
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_lecturas_ai$$
CREATE TRIGGER trg_lecturas_ai AFTER INSERT ON lecturas
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('lecturas', NEW.id, 'crear',
    CONCAT('Lectura medidor id ', NEW.id_medidor,
           ' | fecha: ', NEW.fecha_lectura,
           ' | actual: ', COALESCE(NEW.lectura_actual,'NULL'),
           ' | consumo: ', COALESCE(NEW.consumo_kwh,'NULL')),
    COALESCE(@motivo, 'Registro de lectura de campo'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_lecturas_au$$
CREATE TRIGGER trg_lecturas_au AFTER UPDATE ON lecturas
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.id_medidor       <=> NEW.id_medidor),       CONCAT('id_medidor: ',       OLD.id_medidor,       ' -> ', NEW.id_medidor), NULL),
    IF(NOT(OLD.fecha_lectura    <=> NEW.fecha_lectura),    CONCAT('fecha_lectura: ',    OLD.fecha_lectura,    ' -> ', NEW.fecha_lectura), NULL),
    IF(NOT(OLD.lector           <=> NEW.lector),           CONCAT('lector: ',           COALESCE(OLD.lector,'NULL'),           ' -> ', COALESCE(NEW.lector,'NULL')), NULL),
    IF(NOT(OLD.fecha_sap        <=> NEW.fecha_sap),        CONCAT('fecha_sap: ',        COALESCE(OLD.fecha_sap,'NULL'),        ' -> ', COALESCE(NEW.fecha_sap,'NULL')), NULL),
    IF(NOT(OLD.lectura_anterior <=> NEW.lectura_anterior), CONCAT('lectura_anterior: ', COALESCE(OLD.lectura_anterior,'NULL'), ' -> ', COALESCE(NEW.lectura_anterior,'NULL')), NULL),
    IF(NOT(OLD.lectura_actual   <=> NEW.lectura_actual),   CONCAT('lectura_actual: ',   COALESCE(OLD.lectura_actual,'NULL'),   ' -> ', COALESCE(NEW.lectura_actual,'NULL')), NULL),
    IF(NOT(OLD.consumo_kwh      <=> NEW.consumo_kwh),      CONCAT('consumo_kwh: ',      COALESCE(OLD.consumo_kwh,'NULL'),      ' -> ', COALESCE(NEW.consumo_kwh,'NULL')), NULL),
    IF(NOT(OLD.observacion      <=> NEW.observacion),      CONCAT('observacion: ',      COALESCE(OLD.observacion,'NULL'),      ' -> ', COALESCE(NEW.observacion,'NULL')), NULL)
  );
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('lecturas', NEW.id, 'editar', v_detalle,
      COALESCE(@motivo, 'Edición de lectura'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_lecturas_ad$$
CREATE TRIGGER trg_lecturas_ad AFTER DELETE ON lecturas
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('lecturas', OLD.id, 'eliminar',
    CONCAT('Lectura eliminada | medidor id: ', OLD.id_medidor, ' | fecha: ', OLD.fecha_lectura),
    COALESCE(@motivo, 'Eliminación de lectura'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 5. FACTURACIÓN
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_fact_ai$$
CREATE TRIGGER trg_fact_ai AFTER INSERT ON facturacion
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('facturacion', NEW.id, 'crear',
    CONCAT('Factura periodo ', NEW.periodo,
           ' | contrato id: ', NEW.id_contrato,
           ' | total: ', NEW.total_factura,
           ' | estado: ', NEW.estado),
    COALESCE(@motivo, 'Emisión de factura'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_fact_au$$
CREATE TRIGGER trg_fact_au AFTER UPDATE ON facturacion
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  DECLARE v_accion  VARCHAR(20) DEFAULT 'editar';
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.periodo       <=> NEW.periodo),       CONCAT('periodo: ',       OLD.periodo,       ' -> ', NEW.periodo), NULL),
    IF(NOT(OLD.consumo_kwh   <=> NEW.consumo_kwh),   CONCAT('consumo_kwh: ',   OLD.consumo_kwh,   ' -> ', NEW.consumo_kwh), NULL),
    IF(NOT(OLD.cargo_fijo    <=> NEW.cargo_fijo),    CONCAT('cargo_fijo: ',    OLD.cargo_fijo,    ' -> ', NEW.cargo_fijo), NULL),
    IF(NOT(OLD.monto_energia <=> NEW.monto_energia), CONCAT('monto_energia: ', OLD.monto_energia, ' -> ', NEW.monto_energia), NULL),
    IF(NOT(OLD.monto_demanda <=> NEW.monto_demanda), CONCAT('monto_demanda: ', OLD.monto_demanda, ' -> ', NEW.monto_demanda), NULL),
    IF(NOT(OLD.subsidio      <=> NEW.subsidio),      CONCAT('subsidio: ',      OLD.subsidio,      ' -> ', NEW.subsidio), NULL),
    IF(NOT(OLD.total_factura <=> NEW.total_factura), CONCAT('total_factura: ', OLD.total_factura, ' -> ', NEW.total_factura), NULL),
    IF(NOT(OLD.estado        <=> NEW.estado),        CONCAT('estado: ',        OLD.estado,        ' -> ', NEW.estado), NULL)
  );
  IF NOT(OLD.estado <=> NEW.estado) THEN
    SET v_accion = 'cambio_estado';
  END IF;
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('facturacion', NEW.id, v_accion, v_detalle,
      COALESCE(@motivo, 'Edición de factura'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_fact_ad$$
CREATE TRIGGER trg_fact_ad AFTER DELETE ON facturacion
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('facturacion', OLD.id, 'eliminar',
    CONCAT('Factura eliminada | periodo: ', OLD.periodo, ' | total: ', OLD.total_factura),
    COALESCE(@motivo, 'Anulación/eliminación de factura'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 6. TARIFAS (catálogo - cambios críticos porque afectan la facturación)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tarifas_ai$$
CREATE TRIGGER trg_tarifas_ai AFTER INSERT ON tarifas
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('tarifas', NEW.id, 'crear',
    CONCAT('Tarifa ', NEW.codigo, ' | ', NEW.nombre, ' | ', NEW.tipo,
           ' | kWh: ', NEW.precio_kwh, ' | cargo fijo: ', NEW.cargo_fijo),
    COALESCE(@motivo, 'Alta de tarifa'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_tarifas_au$$
CREATE TRIGGER trg_tarifas_au AFTER UPDATE ON tarifas
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.nombre              <=> NEW.nombre),              CONCAT('nombre: ',              OLD.nombre,              ' -> ', NEW.nombre), NULL),
    IF(NOT(OLD.tipo                <=> NEW.tipo),                CONCAT('tipo: ',                OLD.tipo,                ' -> ', NEW.tipo), NULL),
    IF(NOT(OLD.cargo_fijo          <=> NEW.cargo_fijo),          CONCAT('cargo_fijo: ',          OLD.cargo_fijo,          ' -> ', NEW.cargo_fijo), NULL),
    IF(NOT(OLD.precio_kwh          <=> NEW.precio_kwh),          CONCAT('precio_kwh: ',          OLD.precio_kwh,          ' -> ', NEW.precio_kwh), NULL),
    IF(NOT(OLD.cargo_demanda       <=> NEW.cargo_demanda),       CONCAT('cargo_demanda: ',       OLD.cargo_demanda,       ' -> ', NEW.cargo_demanda), NULL),
    IF(NOT(OLD.subsidio_porcentaje <=> NEW.subsidio_porcentaje), CONCAT('subsidio_porcentaje: ', OLD.subsidio_porcentaje, ' -> ', NEW.subsidio_porcentaje), NULL),
    IF(NOT(OLD.activa              <=> NEW.activa),              CONCAT('activa: ',              OLD.activa,              ' -> ', NEW.activa), NULL)
  );
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('tarifas', NEW.id, 'editar', v_detalle,
      COALESCE(@motivo, 'Cambio de tarifa'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_tarifas_ad$$
CREATE TRIGGER trg_tarifas_ad AFTER DELETE ON tarifas
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('tarifas', OLD.id, 'eliminar',
    CONCAT('Tarifa eliminada: ', OLD.codigo, ' | ', OLD.nombre),
    COALESCE(@motivo, 'Eliminación de tarifa'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 7. UNIDADES DE LECTURA
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_ul_ai$$
CREATE TRIGGER trg_ul_ai AFTER INSERT ON unidades_lectura
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('unidades_lectura', NEW.id, 'crear',
    CONCAT('UL ', NEW.cicnor, ' | ruta: ', NEW.ruta,
           ' | sector: ', COALESCE(NEW.sector,'NULL'),
           ' | dia_toma: ', COALESCE(NEW.dia_toma_lectura,'NULL')),
    COALESCE(@motivo, 'Creación de unidad de lectura'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_ul_au$$
CREATE TRIGGER trg_ul_au AFTER UPDATE ON unidades_lectura
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.cicnor           <=> NEW.cicnor),           CONCAT('cicnor: ',           OLD.cicnor,           ' -> ', NEW.cicnor), NULL),
    IF(NOT(OLD.itin             <=> NEW.itin),             CONCAT('itin: ',             COALESCE(OLD.itin,'NULL'),             ' -> ', COALESCE(NEW.itin,'NULL')), NULL),
    IF(NOT(OLD.tan              <=> NEW.tan),              CONCAT('tan: ',              COALESCE(OLD.tan,'NULL'),              ' -> ', COALESCE(NEW.tan,'NULL')), NULL),
    IF(NOT(OLD.ruta             <=> NEW.ruta),             CONCAT('ruta: ',             OLD.ruta,             ' -> ', NEW.ruta), NULL),
    IF(NOT(OLD.sector           <=> NEW.sector),           CONCAT('sector: ',           COALESCE(OLD.sector,'NULL'),           ' -> ', COALESCE(NEW.sector,'NULL')), NULL),
    IF(NOT(OLD.direccion        <=> NEW.direccion),        CONCAT('direccion: ',        COALESCE(OLD.direccion,'NULL'),        ' -> ', COALESCE(NEW.direccion,'NULL')), NULL),
    IF(NOT(OLD.dia_toma_lectura <=> NEW.dia_toma_lectura), CONCAT('dia_toma_lectura: ', COALESCE(OLD.dia_toma_lectura,'NULL'), ' -> ', COALESCE(NEW.dia_toma_lectura,'NULL')), NULL)
  );
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('unidades_lectura', NEW.id, 'editar', v_detalle,
      COALESCE(@motivo, 'Edición de unidad de lectura'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_ul_ad$$
CREATE TRIGGER trg_ul_ad AFTER DELETE ON unidades_lectura
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('unidades_lectura', OLD.id, 'eliminar',
    CONCAT('UL eliminada: ', OLD.cicnor, ' | ruta: ', OLD.ruta),
    COALESCE(@motivo, 'Eliminación de unidad de lectura'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 8. CIRCUITOS Y CIAU (catálogos - cambios poco frecuentes)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_circuitos_ai$$
CREATE TRIGGER trg_circuitos_ai AFTER INSERT ON circuitos
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('circuitos', NEW.id, 'crear',
    CONCAT('Circuito: ', NEW.nombre, ' | ciau id: ', NEW.id_ciau),
    COALESCE(@motivo, 'Creación de circuito'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$
DROP TRIGGER IF EXISTS trg_circuitos_au$$
CREATE TRIGGER trg_circuitos_au AFTER UPDATE ON circuitos
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.nombre  <=> NEW.nombre),  CONCAT('nombre: ',  OLD.nombre,  ' -> ', NEW.nombre), NULL),
    IF(NOT(OLD.id_ciau <=> NEW.id_ciau), CONCAT('id_ciau: ', OLD.id_ciau, ' -> ', NEW.id_ciau), NULL)
  );
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('circuitos', NEW.id, 'editar', v_detalle,
      COALESCE(@motivo, 'Edición de circuito'), COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$
DROP TRIGGER IF EXISTS trg_circuitos_ad$$
CREATE TRIGGER trg_circuitos_ad AFTER DELETE ON circuitos
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('circuitos', OLD.id, 'eliminar',
    CONCAT('Circuito eliminado: ', OLD.nombre),
    COALESCE(@motivo, 'Eliminación de circuito'), COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_ciau_ai$$
CREATE TRIGGER trg_ciau_ai AFTER INSERT ON ciau
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('ciau', NEW.id, 'crear', CONCAT('CIAU: ', NEW.nombre),
    COALESCE(@motivo, 'Creación de CIAU'), COALESCE(@usuario_sistema, 'sistema'));
END$$
DROP TRIGGER IF EXISTS trg_ciau_au$$
CREATE TRIGGER trg_ciau_au AFTER UPDATE ON ciau
FOR EACH ROW
BEGIN
  IF NOT(OLD.nombre <=> NEW.nombre) THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('ciau', NEW.id, 'editar', CONCAT('nombre: ', OLD.nombre, ' -> ', NEW.nombre),
      COALESCE(@motivo, 'Edición de CIAU'), COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$
DROP TRIGGER IF EXISTS trg_ciau_ad$$
CREATE TRIGGER trg_ciau_ad AFTER DELETE ON ciau
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('ciau', OLD.id, 'eliminar', CONCAT('CIAU eliminado: ', OLD.nombre),
    COALESCE(@motivo, 'Eliminación de CIAU'), COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 9. MOVIMIENTOS (ya es una bitácora operativa; se replica al historial
--    general para tener una traza cronológica única del sistema)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_mov_ai$$
CREATE TRIGGER trg_mov_ai AFTER INSERT ON movimientos
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('movimientos', NEW.id, 'otro',
    CONCAT('Movimiento ', NEW.tipo,
           ' | medidor id: ', NEW.id_medidor,
           ' | fecha: ', NEW.fecha,
           ' | estado: ', COALESCE(NEW.estado_anterior,'NULL'), ' -> ', COALESCE(NEW.estado_nuevo,'NULL')),
    COALESCE(@motivo, CONCAT('Movimiento de medidor: ', NEW.tipo, ' - ', NEW.motivo)),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 10. CAMBIOS DE NOMBRE (idem: bitácora especializada + historial)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_cn_ai$$
CREATE TRIGGER trg_cn_ai AFTER INSERT ON cambios_nombre
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('cambios_nombre', NEW.id, 'cambio_nombre',
    CONCAT('Contrato id ', NEW.id_contrato,
           ' | ', NEW.nombre_anterior, ' (', COALESCE(NEW.cedula_anterior,'NULL'), ')',
           ' -> ', NEW.nombre_nuevo,    ' (', COALESCE(NEW.cedula_nueva,'NULL'), ')'),
    COALESCE(@motivo, NEW.motivo),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 11. ANOMALÍAS
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_anom_ai$$
CREATE TRIGGER trg_anom_ai AFTER INSERT ON anomalias
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('anomalias', NEW.id, 'crear',
    CONCAT('Anomalía [', NEW.tipo, '] en medidor id ', COALESCE(NEW.id_medidor,'NULL'),
           ': ', NEW.descripcion),
    COALESCE(@motivo, CONCAT('Registro de anomalía: ', NEW.descripcion)),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_anom_au$$
CREATE TRIGGER trg_anom_au AFTER UPDATE ON anomalias
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.tipo        <=> NEW.tipo),        CONCAT('tipo: ',        OLD.tipo,        ' -> ', NEW.tipo), NULL),
    IF(NOT(OLD.descripcion <=> NEW.descripcion), CONCAT('descripcion: ', OLD.descripcion, ' -> ', NEW.descripcion), NULL),
    IF(NOT(OLD.resuelta    <=> NEW.resuelta),    CONCAT('resuelta: ',    OLD.resuelta,    ' -> ', NEW.resuelta), NULL),
    IF(NOT(OLD.observacion <=> NEW.observacion), CONCAT('observacion modificada'), NULL)
  );
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('anomalias', NEW.id,
      IF(NOT(OLD.resuelta<=>NEW.resuelta) AND NEW.resuelta=1,'cambio_estado','editar'),
      v_detalle,
      COALESCE(@motivo, 'Edición de anomalía'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_anom_ad$$
CREATE TRIGGER trg_anom_ad AFTER DELETE ON anomalias
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('anomalias', OLD.id, 'eliminar',
    CONCAT('Anomalía eliminada [', OLD.tipo, ']: ', OLD.descripcion),
    COALESCE(@motivo, 'Eliminación de anomalía'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

-- ---------------------------------------------------------------------
-- 12. USUARIOS DEL SISTEMA  (excluye el campo `password` del detalle)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_usrsys_ai$$
CREATE TRIGGER trg_usrsys_ai AFTER INSERT ON usuarios_sistema
FOR EACH ROW
BEGIN
  INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
  VALUES ('usuarios_sistema', NEW.id, 'crear',
    CONCAT('Usuario creado: ', NEW.usuario, ' | rol: ', NEW.rol),
    COALESCE(@motivo, 'Alta de usuario del sistema'),
    COALESCE(@usuario_sistema, 'sistema'));
END$$

DROP TRIGGER IF EXISTS trg_usrsys_au$$
CREATE TRIGGER trg_usrsys_au AFTER UPDATE ON usuarios_sistema
FOR EACH ROW
BEGIN
  DECLARE v_detalle TEXT;
  SET v_detalle = CONCAT_WS('; ',
    IF(NOT(OLD.usuario         <=> NEW.usuario),         CONCAT('usuario: ', OLD.usuario, ' -> ', NEW.usuario), NULL),
    IF(NOT(OLD.nombre_completo <=> NEW.nombre_completo), CONCAT('nombre_completo: ', OLD.nombre_completo, ' -> ', NEW.nombre_completo), NULL),
    IF(NOT(OLD.rol             <=> NEW.rol),             CONCAT('rol: ',     OLD.rol,     ' -> ', NEW.rol), NULL),
    IF(NOT(OLD.activo          <=> NEW.activo),          CONCAT('activo: ',  OLD.activo,  ' -> ', NEW.activo), NULL),
    IF(NOT(OLD.password        <=> NEW.password),        'password cambiado', NULL)   -- sin mostrar el hash
  );
  IF v_detalle <> '' THEN
    INSERT INTO historial (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema)
    VALUES ('usuarios_sistema', NEW.id, 'editar', v_detalle,
      COALESCE(@motivo, 'Edición de usuario del sistema'),
      COALESCE(@usuario_sistema, 'sistema'));
  END IF;
END$$

DELIMITER ;