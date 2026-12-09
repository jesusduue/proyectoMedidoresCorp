<?php
require_once('utilidad.php');

class historial extends utilidad
{
    public $id;
    public $tabla_afectada;
    public $id_registro;
    public $accion;
    public $detalle;
    public $motivo;
    public $usuario_sistema;
    public $fecha;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO historial
        (tabla_afectada, id_registro, accion, detalle, motivo, usuario_sistema, fecha)
        VALUES (
        '$this->tabla_afectada',
        '$this->id_registro',
        '$this->accion',
        '$this->detalle',
        '$this->motivo',
        '$this->usuario_sistema',
        '$this->fecha')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM historial";
        return $this->ejecutar();
    }

    public function mostrar_historial()
    {
        $this->consultaBD = "SELECT * FROM historial WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE historial
        SET
        tabla_afectada = '$this->tabla_afectada',
        id_registro = '$this->id_registro',
        accion = '$this->accion',
        detalle = '$this->detalle',
        motivo = '$this->motivo',
        usuario_sistema = '$this->usuario_sistema',
        fecha = '$this->fecha'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM historial WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
