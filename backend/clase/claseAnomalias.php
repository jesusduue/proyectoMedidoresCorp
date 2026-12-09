<?php
require_once('utilidad.php');

class anomalias extends utilidad
{
    public $id;
    public $id_medidor;
    public $tipo;
    public $descripcion;
    public $observacion;
    public $fecha;
    public $resuelta;
    public $fecha_resolucion;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO anomalias
        (id_medidor, tipo, descripcion, observacion, fecha, resuelta, fecha_resolucion)
        VALUES (
        '$this->id_medidor',
        '$this->tipo',
        '$this->descripcion',
        '$this->observacion',
        '$this->fecha',
        '$this->resuelta',
        '$this->fecha_resolucion')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM anomalias";
        return $this->ejecutar();
    }

    public function mostrar_anomalia()
    {
        $this->consultaBD = "SELECT * FROM anomalias WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE anomalias
        SET
        id_medidor = '$this->id_medidor',
        tipo = '$this->tipo',
        descripcion = '$this->descripcion',
        observacion = '$this->observacion',
        fecha = '$this->fecha',
        resuelta = '$this->resuelta',
        fecha_resolucion = '$this->fecha_resolucion'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM anomalias WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
