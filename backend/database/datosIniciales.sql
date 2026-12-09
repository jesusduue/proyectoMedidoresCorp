-- =====================================================================
-- DATOS INICIALES
-- =====================================================================
INSERT INTO ciau (nombre) VALUES ('La Fría'), ('Coloncito');

INSERT INTO tarifas (codigo, nombre, tipo, cargo_fijo, precio_kwh,
                     cargo_demanda, subsidio_porcentaje) VALUES
('RES-SOC', 'Residencial Social',    'residencial', 50,  0.10, 0,    80),
('RES-GEN', 'Residencial General',   'residencial', 100, 0.25, 0,    40),
('COM-GEN', 'Comercial General',     'comercial',   300, 0.80, 50,   0);