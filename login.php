<?php
session_start();
if (isset($_SESSION['id_usuario'])) {
    header("Location: frontend/vista/dashboard.php");
    exit();
}
$error = $_GET['error'] ?? '';
$mensajes = ['clave'=>'La contraseña ingresada no es válida.','usuario'=>'Usuario inexistente o inactivo.','acceso'=>'Debes iniciar sesión para continuar.'];
?>
<!DOCTYPE html><html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>Acceso | Corpoelec La Fría</title><link rel="stylesheet" href="frontend/estilos/sistema.css"></head><body class="login-page"><main class="login-card"><div class="brand"><div class="brand-mark">C</div><div><strong>CORPOELEC</strong><small>La Fría · Gestión Operativa</small></div></div><div class="eyebrow">Plataforma de control</div><h1>Iniciar sesión</h1><p>Administra medidores, unidades de lectura, contratos y operaciones de la sede La Fría.</p><?php if(isset($mensajes[$error])): ?><div class="error"><?php echo $mensajes[$error]; ?></div><?php endif; ?><form action="backend/controlador/controladorUsuarios.php" method="post"><div class="field"><label for="usuario">Usuario</label><input id="usuario" name="usuario" type="text" autocomplete="username" required></div><div class="field"><label for="password">Contraseña</label><input id="password" name="password" type="password" autocomplete="current-password" required></div><button class="btn btn-primary" type="submit" name="accion" value="login">Entrar al sistema</button></form><div class="footer-note">Sistema interno · Sede Corpoelec La Fría<br><a href="configurar_admin.php">Configurar primer administrador</a></div></main></body></html>
