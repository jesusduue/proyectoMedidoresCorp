<?php
require_once('utilidad.php');

class medidores extends utilidad
{
    public $id;
    public $numero_serie;
    public $numero_medidor;
    public $id_contrato;
    public $marca;
    public $modelo;
    public $estado;
    public $fecha_instalacion;
    public $observaciones;
    public $archivo_origen;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO medidores
        (numero_serie, numero_medidor, id_contrato, marca, modelo, estado, fecha_instalacion, observaciones, archivo_origen)
        VALUES (
        '$this->numero_serie',
        '$this->numero_medidor',
        '$this->id_contrato',
        '$this->marca',
        '$this->modelo',
        '$this->estado',
        '$this->fecha_instalacion',
        '$this->observaciones',
        '$this->archivo_origen')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM medidores";
        return $this->ejecutar();
    }

    public function mostrar_medidor()
    {
        $this->consultaBD = "SELECT * FROM medidores WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE medidores
        SET
        numero_serie = '$this->numero_serie',
        numero_medidor = '$this->numero_medidor',
        id_contrato = '$this->id_contrato',
        marca = '$this->marca',
        modelo = '$this->modelo',
        estado = '$this->estado',
        fecha_instalacion = '$this->fecha_instalacion',
        observaciones = '$this->observaciones',
        archivo_origen = '$this->archivo_origen'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM medidores WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
