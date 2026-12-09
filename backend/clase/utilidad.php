<?php
class utilidad
{
    private $nombreServidor;
    private $usuarioServidor;
    private $claveServidor;
    private $nombreBD;
    private $conexionBD;
    public $consultaBD;
    public $resultado;
    public $puntero;

    function __construct()
    {
        $this->nombreServidor = "localhost";
        $this->usuarioServidor = "root";
        $this->claveServidor = "";
        $this->nombreBD = "corpoelec_medidores";
        $this->conectar();
    }

    public function conectar()
    {
        $this->conexionBD = new mysqli($this->nombreServidor, $this->usuarioServidor, $this->claveServidor, $this->nombreBD);

        if ($this->conexionBD->connect_error) {
            die("error en la conexion" . $this->conexionBD->connect_error);
        }

        $this->conexionBD->set_charset("utf8mb4");
    }

    public function ejecutar()
    {
        return $this->conexionBD->query($this->consultaBD);
    }

    public function asignar_valor()
    {
        foreach ($_REQUEST as $atributo => $valor) {
            // asigna el valor de la variable $valor a la propiedad $atributo de la clase
            // "nombre" => "Juan" -> $this->nombre = "Juan";
            @$this->$atributo = $valor;
            // es como decir $this->nombre = $_REQUEST['nombre'];
            // $this->apellido = $_REQUEST['apellido'];
        }
    }

    public function extraer_dato()
    {
        return $this->puntero->fetch_assoc(); // funcion de php para recorrer las tablas en la base de datos
    }
}
?>
