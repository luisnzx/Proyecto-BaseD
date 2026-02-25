<?php
// ============================================
// HOME - Página principal (protegida por sesión)
// ============================================
session_start();

// Incluir conexión a BD
require_once 'conexion.inc';

// Comprobar si el usuario tiene sesión activa
if (!isset($_SESSION['usuario'])) {
    // No tiene sesión → volver al login
    header('Location: index.html');
    exit;
}

// Datos de la sesión
$nombre    = $_SESSION['nombre'];
$apellidos = $_SESSION['apellidos'];
$rol       = $_SESSION['rol'];
$email     = $_SESSION['usuario'];
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Home - Gestión Taller</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<!-- NAVBAR -->
<nav>
    <div class="logo">🔧 Gestión Taller</div>
    <ul>
        <li><a href="home.php" class="active">Inicio</a></li>
        <li><a href="logout.php" class="exit">Cerrar Sesión</a></li>
    </ul>
</nav>

<!-- CONTENIDO -->
<div class="content">
    <h1>Bienvenido, <?php echo htmlspecialchars($nombre . ' ' . $apellidos); ?></h1>
    <p>Rol: <strong><?php echo htmlspecialchars($rol); ?></strong></p>
    <p>Email: <strong><?php echo htmlspecialchars($email); ?></strong></p>

    <div class="card">
        <h2>Panel de Gestión del Taller</h2>
        <p>Has iniciado sesión correctamente en el sistema de Gestión del Taller.</p>
        <p>Desde aquí podrás gestionar máquinas, órdenes de trabajo, incidencias y más.</p>
    </div>
</div>

</body>
</html>
