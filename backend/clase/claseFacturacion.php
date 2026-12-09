<?php
require_once('utilidad.php');

class facturacion extends utilidad
{
    public $id;
    public $id_lectura;
    public $id_contrato;
    public $periodo;
    public $consumo_kwh;
    public $cargo_fijo;
    public $monto_energia;
    public $monto_demanda;
    public $subsidio;
    public $total_factura;
    public $fecha_emision;
    public $estado;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO facturacion
        (id_lectura, id_contrato, periodo, consumo_kwh, cargo_fijo, monto_energia, monto_demanda, subsidio, total_factura, fecha_emision, estado)
        VALUES (
        '$this->id_lectura',
        '$this->id_contrato',
        '$this->periodo',
        '$this->consumo_kwh',
        '$this->cargo_fijo',
        '$this->monto_energia',
        '$this->monto_demanda',
        '$this->subsidio',
        '$this->total_factura',
        '$this->fecha_emision',
        '$this->estado')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM facturacion";
        return $this->ejecutar();
    }

    public function mostrar_factura()
    {
        $this->consultaBD = "SELECT * FROM facturacion WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE facturacion
        SET
        id_lectura = '$this->id_lectura',
        id_contrato = '$this->id_contrato',
        periodo = '$this->periodo',
        consumo_kwh = '$this->consumo_kwh',
        cargo_fijo = '$this->cargo_fijo',
        monto_energia = '$this->monto_energia',
        monto_demanda = '$this->monto_demanda',
        subsidio = '$this->subsidio',
        total_factura = '$this->total_factura',
        fecha_emision = '$this->fecha_emision',
        estado = '$this->estado'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM facturacion WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
