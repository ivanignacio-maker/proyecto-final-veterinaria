<?php
require_once __DIR__ . '/../config/config.php';
require_vet();

// Mantiene disponibles los enlaces existentes y lleva ambas búsquedas a la pantalla unificada.
$term = trim($_GET['q'] ?? '');
$destination = url('clientes/buscar.php');
if ($term !== '') {
    $destination .= '?' . http_build_query(['q' => $term]);
}

header('Location: ' . $destination, true, 302);
exit;
