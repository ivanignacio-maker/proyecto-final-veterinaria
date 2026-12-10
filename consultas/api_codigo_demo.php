<?php
require_once __DIR__ . '/../config/config.php';
require_vet();

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['ok' => false, 'error' => 'Método no permitido.']);
    exit;
}

csrf_check();
$petId = (int)($_POST['pet_id'] ?? 0);
if ($petId <= 0) {
    http_response_code(400);
    echo json_encode(['ok' => false, 'error' => 'No se indicó una mascota válida.']);
    exit;
}

try {
    $q = db()->prepare('SELECT client_id FROM pets WHERE id = ? LIMIT 1');
    $q->execute([$petId]);
    $clientId = (int)$q->fetchColumn();
    if ($clientId <= 0) {
        http_response_code(404);
        echo json_encode(['ok' => false, 'error' => 'No se encontró la mascota para generar el código.']);
        exit;
    }

    $code = generate_pet_demo_access_code($petId, $clientId);
    audit_log('pet_access_code', $petId, 'demo_generated', ['expires_in_minutes' => 30]);

    echo json_encode([
        'ok' => true,
        'code' => $code,
        'formatted' => substr($code, 0, 3) . ' ' . substr($code, 3, 3),
        'expires_in_minutes' => 30,
        'message' => 'Código temporal de demostración generado.'
    ], JSON_UNESCAPED_UNICODE);
} catch (Throwable $e) {
    error_log('Error generando código demo de autorización: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode(['ok' => false, 'error' => 'No se pudo generar el código temporal.']);
}
