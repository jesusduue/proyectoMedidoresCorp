<?php
require_once('utilidad.php');

class lecturas extends utilidad
{
    public $id;
    public $id_medidor;
    public $fecha_lectura;
    public $dia_toma_lectura;
    public $lector;
    public $fecha_sap;
    public $lectura_anterior;
    public $lectura_actual;
    public $consumo_kwh;
    public $observacion;
    public $archivo_origen;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO lecturas
        (id_medidor, fecha_lectura, dia_toma_lectura, lector, fecha_sap, lectura_anterior, lectura_actual, consumo_kwh, observacion, archivo_origen)
        VALUES (
        '$this->id_medidor',
        '$this->fecha_lectura',
        '$this->dia_toma_lectura',
        '$this->lector',
        '$this->fecha_sap',
        '$this->lectura_anterior',
        '$this->lectura_actual',
        '$this->consumo_kwh',
        '$this->observacion',
        '$this->archivo_origen')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM lecturas";
        return $this->ejecutar();
    }

    public function mostrar_lectura()
    {
        $this->consultaBD = "SELECT * FROM lecturas WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE lecturas
        SET
        id_medidor = '$this->id_medidor',
        fecha_lectura = '$this->fecha_lectura',
        dia_toma_lectura = '$this->dia_toma_lectura',
        lector = '$this->lector',
        fecha_sap = '$this->fecha_sap',
        lectura_anterior = '$this->lectura_anterior',
        lectura_actual = '$this->lectura_actual',
        consumo_kwh = '$this->consumo_kwh',
        observacion = '$this->observacion',
        archivo_origen = '$this->archivo_origen'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM lecturas WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
