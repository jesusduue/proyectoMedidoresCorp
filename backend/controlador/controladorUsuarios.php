<?php
session_start();
require_once(__DIR__ . '/../clase/claseUsuarios.php');

$obj_usuario = new usuarios_sistema();
$obj_usuario->asignar_valor();
$accion = $_REQUEST['accion'] ?? '';

if ($accion === 'login') {
    $resultado = $obj_usuario->buscar_usuario();
    $datos_usuario = $obj_usuario->datos_usuario($resultado);

    if ($datos_usuario && $obj_usuario->verificar_contrasena($_POST['password'] ?? '', $datos_usuario['password'])) {
        session_regenerate_id(true);
        $_SESSION['id_usuario'] = $datos_usuario['id'];
        $_SESSION['usuario'] = $datos_usuario['usuario'];
        $_SESSION['nombre_completo'] = $datos_usuario['nombre_completo'];
        $_SESSION['rol'] = $datos_usuario['rol'];
        $_SESSION['inicio_sesion'] = date('Y-m-d H:i:s');
        header('Location: ../../frontend/vista/dashboard.php');
        exit();
    }

    header('Location: ../../login.php?error=' . ($datos_usuario ? 'clave' : 'usuario'));
    exit();
}

if ($accion === 'logout') {
    session_unset();
    session_destroy();
    header('Location: ../../login.php');
    exit();
}

if (!isset($_SESSION['id_usuario'])) {
    header('Location: ../../login.php?error=acceso');
    exit();
}

if ($accion === 'insertar') {
    $obj_usuario->registrar();
}

if ($accion === 'modificar') {
    $obj_usuario->modificar();
}

if ($accion === 'eliminar') {
    $obj_usuario->eliminar();
}

header('Location: ../../frontend/vista/mostrar_usuarios_sistema.php');
exit();
?>
