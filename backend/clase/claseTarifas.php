<?php
require_once('utilidad.php');

class tarifas extends utilidad
{
    public $id;
    public $codigo;
    public $nombre;
    public $tipo;
    public $cargo_fijo;
    public $precio_kwh;
    public $cargo_demanda;
    public $subsidio_porcentaje;
    public $vigente_desde;
    public $activa;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO tarifas
        (codigo, nombre, tipo, cargo_fijo, precio_kwh, cargo_demanda, subsidio_porcentaje, vigente_desde, activa)
        VALUES (
        '$this->codigo',
        '$this->nombre',
        '$this->tipo',
        '$this->cargo_fijo',
        '$this->precio_kwh',
        '$this->cargo_demanda',
        '$this->subsidio_porcentaje',
        '$this->vigente_desde',
        '$this->activa')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM tarifas";
        return $this->ejecutar();
    }

    public function mostrar_tarifa()
    {
        $this->consultaBD = "SELECT * FROM tarifas WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE tarifas
        SET
        codigo = '$this->codigo',
        nombre = '$this->nombre',
        tipo = '$this->tipo',
        cargo_fijo = '$this->cargo_fijo',
        precio_kwh = '$this->precio_kwh',
        cargo_demanda = '$this->cargo_demanda',
        subsidio_porcentaje = '$this->subsidio_porcentaje',
        vigente_desde = '$this->vigente_desde',
        activa = '$this->activa'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM tarifas WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
