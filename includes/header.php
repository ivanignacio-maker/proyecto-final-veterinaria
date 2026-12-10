<?php 
require_once __DIR__ . '/../config/config.php'; 
$currentScript = basename($_SERVER['PHP_SELF'] ?? '');
$isClientPortal = !empty($_SESSION['client_id']);
$isVeterinaryPortal = !empty($_SESSION['clinic_id']);
$isAdminPortal = !empty($_SESSION['admin_id']);
$vetRole = $isVeterinaryPortal ? vet_current_role() : '';   // jefe | doctor | recepcionista
$vetSeesClinical = in_array($vetRole, ['jefe', 'doctor'], true);   // historiales médicos
$showInteractiveGrid = $isVeterinaryPortal;
$resolvedBodyClass = trim((string)($bodyClass ?? '') . ($isClientPortal ? ' client-portal' : '') . ($isVeterinaryPortal ? ' veterinary-portal' : '') . ($isAdminPortal ? ' admin-portal' : ''));
$showAdminPattern = $isAdminPortal;

// =========================================================================
// OBTENER DATOS ACTUALIZADOS (Nombre, Apellido y Avatar) DEL USUARIO LOGUEADO
// =========================================================================
$headerAvatarUrl = url('assets/persona_generica.webp');
$headerFullName = '';

if ($isVeterinaryPortal && !empty($_SESSION['vet_user_id'])) {
    try {
        $stHeader = db()->prepare("SELECT nombre, apellido, avatar_path FROM vet_users WHERE id = ?");
        $stHeader->execute([$_SESSION['vet_user_id']]);
        $vetUserHeader = $stHeader->fetch();
        if ($vetUserHeader) {
            $nombre = trim($vetUserHeader['nombre'] ?? '');
            $apellido = trim($vetUserHeader['apellido'] ?? '');
            $headerFullName = trim($nombre . ' ' . $apellido);
            if ($headerFullName === '') {
                $headerFullName = $_SESSION['vet_username'] ?? 'Veterinario';
            }
            if (!empty($vetUserHeader['avatar_path'])) {
                $headerAvatarUrl = url('uploads/' . $vetUserHeader['avatar_path']);
            } else {
                $headerAvatarUrl = url('assets/veterinario_generico.webp');
            }
        }
    } catch (Throwable $e) {
        $headerAvatarUrl = url('assets/veterinario_generico.webp');
    }
} elseif ($isClientPortal) {
    try {
        $stHeader = db()->prepare("SELECT nombre, apellido, avatar_path FROM clients WHERE id = ?");
        $stHeader->execute([$_SESSION['client_id']]);
        $clientHeader = $stHeader->fetch();
        if ($clientHeader) {
            $nombre = trim($clientHeader['nombre'] ?? '');
            $apellido = trim($clientHeader['apellido'] ?? '');
            $headerFullName = trim($nombre . ' ' . $apellido);
            if ($headerFullName === '') {
                $headerFullName = $_SESSION['client_name'] ?? 'Tutor';
            }
            if (!empty($clientHeader['avatar_path'])) {
                $headerAvatarUrl = url('archivo_avatar.php?id=' . (int)$_SESSION['client_id']);
            }
        }
    } catch (Throwable $e) {
        $headerAvatarUrl = url('assets/persona_generica.webp');
    }
}
?>
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <script>
        (function () {
            var t = null;
            try { t = localStorage.getItem('vetcare-theme'); } catch (e) {}
            if (t !== 'dark' && t !== 'light') t = matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
    <title><?= e($pageTitle ?? 'Plataforma de Gestión Veterinaria') ?> | <?= APP_NAME ?></title>
    <meta name="description" content="<?= e($pageDescription ?? 'Plataforma médica veterinaria integral. Historias clínicas unificadas, gestión de stock, libreta sanitaria digital para tutores y migración asistida sin costo.') ?>">
    
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,400..700;1,9..40,400..700&family=Manrope:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" integrity="sha512-DTOQO9RWCH3ppGqcWaEA1BIZOC6xxalwEsw9c2QQeAIftl+Vegovlnee1c9QX4TctnWMn13TZye+giMm8e2LwA==" crossorigin="anonymous" referrerpolicy="no-referrer">
    
    <link rel="stylesheet" href="<?= url('assets/style.css') ?>?v=28">
    <link rel="stylesheet" href="<?= url('assets/public.css') ?>?v=85">
    <link rel="stylesheet" href="<?= url('assets/dark.generated.css') ?>?v=5">
    <link rel="stylesheet" href="<?= url('assets/dark.css') ?>?v=67">
    <link rel="stylesheet" href="<?= url('assets/date-selectors.css') ?>?v=<?= filemtime(__DIR__ . '/../assets/date-selectors.css') ?>">
    <link rel="icon" href="<?= url('assets/logo.webp') ?>?v=4" type="image/webp">
    <script>
        window.BASE_URL = <?= json_encode(BASE_URL) ?>;
        window.PET_GENERIC_AVATARS = {
            dog: <?= json_encode(url('assets/perro_generico.webp')) ?>,
            cat: <?= json_encode(url('assets/gato_generico.webp')) ?>,
            bird: <?= json_encode(url('assets/ave_generico.webp')) ?>,
            rodent: <?= json_encode(url('assets/roedor_generico.webp')) ?>,
            reptile: <?= json_encode(url('assets/reptil_generico.webp')) ?>,
            other: <?= json_encode(url('assets/otro_generico.webp')) ?>
        };
    </script>
</head>
<body class="<?= e($resolvedBodyClass) ?>">
    <?php if ($showAdminPattern): ?>
        <div class="admin-background-pattern" aria-hidden="true"></div>
    <?php endif; ?>
    <?php if ($showInteractiveGrid): ?>
        <svg id="portalInteractiveGridBackground" aria-hidden="true" focusable="false"></svg>
    <?php elseif ($isClientPortal): ?>
        <canvas id="clientTopographyBackground" aria-hidden="true"></canvas>
    <?php endif; ?>
    <header class="topbar public-topbar<?= !empty($_SESSION['clinic_id']) ? ' topbar-vet' : '' ?>">
        <div class="topbar-inner">
            <?php 
            $brandUrl = url('index.php');
            if (!empty($_SESSION['clinic_id'])) $brandUrl = vet_home_url($vetRole);
            elseif (!empty($_SESSION['client_id'])) $brandUrl = url('cliente/mascotas.php');
            elseif (!empty($_SESSION['admin_id'])) $brandUrl = url('admin/veterinarias.php');

            $adminNewRequests = 0;
            $adminNewMessages = 0;
            if (!empty($_SESSION['admin_id'])) {
                try {
                    $adminNewRequests = (int)db()->query("SELECT COUNT(*) FROM plan_requests WHERE status = 'nueva'")->fetchColumn();
                    $adminNewMessages = (int)db()->query("SELECT COUNT(*) FROM support_messages WHERE status = 'nuevo'")->fetchColumn();
                } catch (Throwable $e) {}
            }
            ?>
            <a class="brand" href="<?= $brandUrl ?>" title="<?= APP_NAME ?> - Gestión Veterinaria">
                <img src="<?= url('assets/logo.webp') ?>?v=4" alt="<?= APP_NAME ?>" class="brand-icon-img">
                <div class="brand-text-group">
                    <span class="brand-name"><?= APP_NAME ?></span>
                    <span class="brand-tagline">
                        <?php if (!empty($_SESSION['clinic_name'])): ?>
                            <?= e_name($_SESSION['clinic_name']) ?>
                        <?php elseif (!empty($_SESSION['admin_id'])): ?>
                            Panel Administrador
                        <?php elseif (!empty($_SESSION['client_id'])): ?>
                            Portal Tutores
                        <?php else: ?>
                            Gestión Clínica &amp; Tutores
                        <?php endif; ?>
                    </span>
                </div>
            </a>

            <!-- Navegación de Escritorio -->
            <nav class="desktop-nav">
                <?php if (!empty($_SESSION['clinic_id'])): ?>
                    <?php if ($vetSeesClinical): ?>
                    <a href="<?= url('dashboard.php') ?>" class="<?= $currentScript === 'dashboard.php' ? 'active-nav' : '' ?>">Inicio</a>
                    <a href="<?= url('clientes/buscar.php') ?>" class="<?= $currentScript === 'buscar.php' && (strpos($_SERVER['SCRIPT_NAME'] ?? '', '/clientes/') !== false || strpos($_SERVER['SCRIPT_NAME'] ?? '', '/mascotas/') !== false) ? 'active-nav' : '' ?>">Buscar cliente o mascota</a>
                    <a href="<?= url('clientes/nuevo.php') ?>" class="<?= $currentScript === 'nuevo.php' ? 'active-nav' : '' ?>">+ Nuevo cliente</a>
                    <a href="<?= url('historial/index.php') ?>" class="<?= $currentScript === 'index.php' && strpos($_SERVER['SCRIPT_NAME'] ?? '', '/historial/') !== false ? 'active-nav' : '' ?>">Historial</a>
                    <?php endif; ?>
                    <a href="<?= url('turnos/index.php') ?>" class="<?= $currentScript === 'index.php' && strpos($_SERVER['SCRIPT_NAME'] ?? '', '/turnos/') !== false ? 'active-nav' : '' ?>">Turnos</a>
                    <?php if (vet_is_owner($vetRole)): ?>
                    <a href="<?= url('stock/index.php') ?>" class="<?= $currentScript === 'index.php' && strpos($_SERVER['SCRIPT_NAME'] ?? '', '/stock/') !== false ? 'active-nav' : '' ?>">Stock</a>
                    <a href="<?= url('veterinaria/usuarios.php') ?>" class="<?= ($currentScript === 'usuarios.php' || strpos($_SERVER['SCRIPT_NAME'] ?? '', '/veterinaria/') !== false) ? 'active-nav' : '' ?>">Usuarios</a>
                    <?php endif; ?>
                    <a href="<?= url('ayuda.php') ?>" class="<?= $currentScript === 'ayuda.php' ? 'active-nav' : '' ?>">Ayuda</a>
                    <span class="nav-divider"></span>
                    
                    <div class="user-profile-header">
                        <div class="user-avatar-initial">
                            <img src="<?= e($headerAvatarUrl) ?>" alt="Foto de <?= e_name($headerFullName) ?>">
                        </div>
                        <div class="user-meta-header">
                            <span class="user-meta-name"><?= e_name($headerFullName) ?></span>
                            <span class="user-meta-role"><?= e_name($_SESSION['clinic_name'] ?? 'Clínica') ?></span>
                        </div>
                    </div>
                    
                    <a href="<?= url('logout.php') ?>" class="btn-nav-outline" title="Cerrar sesión segura">Cerrar sesión</a>

                <?php elseif (!empty($_SESSION['client_id'])): ?>
                    <a href="<?= url('cliente/mascotas.php') ?>" class="<?= $currentScript === 'mascotas.php' ? 'active-nav' : '' ?>">Mis mascotas</a>
                    <a href="<?= url('cliente/turnos.php') ?>" class="<?= $currentScript === 'turnos.php' ? 'active-nav' : '' ?>">Turnos</a>
                    <a href="<?= url('cliente/veterinarias_cercanas.php') ?>" class="<?= $currentScript === 'veterinarias_cercanas.php' ? 'active-nav' : '' ?>">Veterinarias cercanas</a>
                    <a href="<?= url('ayuda.php') ?>" class="<?= $currentScript === 'ayuda.php' ? 'active-nav' : '' ?>">Ayuda</a>
                    <span class="nav-divider"></span>
                    <div class="user-profile-header">
                        <div class="user-avatar-initial">
                            <img src="<?= e($headerAvatarUrl) ?>" alt="Foto de <?= e_name($headerFullName) ?>">
                        </div>
                        <div class="user-meta-header">
                            <span class="user-meta-name"><?= e_name($headerFullName) ?></span>
                            <span class="user-meta-role">Libreta Digital</span>
                        </div>
                    </div>
                    <a href="<?= url('cliente/logout.php') ?>" class="btn-nav-outline">Cerrar sesión</a>

                <?php elseif (!empty($_SESSION['admin_id'])): ?>
                    <a href="<?= url('admin/veterinarias.php') ?>" class="<?= in_array($currentScript, ['veterinarias.php', 'editar_veterinaria.php', 'soporte_veterinaria.php'], true) ? 'active-nav' : '' ?>">
                        <i class="fa-solid fa-hospital" style="margin-right: 5px;"></i> Veterinarias
                    </a>
                    <a href="<?= url('admin/clientes.php') ?>" class="<?= in_array($currentScript, ['clientes.php', 'editar_cliente.php'], true) ? 'active-nav' : '' ?>">
                        <i class="fa-solid fa-users" style="margin-right: 5px;"></i> Dueños / Tutores
                    </a>
                    <a href="<?= url('admin/solicitudes.php') ?>" class="<?= $currentScript === 'solicitudes.php' ? 'active-nav' : '' ?>">
                        <i class="fa-solid fa-file-signature" style="margin-right: 5px;"></i> Solicitudes<?= $adminNewRequests ? ' (' . $adminNewRequests . ')' : '' ?>
                    </a>
                    <a href="<?= url('admin/mensajes.php') ?>" class="<?= $currentScript === 'mensajes.php' ? 'active-nav' : '' ?>">
                        <i class="fa-solid fa-headset" style="margin-right: 5px;"></i> Mensajes<?= $adminNewMessages ? ' (' . $adminNewMessages . ')' : '' ?>
                    </a>
                    <span class="nav-divider"></span>
                    <div class="user-profile-header">
                        <div class="user-avatar-initial">
                            <img src="<?= url('assets/admin_generico.jpg') ?>?v=1" alt="">
                        </div>
                        <div class="user-meta-header">
                            <span class="user-meta-name">Admin</span>
                            <span class="user-meta-role">Superadministrador</span>
                        </div>
                    </div>
                    <a href="<?= url('admin/logout.php') ?>" class="btn-nav-outline">Cerrar sesión</a>

                <?php else: ?>
                    <a href="<?= url('index.php') ?>" class="<?= $currentScript === 'index.php' ? 'active-nav' : '' ?>">Inicio</a>
                    <a href="<?= url('migracion.php') ?>" class="nav-link-badge <?= $currentScript === 'migracion.php' ? 'active-nav' : '' ?>">
                        Migración asistida <span class="badge-pill-micro">Gratis</span>
                    </a>
                    <a href="<?= url('planes.php') ?>" class="<?= $currentScript === 'planes.php' ? 'active-nav' : '' ?>">Planes</a>
                    <a href="<?= url('nosotros.php') ?>" class="<?= $currentScript === 'nosotros.php' ? 'active-nav' : '' ?>">Quiénes somos</a>
                    <a href="<?= url('contacto.php') ?>" class="<?= $currentScript === 'contacto.php' ? 'active-nav' : '' ?>">Contacto</a>
                    
                    <div class="nav-actions">
                        <a href="<?= url('login.php') ?>" class="btn-nav-login">
                            <span class="login-dot"></span> Iniciar sesión
                        </a>
                    </div>
                <?php endif; ?>
            </nav>

            <div class="topbar-actions">
                <button type="button" class="theme-toggle" id="themeToggleBtn" aria-label="Cambiar a modo oscuro" title="Cambiar tema">
                    <i class="fa-solid fa-moon"></i>
                    <i class="fa-solid fa-sun"></i>
                </button>

                <button type="button" class="mobile-menu-toggle" id="mobileMenuBtn" aria-label="Abrir menú de navegación">
                    <span class="hamburger-bar"></span>
                    <span class="hamburger-bar"></span>
                    <span class="hamburger-bar"></span>
                </button>
            </div>
        </div>

        <!-- Menú Móvil Desplegable -->
        <div class="mobile-nav-drawer" id="mobileNavDrawer">
            <div class="mobile-nav-content">
                <?php if (!empty($_SESSION['clinic_id'])): ?>
                    <div style="padding: 10px 14px; background: rgba(35, 119, 101, 0.08); border-radius: 10px; margin-bottom: 8px;">
                        <strong><i class="fa-solid fa-hospital" style="color: var(--green);"></i> <?= e($_SESSION['clinic_name'] ?? 'Clínica') ?></strong>
                        <div style="font-size: 12px; color: var(--muted);">Usuario: <?= e($headerFullName) ?></div>
                    </div>
                    <?php if ($vetSeesClinical): ?>
                    <a href="<?= url('dashboard.php') ?>"><i class="fa-solid fa-chart-line"></i> Panel principal</a>
                    <a href="<?= url('clientes/buscar.php') ?>"><i class="fa-solid fa-magnifying-glass"></i> Buscar cliente o mascota</a>
                    <a href="<?= url('clientes/nuevo.php') ?>"><i class="fa-solid fa-user-plus"></i> Nuevo cliente</a>
                    <a href="<?= url('historial/index.php') ?>"><i class="fa-solid fa-book-medical"></i> Historial clínico</a>
                    <?php endif; ?>
                    <a href="<?= url('turnos/index.php') ?>"><i class="fa-solid fa-calendar-check"></i> Gestión de turnos</a>
                    <?php if (vet_is_owner($vetRole)): ?>
                    <a href="<?= url('stock/index.php') ?>"><i class="fa-solid fa-boxes-stacked"></i> Control de stock</a>
                    <a href="<?= url('veterinaria/usuarios.php') ?>"><i class="fa-solid fa-users-gear"></i> Gestión de usuarios</a>
                    <?php endif; ?>
                    <a href="<?= url('ayuda.php') ?>"><i class="fa-solid fa-life-ring"></i> Ayuda y soporte</a>
                    <a href="<?= url('logout.php') ?>" class="mobile-nav-logout"><i class="fa-solid fa-right-from-bracket"></i> Cerrar sesión</a>

                <?php elseif (!empty($_SESSION['client_id'])): ?>
                    <a href="<?= url('cliente/mascotas.php') ?>"><i class="fa-solid fa-paw"></i> Mis mascotas</a>
                    <a href="<?= url('cliente/turnos.php') ?>"><i class="fa-solid fa-calendar-check"></i> Mis turnos</a>
                    <a href="<?= url('cliente/veterinarias_cercanas.php') ?>"><i class="fa-solid fa-location-dot"></i> Veterinarias cercanas</a>
                    <a href="<?= url('ayuda.php') ?>"><i class="fa-solid fa-life-ring"></i> Ayuda y soporte</a>
                    <a href="<?= url('cliente/logout.php') ?>" class="mobile-nav-logout"><i class="fa-solid fa-right-from-bracket"></i> Cerrar sesión</a>

                <?php elseif (!empty($_SESSION['admin_id'])): ?>
                    <a href="<?= url('admin/veterinarias.php') ?>" class="<?= in_array($currentScript, ['veterinarias.php', 'editar_veterinaria.php', 'soporte_veterinaria.php'], true) ? 'active' : '' ?>"><i class="fa-solid fa-hospital"></i> Gestión de veterinarias</a>
                    <a href="<?= url('admin/clientes.php') ?>" class="<?= in_array($currentScript, ['clientes.php', 'editar_cliente.php'], true) ? 'active' : '' ?>"><i class="fa-solid fa-users"></i> Gestión de dueños / tutores</a>
                    <a href="<?= url('admin/solicitudes.php') ?>" class="<?= $currentScript === 'solicitudes.php' ? 'active' : '' ?>"><i class="fa-solid fa-file-signature"></i> Solicitudes de alta<?= $adminNewRequests ? ' (' . $adminNewRequests . ')' : '' ?></a>
                    <a href="<?= url('admin/mensajes.php') ?>" class="<?= $currentScript === 'mensajes.php' ? 'active' : '' ?>"><i class="fa-solid fa-headset"></i> Mensajes de soporte<?= $adminNewMessages ? ' (' . $adminNewMessages . ')' : '' ?></a>
                    <a href="<?= url('admin/logout.php') ?>" class="mobile-nav-logout"><i class="fa-solid fa-right-from-bracket"></i> Cerrar sesión</a>

                <?php else: ?>
                    <a href="<?= url('index.php') ?>" class="<?= $currentScript === 'index.php' ? 'active' : '' ?>"><i class="fa-solid fa-house"></i> Inicio</a>
                    <a href="<?= url('migracion.php') ?>" class="<?= $currentScript === 'migracion.php' ? 'active' : '' ?>"><i class="fa-solid fa-truck-ramp-box"></i> Migración asistida sin costo</a>
                    <a href="<?= url('planes.php') ?>" class="<?= $currentScript === 'planes.php' ? 'active' : '' ?>"><i class="fa-solid fa-credit-card"></i> Planes y Precios</a>
                    <a href="<?= url('nosotros.php') ?>" class="<?= $currentScript === 'nosotros.php' ? 'active' : '' ?>"><i class="fa-solid fa-users"></i> Quiénes somos</a>
                    <a href="<?= url('contacto.php') ?>" class="<?= $currentScript === 'contacto.php' ? 'active' : '' ?>"><i class="fa-solid fa-envelope"></i> Contacto y Soporte</a>
                    <a href="<?= url('terminos.php') ?>" class="<?= $currentScript === 'terminos.php' ? 'active' : '' ?>"><i class="fa-solid fa-file-contract"></i> Términos para veterinarias</a>
                    <div class="mobile-nav-buttons">
                        <a href="<?= url('login.php') ?>" class="btn-mobile-login"><i class="fa-solid fa-right-to-bracket"></i> Iniciar sesión</a>
                    </div>
                <?php endif; ?>
            </div>
        </div>
    </header>
    
    <script>
        (function () {
            var btn = document.getElementById('themeToggleBtn');
            var root = document.documentElement;
            function sync() {
                btn.setAttribute('aria-label', root.getAttribute('data-theme') === 'dark' ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro');
            }
            sync();
            btn.addEventListener('click', function () {
                var next = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
                root.classList.add('theme-switching');
                root.setAttribute('data-theme', next);
                try { localStorage.setItem('vetcare-theme', next); } catch (e) {}
                sync();
                setTimeout(function () { root.classList.remove('theme-switching'); }, 350);
            });
        })();
    </script>

    <main class="<?= !empty($isLanding) ? 'main-landing' : 'container' ?>">
        <?php show_flash(); ?>
