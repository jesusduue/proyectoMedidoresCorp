-- (1) "Solo pocos medidores funcionando": cuenta reales vs. fantasmas
CREATE VIEW v_resumen_estados AS
SELECT estado, COUNT(*) AS total
FROM medidores
GROUP BY estado;

-- (2) Medidores que trabajan y su sector
CREATE VIEW v_medidores_operativos AS
SELECT m.id, m.numero_serie, m.estado,
       c.cuenta_contrato, c.tipo,
       ul.cicnor, ul.ruta, ul.sector,
       ci.nombre AS ciau
FROM medidores m
JOIN contratos c       ON c.id  = m.id_contrato AND c.eliminado = 0
JOIN unidades_lectura ul ON ul.id = c.id_unidad_lectura
JOIN ciau ci            ON ci.id = ul.id_ciau
WHERE m.estado = 'funcionando';

-- (3) Contratos sin medidor  /  (4) Medidores sin contrato activo
CREATE VIEW v_contratos_sin_medidor AS
SELECT c.id, c.cuenta_contrato, c.tipo
FROM contratos c
LEFT JOIN medidores m ON m.id_contrato = c.id
WHERE c.eliminado = 0 AND c.estado = 'activo' AND m.id IS NULL;

CREATE VIEW v_medidores_sin_contrato AS
SELECT m.id, m.numero_serie, m.estado
FROM medidores m
LEFT JOIN contratos c ON c.id = m.id_contrato
     AND c.eliminado = 0 AND c.estado = 'activo'
WHERE c.id IS NULL;

-- (5) Series duplicadas (causa típica de "medidor fantasma")
CREATE VIEW v_series_duplicadas AS
SELECT numero_serie, COUNT(*) AS veces
FROM medidores
WHERE numero_serie IS NOT NULL
  AND numero_serie <> ''
  AND numero_serie <> 'M/5'
GROUP BY numero_serie
HAVING COUNT(*) > 1;

-- (6) Totalización por unidad de lectura (residencial vs comercial)
CREATE VIEW v_total_por_unidad AS
SELECT ul.cicnor, ul.ruta, ul.sector,
       SUM(c.tipo = 'residencial')    AS residenciales,
       SUM(c.tipo = 'comercial')      AS comerciales,
       SUM(c.tipo = 'sin_clasificar') AS sin_clasificar,
       COUNT(c.id)                    AS total
FROM unidades_lectura ul
LEFT JOIN contratos c ON c.id_unidad_lectura = ul.id AND c.eliminado = 0
GROUP BY ul.id;

-- (7) Totalización por CIAU
CREATE VIEW v_total_por_ciau AS
SELECT ci.nombre AS ciau,
       SUM(c.tipo = 'residencial') AS residenciales,
       SUM(c.tipo = 'comercial')   AS comerciales,
       COUNT(c.id)                 AS total
FROM ciau ci
LEFT JOIN unidades_lectura ul ON ul.id_ciau = ci.id
LEFT JOIN contratos c ON c.id_unidad_lectura = ul.id AND c.eliminado = 0
GROUP BY ci.id;

-- (8) Totalización por circuito
CREATE VIEW v_total_por_circuito AS
SELECT ci.nombre AS ciau, co.nombre AS circuito,
       SUM(c.tipo = 'residencial') AS residenciales,
       SUM(c.tipo = 'comercial')   AS comerciales,
       COUNT(c.id)                 AS total
FROM circuitos co
JOIN ciau ci ON ci.id = co.id_ciau
LEFT JOIN unidades_lectura ul ON ul.id_circuito = co.id
LEFT JOIN contratos c ON c.id_unidad_lectura = ul.id AND c.eliminado = 0
GROUP BY co.id;

-- (9) Buscador automático de anomalías (lo que pidió tu tutor)
CREATE VIEW v_anomalias_automaticas AS
SELECT 'contrato_sin_medidor' AS tipo, c.id AS id_contrato,
       NULL AS id_medidor,
       CONCAT('Contrato ', c.cuenta_contrato, ' sin medidor') AS descripcion
FROM contratos c
LEFT JOIN medidores m ON m.id_contrato = c.id
WHERE c.eliminado = 0 AND c.estado = 'activo' AND m.id IS NULL
UNION ALL
SELECT 'medidor_sin_contrato', NULL, m.id,
       CONCAT('Medidor ', COALESCE(m.numero_serie,'S/N'), ' sin contrato activo')
FROM medidores m
LEFT JOIN contratos c ON c.id = m.id_contrato
     AND c.eliminado = 0 AND c.estado = 'activo'
WHERE c.id IS NULL
UNION ALL
SELECT 'sin_lectura_reciente', c.id, m.id,
       CONCAT('Medidor ', COALESCE(m.numero_serie,'S/N'), ' sin lectura 90 días')
FROM medidores m
JOIN contratos c ON c.id = m.id_contrato
LEFT JOIN lecturas l ON l.id_medidor = m.id
     AND l.fecha_lectura >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
WHERE m.estado = 'funcionando' AND l.id IS NULL
UNION ALL
SELECT 'medidor_directo', c.id, m.id,
       CONCAT('Medidor directo (M/5) en contrato ', c.cuenta_contrato)
FROM medidores m
JOIN contratos c ON c.id = m.id_contrato
WHERE m.estado = 'directo';