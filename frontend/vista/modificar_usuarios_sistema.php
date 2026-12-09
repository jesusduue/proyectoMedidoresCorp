<?php
require_once(__DIR__ . '/_funciones.php');
require_once(__DIR__ . '/../../backend/clase/claseUsuarios.php');
$obj = new usuarios_sistema();
$obj->asignar_valor();
$obj->puntero = $obj->mostrar_usuario();
$registro = $obj->extraer_dato();
iniciar_pagina('Modificar usuarios del sistema', 'usuarios_sistema');
encabezado('Modificar usuario', 'Edición de registro');
?>
<div class="panel">
    <form action="../../backend/controlador/controladorUsuarios.php" method="post">
        <input type="hidden" name="id" value="<?php echo valor_registro($registro, 'id'); ?>">
        <div class="form-grid">
            <div class="field"><label for="usuario">USUARIO</label><input id="usuario" name="usuario" type="text" value="<?php echo valor_registro($registro, 'usuario'); ?>" required></div>
            <div class="field"><label for="password">NUEVA CONTRASEÑA</label><input id="password" name="password" type="password" placeholder="Dejar vacío para conservar la actual"></div>
            <div class="field full"><label for="nombre_completo">NOMBRE COMPLETO</label><input id="nombre_completo" name="nombre_completo" type="text" value="<?php echo valor_registro($registro, 'nombre_completo'); ?>" required></div>
            <div class="field"><label for="rol">ROL</label><select id="rol" name="rol" required><?php foreach(['administrador','supervisor','lector','consulta'] as $rol): ?><option value="<?php echo $rol; ?>" <?php echo (($registro['rol'] ?? '') === $rol) ? 'selected' : ''; ?>><?php echo $rol; ?></option><?php endforeach; ?></select></div>
            <div class="field"><label for="activo">ACTIVO</label><select id="activo" name="activo" required><option value="1" <?php echo (($registro['activo'] ?? '') == 1) ? 'selected' : ''; ?>>Sí</option><option value="0" <?php echo (($registro['activo'] ?? '') == 0) ? 'selected' : ''; ?>>No</option></select></div>
        </div>
        <div class="form-actions"><button class="btn btn-primary" type="submit" name="accion" value="modificar">Guardar cambios</button><a class="btn btn-secondary" href="mostrar_usuarios_sistema.php">Cancelar</a></div>
    </form>
</div>
<?php cerrar_pagina(); ?>
