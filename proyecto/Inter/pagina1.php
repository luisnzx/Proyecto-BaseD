<?php
session_start();

if(!isset($_SESSION['usuario'])) {
    header('Location: index.html');
    exit;
}

$usuario = $_SESSION['usuario'];
$archivoColores = 'colores.txt';

if(!file_exists($archivoColores)) {
    file_put_contents($archivoColores, '');
}

if(isset($_GET['color'])) {
    $colorNuevo = $_GET['color'];
    $lineas = file($archivoColores, FILE_IGNORE_NEW_LINES);
    $colores = array();
    foreach($lineas as $linea) {
        if(trim($linea) != '') {
            list($user, $col) = explode(':', $linea);
            $colores[$user] = $col;
        }
    }
    $colores[$usuario] = $colorNuevo;
    $contenido = '';
    foreach($colores as $user => $col) {
        $contenido .= "$user:$col\n";
    }
    file_put_contents($archivoColores, $contenido);
    $color = $colorNuevo;
} else {
    $color = 'white';
    if(file_exists($archivoColores)) {
        $lineas = file($archivoColores, FILE_IGNORE_NEW_LINES);
        foreach($lineas as $linea) {
            if(trim($linea) != '') {
                list($user, $col) = explode(':', $linea);
                if($user == $usuario) {
                    $color = $col;
                    break;
                }
            }
        }
    }
}

$paginaActiva = 'pagina1';
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Página 1</title>
    <link rel="stylesheet" href="style.css">
    <style>
        body { background-color: <?php echo htmlspecialchars($color); ?>; }
    </style>
</head>
<body>

<?php include 'navbar.php'; ?>

<div class="content">
    <h1>¡Hola, <?php echo htmlspecialchars($usuario); ?>!</h1>
    <p>Bienvenido a <strong>Página 1</strong>. Aquí puedes elegir tu color de fondo favorito.</p>

    <div class="card">
        <h3>Elige tu color de fondo:</h3>
        <div class="colores">
            <a href="?color=white"       style="background: white"       title="Blanco"></a>
            <a href="?color=lightblue"   style="background: lightblue"   title="Azul claro"></a>
            <a href="?color=lightgreen"  style="background: lightgreen"  title="Verde claro"></a>
            <a href="?color=lightyellow" style="background: lightyellow" title="Amarillo claro"></a>
            <a href="?color=lightpink"   style="background: lightpink"   title="Rosa claro"></a>
            <a href="?color=lightcoral"  style="background: lightcoral"  title="Coral"></a>
            <a href="?color=lavender"    style="background: lavender"    title="Lavanda"></a>
        </div>
        <small>El color se guarda por usuario en <code>colores.txt</code></small>
    </div>
</div>

</body>
</html>
