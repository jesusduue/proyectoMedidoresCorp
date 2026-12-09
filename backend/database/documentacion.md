Explicación tabla por tabla (para tu informe de pasantía)
ciau — Los 2 centros de atención (La Fría y Coloncito). Es la raíz del árbol: cada CIAU tiene circuitos → unidades de lectura → contratos → medidores.

circuitos — Circuito eléctrico al que pertenece cada unidad de lectura. Sirve para la totalización "por CIAU-circuito".

tarifas — Catálogo SIGECOM. Aquí van los precios: cargo fijo, precio por kWh, cargo por demanda (solo comercial) y % de subsidio (residencial social). El contrato apunta a una tarifa, no la repite.

unidades_lectura — Aquí vive todo lo que pediste de la unidad de lectura: cicnor (UN. LECT., ej. CCA22002), itin (ITIN 6/1), tan (TAN 64010), ruta (RUTA 703-B), sector/direccion y dia_toma_lectura. Ojo: el lector y la fecha SAP no van aquí (van en lecturas) porque cambian en cada visita.

usuarios_sistema — Login del personal (administrador, supervisor, lector, consulta). No confundir con interlocutores_comerciales.

interlocutores_comerciales (IC) — El cliente dueño del suministro. categoria_ic es lo que te pidieron explicar: persona natural, jurídica, ente público u otro. cedula y fecha_registro son nullable porque los archivos originales no siempre los traen.

contratos — El corazón. Aquí están cuenta contrato SAP, CTT SIGECOM, tarifa, tipo (residencial/comercial), actividad económica, clave antigua y la FK a la unidad de lectura. eliminado = 1 es borrado lógico: el contrato "desaparece" del sistema pero su historial se conserva (lo que pediste: "modificar sin afectar el resto").

medidores — El equipo físico. numero_serie puede ser NULL o 'M/5' (conexión directa sin medidor). El estado 'directo' es clave para explicar el problema de los pocos funcionando: si en el archivo vienen muchos M/5, el sistema los cuenta como "directo", no como "funcionando".

lecturas — Aquí van dia_toma_lectura, lector, fecha_sap y observacion (los que te faltaban). consumo_kwh se calcula: lectura_actual - lectura_anterior.

facturacion — Los montos de consumo: cargo fijo, monto energía, demanda, subsidio y total. Separado de lecturas porque una lectura puede generar varias facturas (reconexiones, ajustes).

movimientos — Cada instalación, retiro, bloqueo o cambio de estado, con motivo obligatorio. Aquí está el "porqué" de cada cambio de estado del medidor.

anomalias — Registro manual de anomalías (la vista v_anomalias_automaticas las detecta automáticamente; esta tabla es para las que el supervisor decide documentar).

cambios_nombre — Historial de cambios de titular, con motivo y usuario.

historial — Auditoría general: qué tabla, qué registro, qué acción, qué cambió (detalle), por qué (motivo, obligatorio) y quién (usuario_sistema). Es la tabla que tu tutor va a revisar primero.

Sobre los "medidores fantasma" (el problema de los pocos funcionando)
El sistema ahora te permite diagnosticarlo con 4 consultas:

SELECT * FROM v_resumen_estados; → cuántos hay en cada estado (funcionando, directo, no_funciona, retirado…).

SELECT * FROM v_series_duplicadas; → series repetidas (el mismo medidor registrado varias veces).

SELECT * FROM v_medidores_sin_contrato; → medidores que ya no tienen contrato pero siguen "activos".

SELECT * FROM v_contratos_sin_medidor; → contratos activos sin medidor asignado.

La causa más común en Corpoelec es que el archivo trae M/5 en la columna de serie (conexión directa) y el sistema anterior lo contaba como "funcionando". Con el estado 'directo' ya no se mezclan.


            Documentación del Sistema de Gestión de Medidores - CORPOELEC
Componentes Automatizados: Vistas (Views) y Disparadores (Triggers)
Para garantizar que el sistema sea rápido, seguro y auditable, la base de datos no solo almacena información, sino que automatiza los procesos. Esto se logra mediante dos herramientas de SQL: Vistas y Triggers.

1. Las Vistas (Views)
¿Qué son? Son "tablas virtuales" que guardan una consulta SQL compleja. No guardan datos reales, sino que calculan los resultados en tiempo real.
¿Para qué sirven? Para que el sistema (la página web o app) no tenga que hacer cruces de tablas complicados. El sistema simplemente le pide los datos a la vista y esta los devuelve listos para mostrar en pantalla.

Vistas de Estado y Operatividad
v_resumen_estados: Cuenta cuántos medidores hay en total según su estado. Es la vista que responde a la pregunta: "¿Cuántos medidores están funcionando realmente y cuántos están directos (M/5), retirados o dañados?".

v_medidores_operativos: Muestra una lista limpia de los medidores que están en estado funcionando, incluyendo a qué CIAU, circuito, sector y contrato pertenecen. Útil para los reportes de campo de los lectores.

Vistas para resolver el problema de "Medidores Fantasma"
v_contratos_sin_medidor: Busca contratos que están activos en el sistema, pero que no tienen ningún medidor físico asignado. (Causa común de errores de facturación).

v_medidores_sin_contrato: Busca medidores registrados que no tienen ningún contrato activo asociado.

v_series_duplicadas: Busca números de serie que estén repetidos en la base de datos (excluyendo los M/5). Esto ayuda a detectar errores de tipeo al importar los Excel.

v_anomalias_automaticas: Es el "Buscador de Anomalías" que pediste. Une las 3 consultas anteriores más una que busca medidores que tengan más de 90 días sin registrar lectura. Devuelve una lista de todos los errores del sistema en una sola tabla.

Vistas de Totalización (Reportes Gerenciales)
v_total_por_unidad: Muestra cuántos clientes residenciales y comerciales hay por cada unidad de lectura (CICNOR/Ruta).

v_total_por_ciau: Resume cuántos clientes hay en total en La Fría y cuántos en Coloncito.

v_total_por_circuito: Agrupa los contratos por circuito eléctrico, permitiendo saber la carga de clientes por cada ramal.

2. Los Triggers (Disparadores de Auditoría)
¿Qué son? Son bloques de código que se ejecutan automáticamente cuando ocurre un evento en la base de datos (cuando se inserta, modifica o elimina un dato).
¿Para qué sirven? Para crear un Historial (Log) a prueba de fallos. Si un usuario borra un contrato, el trigger guarda inmediatamente quién lo hizo, cuándo, qué datos se borraron y, sobre todo, el motivo. Nada pasa desapercibido.

Reglas de Oro de los Triggers en este Sistema:
Borrado Lógico: En el sistema, cuando se "elimina" un contrato, el trigger no lo borra de la base de datos; solo cambia el campo eliminado a 1. Así se conserva el historial para siempre sin afectar el resto del sistema.

El "Porqué" Obligatorio: El sistema captura dos variables antes de hacer cualquier cambio: @motivo y @usuario_sistema. Si el empleado no escribe por qué está modificando algo, el trigger lo registrará con un mensaje por defecto para alertar a los supervisores.

Detección de Cambios (Old vs New): El trigger compara cómo estaba el dato antes (OLD) y cómo queda después (NEW). Solo si algo cambió, escribe en el historial.

Triggers Implementados por Tabla:
trg_ic_ai / au / ad (Interlocutores Comerciales): Registra cuando se crea un cliente, cuando se le cambia la cédula o el nombre, y cuando se elimina.

trg_contratos_au (Contratos): Es uno de los más importantes. Si se cambia la tarifa (ej. de TR1 a TR2), si se cambia de unidad de lectura, o si se marca como eliminado (borrado lógico), lo registra detalladamente.

trg_medidores_au (Medidores): Registra si el medidor pasa de funcionando a dañado o directo.

trg_lecturas_ai / au (Lecturas): Crucial para la honestidad de los datos. Si un supervisor corrige una lectura porque el lector se equivocó, el trigger guarda la lectura anterior, la nueva y el motivo de la corrección.

trg_fact_au (Facturación): Si se altera un monto de consumo o un subsidio, queda registrado qué monto era antes y cuál es el nuevo.

trg_tarifas_au (Tarifas): Si el precio del kWh cambia a nivel nacional, el trigger registra la fecha exacta y el usuario que actualizó el catálogo.

trg_ul_au (Unidades de Lectura): Registra si se cambia el día de toma de lectura o se reasigna un sector a otra ruta.

trg_anom_au (Anomalías): Registra cuándo se resuelve una anomalía (cuando pasa de resuelta = 0 a resuelta = 1).

3. ¿Cómo interactúan las Vistas y los Triggers en la práctica?
El empleado en La Fría abre el sistema y busca un contrato con una deuda extraña.

El sistema consulta la vista v_anomalias_automaticas y le avisa: "Este contrato no tiene medidor asignado".

El empleado revisa el Excel original y se da cuenta de que el medidor estaba en M/5 (directo) pero el sistema viejo lo cobraba como si tuviera medidor.

El empleado corrige el estado del medidor en el sistema, coloca en el campo "Motivo": "Corrección por conexión directa M/5 no registrada".

El Trigger trg_medidores_au salta automáticamente y guarda en la tabla historial: "Medidor 53055757 cambió de estado funcionando a directo. Motivo: Corrección por conexión directa... Usuario: empleado_lafria".

El supervisor en San Cristóbal abre su sistema, revisa el Historial y ve exactamente qué hizo el empleado, cuándo y por qué.

Conclusión para el informe: La integración de Vistas y Triggers garantiza que el sistema no sea solo un "cuaderno de apuntes", sino una herramienta de control gerencial que detecta errores automáticamente y blinda la información contra modificaciones sin justificación.

