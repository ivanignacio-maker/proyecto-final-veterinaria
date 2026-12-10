<?php
require_once __DIR__ . '/../config/config.php';

// La entrada administrativa comparte la pantalla visual con los otros perfiles,
// pero la autenticación de administrador sigue procesándose en esta ruta.
$_GET['tipo'] = 'admin';
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {
    $_POST['tipo'] = 'admin';
    if (!isset($_POST['identity']) && isset($_POST['email'])) {
        $_POST['identity'] = $_POST['email'];
    }
}

require __DIR__ . '/../login.php';
