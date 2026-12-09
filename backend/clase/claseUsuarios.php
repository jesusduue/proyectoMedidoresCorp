<?php
require_once('utilidad.php');

class usuarios_sistema extends utilidad
{
    public $id;
    public $usuario;
    public $password;
    public $nombre_completo;
    public $rol;
    public $activo;
    public $fecha_creacion;

    public function registrar()
    {
        $clave_encriptada = password_hash($this->password, PASSWORD_DEFAULT);

        $this->consultaBD = "INSERT INTO usuarios_sistema
        (usuario, password, nombre_completo, rol, activo)
        VALUES (
        '$this->usuario',
        '$clave_encriptada',
        '$this->nombre_completo',
        '$this->rol',
        '$this->activo')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM usuarios_sistema";
        return $this->ejecutar();
    }

    public function mostrar_usuario()
    {
        $this->consultaBD = "SELECT * FROM usuarios_sistema WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        if (!empty($this->password)) {
            $clave_encriptada = password_hash($this->password, PASSWORD_DEFAULT);

            $this->consultaBD = "UPDATE usuarios_sistema
            SET
            usuario = '$this->usuario',
            password = '$clave_encriptada',
            nombre_completo = '$this->nombre_completo',
            rol = '$this->rol',
            activo = '$this->activo'
            WHERE id = '$this->id'";
        } else {
            $this->consultaBD = "UPDATE usuarios_sistema
            SET
            usuario = '$this->usuario',
            nombre_completo = '$this->nombre_completo',
            rol = '$this->rol',
            activo = '$this->activo'
            WHERE id = '$this->id'";
        }

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM usuarios_sistema WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function buscar_usuario()
    {
        $this->consultaBD = "SELECT * FROM usuarios_sistema WHERE usuario = '$this->usuario' AND activo = 1";
        return $this->ejecutar();
    }

    public function datos_usuario($resultado)
    {
        if ($resultado && $resultado->num_rows > 0) {
            return $resultado->fetch_assoc();
        } else {
            return false;
        }
    }

    public function verificar_contrasena($contrasena_ingresada, $contrasena_bd)
    {
        if (password_verify($contrasena_ingresada, $contrasena_bd)) {
            return true;
        } else {
            return false;
        }
    }
}
?>
