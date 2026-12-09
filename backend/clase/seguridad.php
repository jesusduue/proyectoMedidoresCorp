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
    return in_array($_SESSION['rol'], $roles_permitidos, true);
}

function requiere_rol($roles_permitidos)
{
    requiere_sesion();
    if (!usuario_tiene_rol($roles_permitidos)) {
        header("Location: ../../frontend/vista/dashboard.php?error=permiso");
        exit();
    }
}
?>
