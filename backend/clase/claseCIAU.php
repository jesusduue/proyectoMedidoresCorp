<?php
require_once('utilidad.php');

class ciau extends utilidad
{
    public $id;
    public $nombre;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO ciau
        (nombre)
        VALUES (
        '$this->nombre')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM ciau";
        return $this->ejecutar();
    }

    public function mostrar_ciau()
    {
        $this->consultaBD = "SELECT * FROM ciau WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE ciau
        SET
        nombre = '$this->nombre'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM ciau WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
