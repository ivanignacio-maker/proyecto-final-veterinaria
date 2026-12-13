<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../includes/geocoding.php';
require_admin();
csrf_check();

$error = '';

$old = [
    'name' => '', 'clinic_email' => '', 'cuit' => '', 'phone' => '',
    'available_days' => '', 'opening_time' => '', 'closing_time' => '',
    'street' => '', 'city' => '',
    'province' => '', 'username' => '', 'user_email' => '',
];

// ---- Alta a partir de una solicitud de contratación (admin/solicitudes.php → "Registrar veterinaria") ----
$solicitudId = (int)($_GET['solicitud'] ?? $_POST['solicitud_id'] ?? 0);
$solicitud = null;
if ($solicitudId > 0) {
    $qs = db()->prepare("SELECT * FROM plan_requests WHERE id = ? AND status = 'nueva'");
    $qs->execute([$solicitudId]);
    $solicitud = $qs->fetch() ?: null;
    if (!$solicitud) {
        flash('Esa solicitud ya fue registrada o descartada.');
        header('Location: ' . url('admin/solicitudes.php'));
        exit;
    }
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        // Se completan los campos con lo que cargó la veterinaria; el administrador solo revisa y define la contraseña.
        $old = [
            'name' => $solicitud['clinic_name'], 'clinic_email' => $solicitud['clinic_email'], 'cuit' => $solicitud['cuit'],
            'phone' => (string)$solicitud['phone'], 'available_days' => (string)$solicitud['available_days'],
            'opening_time' => (string)$solicitud['opening_time'], 'closing_time' => (string)$solicitud['closing_time'],
            'street' => $solicitud['street'], 'city' => $solicitud['city'], 'province' => $solicitud['province'],
            'username' => $solicitud['responsible_name'], 'user_email' => $solicitud['responsible_email'],
        ];
    }
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $name = format_name(trim($_POST['name'] ?? ''));
    $clinicEmail = trim($_POST['clinic_email'] ?? '');
    $cuit = trim($_POST['cuit'] ?? '');
    $phone = trim($_POST['phone'] ?? '');
    $availableDays = trim($_POST['available_days'] ?? '');
    $openingTime = ($_POST['opening_time'] ?? '') !== '' ? $_POST['opening_time'] : null;
    $closingTime = ($_POST['closing_time'] ?? '') !== '' ? $_POST['closing_time'] : null;
    $street = trim($_POST['street'] ?? '');
    $city = format_name(trim($_POST['city'] ?? ''));
    $province = trim($_POST['province'] ?? '');
    $username = format_name(trim($_POST['username'] ?? ''));
    $email = trim($_POST['user_email'] ?? '');
    $pass = $_POST['password'] ?? '';


    $old = [
        'name' => $name, 'clinic_email' => $clinicEmail, 'cuit' => $cuit, 'phone' => $phone,
        'available_days' => $availableDays, 'opening_time' => $openingTime ?? '',
        'closing_time' => $closingTime ?? '', 'street' => $street, 'city' => $city,
        'province' => $province, 'username' => $username, 'user_email' => $email,
    ];

    if (!$name || !filter_var($clinicEmail, FILTER_VALIDATE_EMAIL) || !filter_var($email, FILTER_VALIDATE_EMAIL) || !$username) {
        $error = 'Completá el nombre de la veterinaria, su correo y los datos del usuario inicial.';
    } elseif ($pass === '') {
        // El admin elige libremente la contraseña inicial (sin política).
        $error = 'Escribí la contraseña inicial del usuario.';
    } elseif ($street === '' || $city === '' || !in_array($province, ar_provinces(), true)
              || mb_strlen($street) > 180 || mb_strlen($city) > 120) {
        $error = 'Completá la dirección: provincia, localidad y calle con número.';
    } else {
        try {
            $pdo = db();
            $pdo->beginTransaction();

            $q = $pdo->prepare("INSERT INTO clinics(name, email, cuit, phone, available_days, opening_time, closing_time, street, city, province) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
            $q->execute([$name, $clinicEmail, $cuit, $phone ?: null, $availableDays ?: null, $openingTime, $closingTime, $street, $city, $province]);
            $id = (int)$pdo->lastInsertId();

            // El primer usuario de una clínica siempre es el Jefe (todos los permisos).
            $q = $pdo->prepare("INSERT INTO vet_users(clinic_id, username, email, role, password_hash) VALUES(?, ?, ?, 'jefe', ?)");
            $q->execute([$id, $username, $email, password_hash($pass, PASSWORD_DEFAULT)]);

            // Si venía de una solicitud de contratación, queda marcada como registrada y enlazada a la clínica.
            if ($solicitud) {
                $pdo->prepare("UPDATE plan_requests SET status = 'registrada', clinic_id = ? WHERE id = ? AND status = 'nueva'")
                    ->execute([$id, (int)$solicitud['id']]);
            }

            $pdo->commit();

            flash('Veterinaria y usuario creados con éxito.');
            header('Location: ' . url('admin/veterinarias.php'));
            exit;

        } catch (Throwable $ex) {
            if (isset($pdo) && $pdo->inTransaction()) {
                $pdo->rollBack();
            }
            error_log('Alta de veterinaria fallida: ' . $ex->getMessage());
            $error = 'No se pudo crear. Revisá que el nombre y correo no estén repetidos.';
        }
    }
}

if (isset($_GET['toggle'])) {
    $q = db()->prepare("UPDATE clinics SET active = 1 - active WHERE id = ?");
    $q->execute([(int)$_GET['toggle']]);

    flash('Estado de la veterinaria modificado.');
    header('Location: ' . url('admin/veterinarias.php'));
    exit;
}

$search = trim($_GET['q'] ?? '');

if ($search !== '') {
    $q = db()->prepare("
        SELECT c.*, COUNT(CASE WHEN u.active = 1 THEN u.id END) users
        FROM clinics c
        LEFT JOIN vet_users u ON u.clinic_id = c.id
        WHERE c.id = ? OR c.name LIKE ? OR c.email LIKE ? OR c.cuit LIKE ? OR c.city LIKE ?
        GROUP BY c.id
        ORDER BY c.name
    ");
    $term = "%{$search}%";
    $searchId = is_numeric($search) ? (int)$search : 0;
    $q->execute([$searchId, $term, $term, $term, $term]);
    $rows = $q->fetchAll();
} else {
    $rows = db()->query("
        SELECT c.*, COUNT(CASE WHEN u.active = 1 THEN u.id END) users
        FROM clinics c
        LEFT JOIN vet_users u ON u.clinic_id = c.id
        GROUP BY c.id
        ORDER BY c.name
    ")->fetchAll();
}

$provincesCities = ar_provinces_cities();

$pageTitle = 'Administrar veterinarias';
require __DIR__ . '/../includes/header.php';
?>

<div class="panel">
    <h1><i class="fa-solid fa-building" style="color: var(--green); margin-right: 8px;"></i>Administración de Veterinarias</h1>
    <p class="muted">El superadministrador crea la clínica, define su dirección y habilita su usuario inicial.</p>

    <?php if ($error): ?>
        <div class="notice error">
            <span class="notice-icon"><i class="fa-solid fa-triangle-exclamation"></i></span>
            <span><?= e($error) ?></span>
        </div>
    <?php endif; ?>

    <form method="post">
        <input type="hidden" name="csrf" value="<?= csrf_token() ?>">
        <?php if ($solicitud): ?>
            <input type="hidden" name="solicitud_id" value="<?= (int)$solicitud['id'] ?>">
            <div class="notice" style="margin-bottom: 16px;">
                <span class="notice-icon"><i class="fa-solid fa-file-signature"></i></span>
                <span>
                    Alta a partir de la <strong>solicitud #<?= (int)$solicitud['id'] ?></strong>
                    (<?= e(plan_payment_label($solicitud['payment_status'])) ?>).
                    Revisá los datos, definí una contraseña inicial y comunicásela al responsable
                    (<?= e($solicitud['responsible_email']) ?>).
                    <a href="<?= url('admin/solicitudes.php') ?>">Volver a las solicitudes</a>
                </span>
            </div>
        <?php endif; ?>
        <h2 style="font-size: 20px; margin-bottom: 16px;">Alta de nueva clínica veterinaria</h2>

        <div class="form-grid">
    <div>
        <label>Nombre de la veterinaria *</label>
        <input type="text" name="name" data-demo-field="clinic-name" maxlength="150" value="<?= e($old['name'] ?? '') ?>" required>
    </div>
    
    <div>
        <label>CUIT *</label>
        <input type="text" name="cuit" maxlength="20" placeholder="Ej. 20-12345678-9" value="<?= e($old['cuit'] ?? '') ?>" required>
    </div>

    <div>
        <label>Correo electrónico *</label>
        <input type="email" name="clinic_email" maxlength="190" value="<?= e($old['clinic_email']) ?>" required>
    </div>

    <div>
        <label>Teléfono de contacto</label>
        <input type="text" name="phone" maxlength="50" placeholder="Ej. 11 1234-5678" value="<?= e($old['phone'] ?? '') ?>">
    </div>

    <div>
        <label>Días disponibles</label>
        <select name="available_days">
            <option value="">Elegí los días de atención</option>
            <?php 
            $daysOpts = [
                'Lunes a Viernes',
                'Lunes a Sábados',
                'Lunes a Domingos',
                'Lunes, Miércoles y Viernes',
                'Martes, Jueves y Sábados',
                'Fines de semana (Sábados y Domingos)',
                'Todos los días (incluye feriados)',
                'Guardia 24 hs'
            ];
            $curDays = $old['available_days'] ?? '';
            ?>
            <?php foreach ($daysOpts as $dOpt): ?>
                <option value="<?= e($dOpt) ?>" <?= $curDays === $dOpt ? 'selected' : '' ?>><?= e($dOpt) ?></option>
            <?php endforeach; ?>
            <?php if ($curDays !== '' && !in_array($curDays, $daysOpts, true)): ?>
                <option value="<?= e($curDays) ?>" selected><?= e($curDays) ?></option>
            <?php endif; ?>
        </select>
    </div>

    <div class="clinic-hours-grid">
        <div>
            <label>Hora de apertura</label>
            <input type="time" name="opening_time" value="<?= e($old['opening_time'] ?? '') ?>">
        </div>
        <div>
            <label>Hora de cierre</label>
            <input type="time" name="closing_time" value="<?= e($old['closing_time'] ?? '') ?>">
        </div>
    </div>
            <div>
                <label>Provincia</label>
                <select name="province" id="provinceSelect" required>
                    <option value="">Elegí una provincia</option>
                    <?php foreach (ar_provinces() as $prov): ?>
                        <option value="<?= e($prov) ?>" <?= $old['province'] === $prov ? 'selected' : '' ?>><?= e($prov) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div>
                <label>Localidad / Ciudad</label>
                <select name="city" id="citySelect" required>
                    <option value="">Primero elegí una provincia</option>
                </select>
            </div>

            <div>
                <label>Calle y número</label>
                <input name="street" maxlength="180" placeholder="Ej. Av. Rivadavia 1234" value="<?= e($old['street']) ?>" required>
            </div>

            <div>
                <label>Nombre de usuario del veterinario</label>
                <input name="username" placeholder="Ej. Dr. Martínez" value="<?= e($old['username']) ?>" required>
            </div>

            <div>
                <label>Correo de acceso (login)</label>
                <input type="email" name="user_email" placeholder="martinez@veterinaria.com" value="<?= e($old['user_email']) ?>" required>
            </div>

            <div>
                <label>Contraseña inicial</label>
                <div style="display: flex; gap: 8px;">
                    <input type="text" name="password" id="newClinicPass" placeholder="La que quieras" required autocomplete="new-password" style="margin: 0; flex: 1;">
                    <button type="button" class="btn secondary btn-sm" id="genPass">Generar</button>
                </div>
            </div>
        </div>

        <div class="actions" style="margin-top: 20px;">
            <button class="btn primary" type="submit">
                <i class="fa-solid fa-building-circle-check" style="margin-right: 6px;"></i> Crear veterinaria y usuario
            </button>
        </div>
    </form>
</div>

<div class="card" style="margin-top: 28px;">
    <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 16px; margin-bottom: 18px;">
        <div>
            <h2 style="margin: 0 0 4px;">Clínicas veterinarias registradas (<?= count($rows) ?>)</h2>
            <p class="muted" style="margin: 0;">Listado del ecosistema de centros y consultorios activos en la plataforma.</p>
        </div>

        <!-- Buscador de Veterinarias por Nombre o ID -->
        <form method="get" action="<?= url('admin/veterinarias.php') ?>" style="display: flex; gap: 8px; align-items: center; flex-wrap: wrap; margin: 0;">
            <div style="position: relative; width: 280px;">
                <input type="text" name="q" value="<?= e($search) ?>" placeholder="Buscar por nombre o ID..." style="margin: 0; padding-left: 36px; font-size: 14px;">
                <i class="fa-solid fa-magnifying-glass" style="position: absolute; left: 12px; top: 50%; transform: translateY(-50%); color: var(--muted); pointer-events: none;"></i>
            </div>
            <button type="submit" class="btn primary btn-sm" style="padding: 9px 15px !important;">
                Buscar
            </button>
            <?php if ($search !== ''): ?>
                <a href="<?= url('admin/veterinarias.php') ?>" class="btn secondary btn-sm" style="padding: 9px 12px !important;" title="Limpiar búsqueda">
                    <i class="fa-solid fa-xmark"></i>
                </a>
            <?php endif; ?>
        </form>
    </div>

    <?php if ($search !== ''): ?>
        <div style="margin-bottom: 16px; padding: 10px 14px; background: rgba(35, 119, 101, 0.08); border: 1px solid rgba(35, 119, 101, 0.2); border-radius: 8px; font-size: 13.5px; display: flex; justify-content: space-between; align-items: center;">
            <span><i class="fa-solid fa-filter" style="color: var(--green); margin-right: 6px;"></i> Resultados para: <strong>"<?= e($search) ?>"</strong> (<?= count($rows) ?> encontrada<?= count($rows) === 1 ? '' : 's' ?>)</span>
            <a href="<?= url('admin/veterinarias.php') ?>" style="color: var(--green); text-decoration: underline; font-weight: 600;">Limpiar filtro</a>
        </div>
    <?php endif; ?>

    <div class="admin-vet-table-wrap">
    <table class="admin-vet-table" id="adminVetTable">
        <thead>
            <tr>
                <th scope="col" aria-sort="none"><button type="button" class="admin-vet-sort" data-vet-sort="id">ID <i class="fa-solid fa-sort" aria-hidden="true"></i></button></th>
                <th scope="col" aria-sort="ascending"><button type="button" class="admin-vet-sort" data-vet-sort="name">Veterinaria <i class="fa-solid fa-sort-up" aria-hidden="true"></i></button></th>
                <th scope="col" aria-sort="none"><button type="button" class="admin-vet-sort" data-vet-sort="email">Correo de contacto <i class="fa-solid fa-sort" aria-hidden="true"></i></button></th>
                <th scope="col" aria-sort="none"><button type="button" class="admin-vet-sort" data-vet-sort="address">Dirección <i class="fa-solid fa-sort" aria-hidden="true"></i></button></th>
                <th scope="col" aria-sort="none"><button type="button" class="admin-vet-sort" data-vet-sort="users">Veterinarios <i class="fa-solid fa-sort" aria-hidden="true"></i></button></th>
                <th scope="col" aria-sort="none"><button type="button" class="admin-vet-sort" data-vet-sort="status">Estado <i class="fa-solid fa-sort" aria-hidden="true"></i></button></th>
                <th scope="col">Acciones</th>
            </tr>
        </thead>
        <tbody>
            <?php if (empty($rows)): ?>
                <tr>
                    <td colspan="7" style="text-align: center; padding: 32px 16px; color: var(--muted);">
                        <i class="fa-solid fa-circle-question" style="font-size: 28px; margin-bottom: 8px; display: block; color: var(--muted);"></i>
                        No se encontraron veterinarias que coincidan con la búsqueda<?= $search !== '' ? ' "<strong>' . e($search) . '</strong>"' : '' ?>.
                    </td>
                </tr>
            <?php endif; ?>
            <?php foreach ($rows as $r): ?>
                <?php
                $isActive = (bool)$r['active'];
                $address = clinic_full_address($r);
                ?>
                <tr data-vet-sort-row="true"
                    data-sort-id="<?= (int)$r['id'] ?>"
                    data-sort-name="<?= e($r['name']) ?>"
                    data-sort-email="<?= e($r['email']) ?>"
                    data-sort-address="<?= e($address) ?>"
                    data-sort-users="<?= (int)$r['users'] ?>"
                    data-sort-status="<?= $isActive ? 'Activa' : 'Suspendida' ?>">
                    <td>
                        <span class="pill" style="font-family: monospace; font-weight: 700;">#<?= (int)$r['id'] ?></span>
                    </td>
                    <td>
                        <strong class="name-titlecase"><i class="fa-solid fa-hospital" style="color: var(--green); margin-right: 4px;"></i> <?= e_name($r['name']) ?></strong>
                    </td>
                    <td><?= e($r['email']) ?></td>
                    <td><?= $address !== '' ? e($address) : '<span class="muted">Sin dirección</span>' ?></td>
                    <td>
                        <span class="pill pill-users"><i class="fa-solid fa-user-doctor" style="color: var(--green);"></i> <?= (int)$r['users'] ?> usuario<?= (int)$r['users'] === 1 ? '' : 's' ?></span>
                    </td>
                    <td>
                        <span class="badge <?= $isActive ? 'badge-success' : 'badge-danger' ?>">
                            <?= $isActive ? 'Activa' : 'Suspendida' ?>
                        </span>
                    </td>
                    <td>
                        <div class="admin-vet-actions">
                            <a class="btn secondary btn-sm" href="<?= url('admin/soporte_veterinaria.php?id=' . (int)$r['id']) ?>" rel="noopener">
                                Ver
                            </a>
                            <a class="btn primary btn-sm" href="<?= url('admin/editar_veterinaria.php?id=' . (int)$r['id']) ?>">
                                Editar
                            </a>
                            <a class="btn secondary btn-sm" href="<?= url('admin/veterinarias.php?toggle=' . (int)$r['id']) ?>"
                               data-confirm="<?= $isActive ? '¿Suspender esta veterinaria? Sus usuarios perderán el acceso hasta que la actives nuevamente.' : '¿Activar esta veterinaria?' ?>"
                               data-confirm-title="<?= $isActive ? 'Suspender veterinaria' : 'Activar veterinaria' ?>"
                               data-confirm-label="<?= $isActive ? 'Suspender' : 'Activar' ?>"
                               data-confirm-variant="<?= $isActive ? 'danger' : 'primary' ?>">
                                <?= $isActive ? 'Suspender' : 'Activar' ?>
                            </a>
                        </div>
                    </td>
                </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
    </div>
</div>

<style>
    .admin-vet-table-wrap { width: 100%; max-width: 100%; overflow-x: auto; overscroll-behavior-x: contain; -webkit-overflow-scrolling: touch; }
    .admin-vet-table { width: 100%; table-layout: fixed; }
    .admin-vet-table th, .admin-vet-table td { box-sizing: border-box; padding: 12px 10px; overflow-wrap: normal; }
    .admin-vet-table th:nth-child(1) { width: 5%; }
    .admin-vet-table th:nth-child(2) { width: 16%; }
    .admin-vet-table th:nth-child(3) { width: 20%; }
    .admin-vet-table th:nth-child(4) { width: 18%; }
    .admin-vet-table th:nth-child(5) { width: 13%; }
    .admin-vet-table th:nth-child(6) { width: 12%; }
    .admin-vet-table th:nth-child(7) { width: 16%; }
    .admin-vet-table td:nth-child(2), .admin-vet-table td:nth-child(3), .admin-vet-table td:nth-child(4) { overflow-wrap: anywhere; }
    .admin-vet-table .pill-users { min-width: 115px; flex-shrink: 0; flex-wrap: nowrap; white-space: nowrap; }
    .admin-vet-table .badge { flex-shrink: 0; white-space: nowrap; }
    .admin-vet-table th:nth-child(6), .admin-vet-table td:nth-child(6),
    .admin-vet-table th:nth-child(7), .admin-vet-table td:nth-child(7) { text-align: center; }
    .admin-vet-sort { display: inline-flex; align-items: center; gap: 5px; margin: 0; padding: 0; border: 0; background: transparent !important; box-shadow: none !important; color: inherit; font: inherit; text-align: left; text-transform: inherit; letter-spacing: inherit; cursor: pointer; }
    .admin-vet-table th:nth-child(6) .admin-vet-sort { justify-content: center; }
    .admin-vet-sort:hover { color: var(--green); }
    .admin-vet-sort i { font-size: 10px; opacity: .72; }
    .admin-vet-sort:focus-visible { outline: 2px solid var(--green); outline-offset: 3px; border-radius: 3px; }
    .admin-vet-actions { display: flex; align-items: center; justify-content: center; gap: 4px; flex-wrap: nowrap; white-space: nowrap; }
    .admin-vet-actions .btn { flex: 0 0 auto; min-width: 0; padding: 5px 6px !important; font-size: 11px !important; white-space: nowrap; }
    @media (max-width: 1100px) {
        .admin-vet-table { min-width: 1200px; }
    }
</style>

<script>
const provincesData = <?= json_encode($provincesCities, JSON_UNESCAPED_UNICODE) ?>;
const provinceSelect = document.getElementById('provinceSelect');
const citySelect = document.getElementById('citySelect');
const oldCity = <?= json_encode($old['city']) ?>;

function updateCities(selectedProvince, selectedCity = '') {
    citySelect.innerHTML = '<option value="">Elegí una localidad</option>';
    if (provincesData[selectedProvince]) {
        provincesData[selectedProvince].forEach(city => {
            const opt = document.createElement('option');
            opt.value = city;
            opt.textContent = city;
            if (city === selectedCity) {
                opt.selected = true;
            }
            citySelect.appendChild(opt);
        });
    }
}

provinceSelect.addEventListener('change', function() {
    updateCities(this.value);
});

if (provinceSelect.value) {
    updateCities(provinceSelect.value, oldCity);
}

// Genera una contraseña aleatoria que cumple la política (sin letras que se confunden: 0/O, 1/l/I).
document.getElementById('genPass').addEventListener('click', function () {
    const U = 'ABCDEFGHJKLMNPQRSTUVWXYZ', L = 'abcdefghijkmnpqrstuvwxyz', D = '23456789', ALL = U + L + D;
    const rnd = n => { const a = new Uint32Array(1); crypto.getRandomValues(a); return a[0] % n; };
    const chars = [U[rnd(U.length)], L[rnd(L.length)], D[rnd(D.length)]];
    while (chars.length < 12) chars.push(ALL[rnd(ALL.length)]);
    for (let i = chars.length - 1; i > 0; i--) { const j = rnd(i + 1); [chars[i], chars[j]] = [chars[j], chars[i]]; }
    document.getElementById('newClinicPass').value = chars.join('');
});

(function () {
    const table = document.getElementById('adminVetTable');
    const body = table?.querySelector('tbody');
    const buttons = Array.from(document.querySelectorAll('[data-vet-sort]'));
    const rows = Array.from(body?.querySelectorAll('tr[data-vet-sort-row]') || []);
    if (!body || !buttons.length || !rows.length) return;

    const collator = new Intl.Collator('es', { numeric: true, sensitivity: 'base' });
    const numericKeys = new Set(['id', 'users']);
    let activeKey = 'name';
    let direction = 'asc';

    function sortRows() {
        const datasetKey = 'sort' + activeKey.charAt(0).toUpperCase() + activeKey.slice(1);
        rows.sort((a, b) => {
            const left = a.dataset[datasetKey] || '';
            const right = b.dataset[datasetKey] || '';
            const comparison = numericKeys.has(activeKey) ? Number(left) - Number(right) : collator.compare(left, right);
            return direction === 'asc' ? comparison : -comparison;
        }).forEach(row => body.appendChild(row));

        buttons.forEach(button => {
            const selected = button.dataset.vetSort === activeKey;
            button.closest('th')?.setAttribute('aria-sort', selected ? (direction === 'asc' ? 'ascending' : 'descending') : 'none');
            const icon = button.querySelector('i');
            if (icon) icon.className = 'fa-solid ' + (selected ? (direction === 'asc' ? 'fa-sort-up' : 'fa-sort-down') : 'fa-sort');
        });
    }

    buttons.forEach(button => button.addEventListener('click', function () {
        const nextKey = button.dataset.vetSort;
        if (nextKey === activeKey) direction = direction === 'asc' ? 'desc' : 'asc';
        else { activeKey = nextKey; direction = 'asc'; }
        sortRows();
    }));
    sortRows();
})();
</script>

<?php require __DIR__ . '/../includes/footer.php'; ?>
