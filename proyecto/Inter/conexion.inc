<?php
// ============================================
// CONEXIÓN A BASE DE DATOS MySQL con PDO
// ============================================

$usuariobd = "root";
$passwdbd  = "";
$host      = "localhost";
$dbname    = "GestionTaller";

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$dbname;charset=utf8mb4",
        $usuariobd,
        $passwdbd,
        [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
        ]
    );
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["error" => "Error de conexión a la base de datos"]);
    exit;
}
?>
