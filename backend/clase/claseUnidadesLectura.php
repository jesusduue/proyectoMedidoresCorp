<?php
require_once('utilidad.php');

class unidades_lectura extends utilidad
{
    public $id;
    public $cicnor;
    public $itin;
    public $tan;
    public $ruta;
    public $sector;
    public $direccion;
    public $dia_toma_lectura;
    public $id_ciau;
    public $id_circuito;
    public $titulo_original;
    public $archivo_origen;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO unidades_lectura
        (cicnor, itin, tan, ruta, sector, direccion, dia_toma_lectura, id_ciau, id_circuito, titulo_original, archivo_origen)
        VALUES (
        '$this->cicnor',
        '$this->itin',
        '$this->tan',
        '$this->ruta',
        '$this->sector',
        '$this->direccion',
        '$this->dia_toma_lectura',
        '$this->id_ciau',
        '$this->id_circuito',
        '$this->titulo_original',
        '$this->archivo_origen')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM unidades_lectura";
        return $this->ejecutar();
    }

    public function mostrar_unidad_lectura()
    {
        $this->consultaBD = "SELECT * FROM unidades_lectura WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE unidades_lectura
        SET
        cicnor = '$this->cicnor',
        itin = '$this->itin',
        tan = '$this->tan',
        ruta = '$this->ruta',
        sector = '$this->sector',
        direccion = '$this->direccion',
        dia_toma_lectura = '$this->dia_toma_lectura',
        id_ciau = '$this->id_ciau',
        id_circuito = '$this->id_circuito',
        titulo_original = '$this->titulo_original',
        archivo_origen = '$this->archivo_origen'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM unidades_lectura WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
