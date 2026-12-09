Necesito desarrollar un sistema web completo en PHP utilizando exactamente la misma estructura, formato y estilo de programación de los archivos que voy a adjuntar.

El proyecto debe construirse utilizando PHP tradicional, MySQL/MariaDB, HTML y CSS, manteniendo el estilo de código existente. No debes cambiar innecesariamente la arquitectura ni utilizar frameworks diferentes.

==================================================
1. INSTRUCCIÓN PRINCIPAL
==================================================

Analiza primero todos los archivos PHP, HTML, CSS y SQL adjuntos antes de crear o modificar cualquier archivo.

Debes respetar exactamente:

- La estructura de carpetas.
- El estilo de indentación.
- Los nombres de las clases.
- La forma de declarar propiedades.
- La herencia entre clases.
- La forma de construir las consultas SQL.
- El uso de `consultaBD`.
- El uso de `ejecutar()`.
- El uso de `asignar_valor()`.
- El uso de `extraer_dato()`.
- El patrón de los controladores con `switch ($_REQUEST["accion"])`.
- El diseño visual de los formularios y tablas.
- La forma de redirigir entre vistas.
- La organización de backend y frontend.

No debes crear nombres de tablas, columnas, propiedades o relaciones que no existan en la base de datos entregada.

Si existe alguna contradicción entre los archivos adjuntos y las instrucciones de este prompt, detén el proceso y solicita aclaración antes de realizar cambios.

==================================================
2. BASE DE DATOS
==================================================

La nueva base de datos será entregada mediante un archivo SQL.

Debes analizar completamente el archivo SQL e identificar:

- Nombre de la base de datos.
- Tablas.
- Columnas.
- Tipos de datos.
- Claves primarias.
- Claves foráneas.
- Relaciones entre tablas.
- Campos obligatorios.
- Valores por defecto.
- Campos ENUM.
- Índices.
- Campos relacionados con usuarios, roles y auditoría.

Utiliza exactamente los nombres de las tablas y columnas definidos en el archivo SQL.

La conexión en `utilidad.php` debe utilizar el nombre real de la nueva base de datos.

==================================================
3. ESTRUCTURA DEL PROYECTO
==================================================

La estructura principal debe ser:

proyecto/
├── backend/
│   ├── clase/
│   │   ├── utilidad.php
│   │   ├── seguridad.php
│   │   ├── claseUsuarios.php
│   │   ├── claseClientes.php
│   │   ├── claseRoles.php
│   │   └── claseAuditoria.php
│   │
│   └── controlador/
│       ├── controladorUsuario.php
│       ├── controladorCliente.php
│       ├── controladorRol.php
│       └── controladorAuditoria.php
│
├── frontend/
│   ├── vista/
│   │   ├── dashboard.php
│   │   ├── registrar_usuario.php
│   │   ├── mostrar_usuarios.php
│   │   ├── modificar_usuario.php
│   │   ├── registrar_cliente.php
│   │   ├── mostrar_clientes.php
│   │   ├── modificar_cliente.php
│   │   ├── registrar_rol.php
│   │   ├── mostrar_roles.php
│   │   ├── modificar_rol.php
│   │   └── mostrar_auditoria.php
│   │
│   └── estilos/
│       └── formulario_cliente.css
│
└── login.php

Si la base de datos tiene entidades diferentes a usuarios, clientes, roles o auditoría, adapta los nombres de las clases, controladores y vistas a las tablas reales, pero conserva la misma arquitectura.

==================================================
4. ARCHIVO utilidad.php
==================================================

Crear `backend/clase/utilidad.php`.

Debe contener una clase base llamada `utilidad`, siguiendo el estilo de los archivos adjuntos.

Debe incluir propiedades similares a:

- `$nombreServidor`
- `$usuarioServidor`
- `$claveServidor`
- `$nombreBD`
- `$conexionBD`
- `$consultaBD`
- `$resultado`
- `$puntero`

Debe incluir métodos para:

- Conectarse a MySQL mediante `mysqli`.
- Establecer codificación UTF-8.
- Ejecutar consultas.
- Asignar automáticamente valores recibidos mediante `$_REQUEST`.
- Extraer registros con `fetch_assoc()`.

La base de datos debe configurarse con el nombre real del archivo SQL.

No debe imprimirse automáticamente la consulta SQL ni mensajes de conexión antes de una redirección HTTP, para evitar errores de `headers already sent`.

==================================================
5. CLASES DEL BACKEND
==================================================

Crear una clase PHP para cada tabla principal de la base de datos.

Cada clase debe:

- Incluir `require_once('utilidad.php');`.
- Heredar de `utilidad`.
- Tener propiedades públicas con los mismos nombres de las columnas de la tabla.
- Implementar métodos CRUD.
- Utilizar `$this->consultaBD`.
- Ejecutar consultas con `$this->ejecutar()`.

Como mínimo, cada clase debe incluir:

- `registrar()`
- `mostrar()`
- `mostrar_[entidad]()`
- `modificar()`
- `eliminar()`

Ejemplo de estructura:

```php
<?php
require_once('utilidad.php');

class entidad extends utilidad
{
    public $id;
    public $campo1;
    public $campo2;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO entidad
        (campo1, campo2)
        VALUES (
        '$this->campo1',
        '$this->campo2')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM entidad";
        return $this->ejecutar();
    }

    public function mostrar_entidad()
    {
        $this->consultaBD = "SELECT * FROM entidad WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE entidad
        SET
        campo1 = '$this->campo1',
        campo2 = '$this->campo2'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM entidad WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
Adapta los nombres y columnas a la nueva base de datos.
================================================== 6. AUTENTICACIÓN
Implementar un sistema completo de autenticación.
Crear login.php con:
Campo de usuario o correo, según la base de datos.
Campo de contraseña.
Botón de inicio de sesión.
Mensajes de error.
Redirección al dashboard después de iniciar sesión.
La contraseña debe almacenarse utilizando:
password_hash($contrasena, PASSWORD_DEFAULT);
Y validarse utilizando:
password_verify($contrasena_ingresada, $contrasena_bd);
El inicio de sesión debe:
Buscar el usuario en la tabla correspondiente.
Verificar que esté activo.
Verificar que su rol esté activo.
Validar la contraseña.
Regenerar el identificador de sesión.
Guardar en $_SESSION los datos importantes del usuario.
Actualizar el último acceso si existe ese campo.
Redirigir al dashboard.
La sesión puede guardar datos como:
$_SESSION['id_usuario'];
$_SESSION['username'];
$_SESSION['nombre_completo'];
$_SESSION['rol_id'];
$_SESSION['rol'];
$_SESSION['inicio_sesion'];
Adapta los nombres según las columnas reales de la base de datos.
================================================== 7. ARCHIVO seguridad.php
Crear:
backend/clase/seguridad.php
Debe incluir funciones reutilizables para:
Iniciar sesión de forma segura.
Verificar si existe una sesión válida.
Verificar si el usuario posee un rol permitido.
Redirigir al login cuando no haya sesión.
Redirigir a una vista autorizada cuando no tenga permisos.
Ejemplo:
<?php
function iniciar_sesion_segura()
{
    if (session_status() === PHP_SESSION_NONE) {
        session_start();
    }
}

function requiere_sesion()
{
    iniciar_sesion_segura();

    if (!isset($_SESSION['id_usuario'])) {
        header("Location: ../../login.php?error=acceso");
        exit();
    }
}

function usuario_tiene_rol($roles_permitidos)
{
    iniciar_sesion_segura();

    if (!isset($_SESSION['rol'])) {
        return false;
    }

    $rol_usuario = strtoupper(trim((string) $_SESSION['rol']));

    foreach ($roles_permitidos as $rol) {
        if ($rol_usuario === strtoupper(trim((string) $rol))) {
            return true;
        }
    }

    return false;
}

function requiere_rol($roles_permitidos)
{
    requiere_sesion();

    if (!usuario_tiene_rol($roles_permitidos)) {
        header("Location: ../../frontend/vista/dashboard.php?error=acceso");
        exit();
    }
}
?>
Adapta las rutas si la estructura final es diferente.
================================================== 8. CONTROLADORES
Crear un controlador para cada entidad principal.
Cada controlador debe utilizar el siguiente patrón:
<?php
require('../clase/claseEntidad.php');

$obj_entidad = new entidad();
$obj_entidad->asignar_valor();

switch ($_REQUEST["accion"]) {
    case 'insertar':
        $obj_entidad->resultado = $obj_entidad->registrar();
        header("Location: ../../frontend/vista/mostrar_entidades.php");
        exit();
        break;

    case 'eliminar':
        $obj_entidad->resultado = $obj_entidad->eliminar();
        header("Location: ../../frontend/vista/mostrar_entidades.php");
        exit();
        break;

    case 'modificar':
        $obj_entidad->resultado = $obj_entidad->modificar();
        header("Location: ../../frontend/vista/mostrar_entidades.php");
        exit();
        break;
}
?>
Los controladores deben validar permisos directamente en el backend.
No debe ser suficiente ocultar botones en las vistas. También se debe verificar la sesión y el rol dentro de los controladores.
El controlador de usuarios debe incluir:
Registro.
Login.
Logout.
Modificación.
Eliminación.
Validación de contraseña.
Actualización del último acceso.
================================================== 9. PERMISOS POR ROLES
Implementar permisos utilizando los roles reales de la base de datos.
Como referencia:
Usuarios: solamente administradores.
Roles: solamente administradores.
Auditoría: administradores y auditores.
Entidad principal del sistema: cualquier usuario autenticado, salvo que la base de datos indique otra cosa.
Dashboard: cualquier usuario autenticado, mostrando información restringida según el rol.
Si los nombres de los roles son diferentes, utiliza los nombres que aparezcan en el archivo SQL o en los datos iniciales.
Las vistas y los controladores deben aplicar las mismas restricciones.
================================================== 10. VISTAS FRONTEND
Crear las vistas de:
Registro.
Listado.
Modificación.
Para cada entidad principal.
Cada vista debe:
tener un estilo profesional y moderno con html y lo mas actual de css.
Usar formularios HTML tradicionales.
Enviar datos mediante method="post".
Utilizar los controladores correspondientes.
Mostrar tablas con los registros.
Incluir botones de editar y eliminar.
Utilizar identificadores reales de la base de datos.
Verificar la sesión antes de mostrar información protegida.
Las vistas de modificación deben obtener el identificador mediante $_REQUEST y consultar el registro correspondiente.
================================================== 11. DASHBOARD
Crear:
frontend/vista/dashboard.php
El dashboard debe exigir una sesión válida.
Debe mostrar estadísticas reales de la base de datos, por ejemplo:
Total de registros de la entidad principal.
Registros activos.
Registros inactivos.
Totales importantes según las columnas disponibles.
Cantidades agrupadas por estado.
Cantidades agrupadas por tipo.
Totales de auditoría.
Debe incluir gráficos visuales utilizando HTML y CSS, SVG, Canvas o una librería compatible.
No inventes estadísticas que no se puedan obtener de la base de datos.
Si la tabla de auditoría existe, incluir gráficos agrupados por:
Acción.
Tabla afectada.
Usuario.
Fecha o período, si existe el campo correspondiente.
Los usuarios sin permisos de auditoría podrán ver las estadísticas generales, pero no el detalle restringido de auditoría.
Después de iniciar sesión, redirigir automáticamente al dashboard.
================================================== 12. AUDITORÍA
Si existe una tabla de auditoría, crear:
backend/clase/claseAuditoria.php
backend/controlador/controladorAuditoria.php
frontend/vista/mostrar_auditoria.php
La vista debe mostrar los campos reales de la tabla, incluyendo, si existen:
Usuario.
Tabla afectada.
Acción.
Registro afectado.
Datos anteriores.
Datos posteriores.
IP.
Navegador o user agent.
Fecha.
La auditoría debe estar restringida a los roles autorizados.
================================================== 13. VALIDACIONES FINALES
Antes de terminar:
Verifica que todos los archivos existan.
Verifica que las rutas de require() sean correctas.
Verifica que las acciones de los formularios coincidan con los case de los controladores.
Verifica que los nombres de las propiedades coincidan con las columnas SQL.
Verifica que las redirecciones apunten a archivos existentes.
Verifica que no existan salidas echo antes de llamadas a header().
Verifica que las vistas protegidas incluyan seguridad.php.
Verifica que los controladores también verifiquen sesión y permisos.
Ejecuta validación de sintaxis PHP si PHP está disponible.
Si PHP no está instalado, realiza una revisión estructural de etiquetas, llaves, rutas y nombres.
No elimines los archivos originales sin autorización.
Resume al final todos los archivos creados y modificados.
================================================== 14. FORMA DE TRABAJO
Trabaja en este orden:
Analiza los archivos existentes.
Analiza el archivo SQL.
Resume las tablas y relaciones encontradas.
Crea utilidad.php.
Crea las clases del backend.
Crea los controladores.
Crea seguridad.php.
Crea login.php.
Crea las vistas.
Implementa el dashboard.
Aplica permisos a vistas y controladores.
Verifica rutas y sintaxis.
Informa qué se creó y dónde se encuentra.
No avances a la siguiente etapa si detectas que faltan datos importantes en la base de datos o si existe una contradicción en los archivos adjuntos.

Solo debes reemplazar o adjuntar la nueva base de datos SQL y los archivos PHP de referencia del nuevo proyecto. El prompt le indica a Manus que debe adaptar automáticamente los nombres de tablas, columnas, clases y vistas a la nueva estructura.