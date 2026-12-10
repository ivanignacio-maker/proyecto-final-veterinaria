<?php
require_once __DIR__ . '/../config/config.php';

if (!empty($_SESSION['admin_id'])) {
    header('Location: ' . url('admin/veterinarias.php'));
} else {
    header('Location: ' . url('admin/login.php'));
}
exit;
