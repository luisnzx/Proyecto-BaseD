<?php
// navbar.php - Incluir en todas las páginas protegidas
// Define $paginaActiva antes de hacer el include. Ej: $paginaActiva = 'pagina1';
?>
<nav>
    <span class="logo">&#127760; MiSitio</span>
    <ul>
        <li><a href="pagina1.php" <?php echo (isset($paginaActiva) && $paginaActiva=='pagina1') ? 'class="active"' : ''; ?>>Página 1</a></li>
        <li><a href="pagina2.php" <?php echo (isset($paginaActiva) && $paginaActiva=='pagina2') ? 'class="active"' : ''; ?>>Página 2</a></li>
        <li><a href="pagina3.php" <?php echo (isset($paginaActiva) && $paginaActiva=='pagina3') ? 'class="active"' : ''; ?>>Página 3</a></li>
        <li><a href="logout.php" class="exit">Salir</a></li>
    </ul>
</nav>
