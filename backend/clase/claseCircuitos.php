<?php
require_once('utilidad.php');

class circuitos extends utilidad
{
    public $id;
    public $id_ciau;
    public $nombre;

    public function registrar()
    {
        $this->consultaBD = "INSERT INTO circuitos
        (id_ciau, nombre)
        VALUES (
        '$this->id_ciau',
        '$this->nombre')";

        return $this->ejecutar();
    }

    public function mostrar()
    {
        $this->consultaBD = "SELECT * FROM circuitos";
        return $this->ejecutar();
    }

    public function mostrar_circuito()
    {
        $this->consultaBD = "SELECT * FROM circuitos WHERE id = '$this->id'";
        return $this->ejecutar();
    }

    public function modificar()
    {
        $this->consultaBD = "UPDATE circuitos
        SET
        id_ciau = '$this->id_ciau',
        nombre = '$this->nombre'
        WHERE id = '$this->id'";

        return $this->ejecutar();
    }

    public function eliminar()
    {
        $this->consultaBD = "DELETE FROM circuitos WHERE id = '$this->id'";
        return $this->ejecutar();
    }
}
?>
