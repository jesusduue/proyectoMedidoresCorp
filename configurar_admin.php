<?php
require_once(__DIR__ . '/backend/clase/utilidad.php');
$db = new utilidad();
$db->consultaBD = "SELECT COUNT(*) AS total FROM usuarios_sistema";
$resultado = $db->ejecutar();
$datos = $resultado ? $resultado->fetch_assoc() : ['total' => 1];
$permitido = ((int) $datos['total'] === 0);
$mensaje = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && $permitido) {
    $usuario = trim($_POST['usuario'] ?? '');
    $nombre = trim($_POST['nombre_completo'] ?? '');
    $password = $_POST['password'] ?? '';
    $confirmar = $_POST['confirmar'] ?? '';

    if ($usuario === '' || $nombre === '' || strlen($password) < 8 || $password !== $confirmar) {
        $mensaje = 'Completa todos los campos y utiliza una contraseña de mínimo 8 caracteres.';
    } else {
        $hash = password_hash($password, PASSWORD_DEFAULT);
        $db->consultaBD = "INSERT INTO usuarios_sistema (usuario, password, nombre_completo, rol, activo) VALUES ('$usuario', '$hash', '$nombre', 'administrador', 1)";
        if ($db->ejecutar()) {
            header('Location: login.php?error=acceso');
            exit();
        }
        $mensaje = 'No fue posible crear el usuario. Verifica que el nombre no esté repetido.';
    }
}
?>
<!DOCTYPE html><html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>Configuración inicial | Corpoelec</title><link rel="stylesheet" href="frontend/estilos/sistema.css"></head><body class="login-page"><main class="login-card"><div class="brand"><div class="brand-mark">C</div><div><strong>CORPOELEC</strong><small>La Fría · Configuración inicial</small></div></div><?php if(!$permitido): ?><div class="eyebrow">Configuración completada</div><h1>Acceso restringido</h1><p>Ya existe al menos un usuario del sistema. Ingresa con tus credenciales o solicita el acceso a un administrador.</p><a class="btn btn-primary" href="login.php">Volver al inicio de sesión</a><?php else: ?><div class="eyebrow">Primer acceso</div><h1>Crear administrador</h1><p>Este asistente solo está disponible mientras no existan usuarios registrados.</p><?php if($mensaje): ?><div class="error"><?php echo htmlspecialchars($mensaje, ENT_QUOTES, 'UTF-8'); ?></div><?php endif; ?><form method="post"><div class="field"><label for="usuario">Usuario</label><input id="usuario" name="usuario" required></div><div class="field"><label for="nombre_completo">Nombre completo</label><input id="nombre_completo" name="nombre_completo" required></div><div class="field"><label for="password">Contraseña</label><input id="password" name="password" type="password" minlength="8" required></div><div class="field"><label for="confirmar">Confirmar contraseña</label><input id="confirmar" name="confirmar" type="password" minlength="8" required></div><button class="btn btn-primary" type="submit">Crear administrador</button></form><?php endif; ?><div class="footer-note"><a href="login.php">Volver al inicio de sesión</a></div></main></body></html>
