<?php
// ============================================
// API REST - Login de usuario
// Recibe POST con login y passwd
// Devuelve JSON con resultado
// ============================================
session_start();

// Incluir conexión a BD
require_once 'conexion.inc';

// Cabecera JSON para la respuesta
header('Content-Type: application/json; charset=utf-8');

// Solo acepta método POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(["ok" => false, "mensaje" => "Método no permitido"]);
    exit;
}

// Recoger datos del POST
$usuario = isset($_POST['login'])  ? trim($_POST['login'])  : '';
$passwd  = isset($_POST['passwd']) ? trim($_POST['passwd']) : '';

// Validar que no estén vacíos
if ($usuario === '' || $passwd === '') {
    echo json_encode(["ok" => false, "mensaje" => "Usuario y contraseña son obligatorios"]);
    exit;
}

// Consulta a la tabla usuarios por email
$query = "SELECT * FROM usuarios WHERE email = :usuario AND activo = 1";
$stmt  = $pdo->prepare($query);
$stmt->execute([':usuario' => $usuario]);
$respuesta = $stmt->fetch();

// Comprobar si se encontró el usuario y la contraseña coincide
if ($respuesta && $respuesta['password_hash'] === $passwd) {
    // Login correcto → guardar en sesión
    $_SESSION['usuario']    = $respuesta['email'];
    $_SESSION['nombre']     = $respuesta['nombre'];
    $_SESSION['apellidos']  = $respuesta['apellidos'];
    $_SESSION['rol']        = $respuesta['rol'];
    $_SESSION['id_usuario'] = $respuesta['id_usuario'];

    echo json_encode([
        "ok"      => true,
        "mensaje" => "Login correcto",
        "nombre"  => $respuesta['nombre'] . " " . $respuesta['apellidos'],
        "rol"     => $respuesta['rol']
    ]);
} else {
    // Login incorrecto
    echo json_encode(["ok" => false, "mensaje" => "Usuario o contraseña incorrectos"]);
}
?>