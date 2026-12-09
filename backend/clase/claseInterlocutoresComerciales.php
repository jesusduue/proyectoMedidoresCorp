<?php
require_once('utilidad.php');

class interlocutores_comerciales extends utilidad
{
    public $id;
    public $cedula;
    public $nombre;
    public $categoria_ic;
    public $telefono;
    public $email;
    public $direccion;
    public $fecha_registro;
    public $observaciones;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO interlocutores_comerciales
        (cedula, nombre, categoria_ic, telefono, email, direccion, fecha_registro, observaciones)
        VALUES (
        '$this->cedula',
        '$this->nombre',
        '$this->categoria_ic',
        '$this->telefono',
        '$this->email',
        '$this->direccion',
        '$this->fecha_registro',
        '$this->observaciones')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM interlocutores_comerciales";
        return $this->ejecutar();
    }

    public function mostrar_interlocutor_comercial()
    {
        $this->consultaBD = "SELECT * FROM interlocutores_comerciales WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE interlocutores_comerciales
        SET
        cedula = '$this->cedula',
        nombre = '$this->nombre',
        categoria_ic = '$this->categoria_ic',
        telefono = '$this->telefono',
        email = '$this->email',
        direccion = '$this->direccion',
        fecha_registro = '$this->fecha_registro',
        observaciones = '$this->observaciones'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM interlocutores_comerciales WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
