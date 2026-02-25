<?php
session_start();

if(!isset($_SESSION['usuario'])) {
    header('Location: index.html');
    exit;
}

$usuario = $_SESSION['usuario'];
$paginaActiva = 'pagina2';
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Página 2</title>
    <link rel="stylesheet" href="style.css">
    <style>
        body { background-color: #f0f4f8; }
    </style>
</head>
<body>

<?php include 'navbar.php'; ?>

<div class="content">
    <h1>Página 2</h1>
    <p>Bienvenido, <strong><?php echo htmlspecialchars($usuario); ?></strong>.</p>
    <p>Este es el contenido de la segunda página. Puedes añadir aquí lo que necesites.</p>

    <div class="card">
        <p>📄 Contenido de ejemplo para la Página 2.</p>
        <p>Sesión activa como: <strong><?php echo htmlspecialchars($usuario); ?></strong></p>
    </div>
</div>

</body>
</html>
