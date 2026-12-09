<?php
require_once('utilidad.php');

class movimientos extends utilidad
{
    public $id;
    public $id_medidor;
    public $tipo;
    public $fecha;
    public $estado_anterior;
    public $estado_nuevo;
    public $motivo;
    public $usuario_sistema;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO movimientos
        (id_medidor, tipo, fecha, estado_anterior, estado_nuevo, motivo, usuario_sistema)
        VALUES (
        '$this->id_medidor',
        '$this->tipo',
        '$this->fecha',
        '$this->estado_anterior',
        '$this->estado_nuevo',
        '$this->motivo',
        '$this->usuario_sistema')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM movimientos";
        return $this->ejecutar();
    }

    public function mostrar_movimiento()
    {
        $this->consultaBD = "SELECT * FROM movimientos WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE movimientos
        SET
        id_medidor = '$this->id_medidor',
        tipo = '$this->tipo',
        fecha = '$this->fecha',
        estado_anterior = '$this->estado_anterior',
        estado_nuevo = '$this->estado_nuevo',
        motivo = '$this->motivo',
        usuario_sistema = '$this->usuario_sistema'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM movimientos WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
