<?php
/**
 * Plantilla local para Mercado Pago Checkout Pro.
 * Copiar como config/mercadopago.local.php y completar con credenciales propias.
 * No compartir ni incluir el archivo local con Access Token en entregas públicas.
 */
if (!defined('MP_ACCESS_TOKEN')) {
    define('MP_ACCESS_TOKEN', 'PEGAR_ACCESS_TOKEN_DE_PRUEBA');
}
if (!defined('MP_WEBHOOK_SECRET')) {
    define('MP_WEBHOOK_SECRET', 'PEGAR_CLAVE_SECRETA_DEL_WEBHOOK');
}
if (!defined('MP_PUBLIC_BASE_URL')) {
    // URL HTTPS pública del proyecto para notificaciones externas; localhost no recibe webhooks.
    define('MP_PUBLIC_BASE_URL', 'https://tu-dominio-publico/proyecto-final-veterinaria');
}
if (!defined('MP_CA_BUNDLE')) {
    // Dejar vacío salvo que cURL en XAMPP indique un error de certificado CA.
    define('MP_CA_BUNDLE', '');
}
