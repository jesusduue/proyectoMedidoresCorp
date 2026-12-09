<?php
require_once('utilidad.php');

class contratos extends utilidad
{
    public $id;
    public $cuenta_contrato;
    public $id_ic;
    public $tipo;
    public $ctto_sigecom;
    public $tan;
    public $itin;
    public $ruta;
    public $clave_antigua;
    public $id_unidad_lectura;
    public $id_tarifa;
    public $actividad_economica;
    public $fecha_creacion;
    public $estado;
    public $eliminado;
    public $archivo_origen;
    public $fila_origen;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO contratos
        (cuenta_contrato, id_ic, tipo, ctto_sigecom, tan, itin, ruta, clave_antigua, id_unidad_lectura, id_tarifa, actividad_economica, fecha_creacion, estado, eliminado, archivo_origen, fila_origen)
        VALUES (
        '$this->cuenta_contrato',
        '$this->id_ic',
        '$this->tipo',
        '$this->ctto_sigecom',
        '$this->tan',
        '$this->itin',
        '$this->ruta',
        '$this->clave_antigua',
        '$this->id_unidad_lectura',
        '$this->id_tarifa',
        '$this->actividad_economica',
        '$this->fecha_creacion',
        '$this->estado',
        '$this->eliminado',
        '$this->archivo_origen',
        '$this->fila_origen')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM contratos WHERE eliminado = 0";
        return $this->ejecutar();
    }

    public function mostrar_contrato()
    {
        $this->consultaBD = "SELECT * FROM contratos WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE contratos
        SET
        cuenta_contrato = '$this->cuenta_contrato',
        id_ic = '$this->id_ic',
        tipo = '$this->tipo',
        ctto_sigecom = '$this->ctto_sigecom',
        tan = '$this->tan',
        itin = '$this->itin',
        ruta = '$this->ruta',
        clave_antigua = '$this->clave_antigua',
        id_unidad_lectura = '$this->id_unidad_lectura',
        id_tarifa = '$this->id_tarifa',
        actividad_economica = '$this->actividad_economica',
        fecha_creacion = '$this->fecha_creacion',
        estado = '$this->estado',
        eliminado = '$this->eliminado',
        archivo_origen = '$this->archivo_origen',
        fila_origen = '$this->fila_origen'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "UPDATE contratos SET eliminado = 1, estado = 'eliminado' WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
