<?php
require_once('utilidad.php');

class cambios_nombre extends utilidad
{
    public $id;
    public $id_contrato;
    public $nombre_anterior;
    public $nombre_nuevo;
    public $cedula_anterior;
    public $cedula_nueva;
    public $motivo;
    public $fecha;
    public $usuario_sistema;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO cambios_nombre
        (id_contrato, nombre_anterior, nombre_nuevo, cedula_anterior, cedula_nueva, motivo, fecha, usuario_sistema)
        VALUES (
        '$this->id_contrato',
        '$this->nombre_anterior',
        '$this->nombre_nuevo',
        '$this->cedula_anterior',
        '$this->cedula_nueva',
        '$this->motivo',
        '$this->fecha',
        '$this->usuario_sistema')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM cambios_nombre";
        return $this->ejecutar();
    }

    public function mostrar_cambio_nombre()
    {
        $this->consultaBD = "SELECT * FROM cambios_nombre WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE cambios_nombre
        SET
        id_contrato = '$this->id_contrato',
        nombre_anterior = '$this->nombre_anterior',
        nombre_nuevo = '$this->nombre_nuevo',
        cedula_anterior = '$this->cedula_anterior',
        cedula_nueva = '$this->cedula_nueva',
        motivo = '$this->motivo',
        fecha = '$this->fecha',
        usuario_sistema = '$this->usuario_sistema'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM cambios_nombre WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
