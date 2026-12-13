<?php
require_once __DIR__ . '/../config/config.php';
require_vet();

const BUSCAR_MASCOTA_MAX = 50;

$clientResults = [];
$petResults = [];
$dni = trim($_GET['dni'] ?? '');
$term = trim($_GET['q'] ?? '');
$byId = $term !== '' && ctype_digit($term);

if ($dni !== '') {
    $q = db()->prepare("
        SELECT c.*, cc.last_seen_at
        FROM clients c
        LEFT JOIN clinic_clients cc ON cc.client_id = c.id AND cc.clinic_id = ?
        WHERE c.dni = ?
    ");
    $q->execute([$_SESSION['clinic_id'], $dni]);
    $clientResults = $q->fetchAll();
}

if ($term !== '') {
    $where = $byId ? 'p.id = ?' : 'p.name LIKE ?';
    $param = $byId ? (int)$term : '%' . addcslashes($term, '%_\\') . '%';
    $q = db()->prepare("
        SELECT p.*, c.id owner_id, c.full_name owner_name, c.dni owner_dni,
               (SELECT GROUP_CONCAT(CONCAT(cc.full_name, ' (DNI ', cc.dni, ')') ORDER BY pco.id SEPARATOR ', ')
                FROM pet_co_owners pco JOIN clients cc ON cc.id = pco.client_id
                WHERE pco.pet_id = p.id AND cc.id <> p.client_id) co_owners
        FROM pets p
        JOIN clients c ON c.id = p.client_id
        WHERE $where
        ORDER BY p.name, p.id
        LIMIT " . BUSCAR_MASCOTA_MAX);
    $q->execute([$param]);
    $petResults = $q->fetchAll();
}

$pageTitle = 'Buscar cliente o mascota | ' . APP_NAME;
require __DIR__ . '/../includes/header.php';
?>

<div class="panel">
    <h1><i class="fa-solid fa-magnifying-glass" style="color: var(--green); margin-right: 8px;"></i>Buscar cliente o mascota</h1>
    <p class="muted">Elegí qué necesitás encontrar. Podés buscar al tutor por DNI o a la mascota por nombre o ID.</p>

    <div class="combined-search-grid">
        <section class="card combined-search-card">
            <h2><i class="fa-solid fa-user" style="color: var(--green); margin-right: 6px;"></i>Buscar cliente</h2>
            <form method="get">
                <?php if ($term !== ''): ?>
                    <input type="hidden" name="q" value="<?= e($term) ?>">
                <?php endif; ?>
                <label for="dni_input">DNI del tutor / responsable</label>
                <div class="combined-search-form-row">
                    <input id="dni_input" name="dni" value="<?= e($dni) ?>" required inputmode="numeric" placeholder="Ej. 44649955">
                    <button type="submit"><i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i> Buscar</button>
                </div>
            </form>
        </section>

        <section class="card combined-search-card">
            <h2><i class="fa-solid fa-paw" style="color: var(--green); margin-right: 6px;"></i>Buscar mascota</h2>
            <form method="get">
                <?php if ($dni !== ''): ?>
                    <input type="hidden" name="dni" value="<?= e($dni) ?>">
                <?php endif; ?>
                <label for="pet_search_input">Nombre o ID de la mascota</label>
                <div class="combined-search-form-row">
                    <input id="pet_search_input" name="q" value="<?= e($term) ?>" required maxlength="100" placeholder="Ej. Apolo o 2">
                    <button type="submit"><i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i> Buscar</button>
                </div>
            </form>
        </section>
    </div>

    <div class="actions" style="margin-top: 18px;">
        <a class="btn secondary" href="<?= url('clientes/nuevo.php') ?>"><i class="fa-solid fa-user-plus" aria-hidden="true"></i> Registrar nuevo cliente</a>
        <a class="btn secondary" href="<?= url('dashboard.php') ?>"><i class="fa-solid fa-arrow-left" aria-hidden="true"></i> Volver al panel</a>
        <?php if ($dni !== '' || $term !== ''): ?>
            <a class="btn secondary" href="<?= url('clientes/buscar.php') ?>"><i class="fa-solid fa-eraser" aria-hidden="true"></i> Limpiar búsqueda</a>
        <?php endif; ?>
    </div>
</div>

<?php if ($dni !== ''): ?>
    <div class="card vet-search-results">
        <h2>Resultados de clientes</h2>
        <?php if (!$clientResults): ?>
            <div class="combined-search-empty">
                <p><i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> No se encontró ningún cliente registrado con el DNI <strong><?= e($dni) ?></strong>.</p>
                <a class="btn primary" href="<?= url('clientes/nuevo.php') ?>"><i class="fa-solid fa-user-plus" aria-hidden="true"></i> Dar de alta este cliente</a>
            </div>
        <?php else: ?>
            <?php foreach ($clientResults as $c): ?>
                <div class="combined-search-result-row">
                    <div>
                        <div class="combined-search-result-title"><i class="fa-solid fa-user" aria-hidden="true"></i> <?= e_name($c['full_name']) ?></div>
                        <div class="muted combined-search-result-meta">DNI: <strong><?= e($c['dni']) ?></strong> · Correo: <?= e($c['email']) ?> · Teléfono: <?= e($c['phone']) ?></div>
                    </div>
                    <a class="btn" href="<?= url('clientes/ver.php?id=' . (int)$c['id']) ?>">Abrir ficha y mascotas <i class="fa-solid fa-arrow-right" aria-hidden="true"></i></a>
                </div>
            <?php endforeach; ?>
        <?php endif; ?>
    </div>
<?php endif; ?>

<?php if ($term !== ''): ?>
    <div class="card vet-search-results">
        <h2>Resultados de mascotas</h2>
        <?php if (!$petResults): ?>
            <div class="combined-search-empty">
                <p><i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i>
                    <?= $byId ? 'No hay ninguna mascota con el ID' : 'No se encontró ninguna mascota con el nombre' ?> <strong><?= e($term) ?></strong>.
                </p>
            </div>
        <?php else: ?>
            <?php if (count($petResults) === BUSCAR_MASCOTA_MAX): ?>
                <p class="muted">Se muestran las primeras <?= BUSCAR_MASCOTA_MAX ?> coincidencias; escribí más del nombre para afinar.</p>
            <?php endif; ?>
            <?php foreach ($petResults as $pet): ?>
                <div class="combined-search-result-row">
                    <div class="combined-search-pet-info">
                        <img src="<?= pet_photo_url($pet) ?>" alt="Foto de <?= e_name($pet['name']) ?>">
                        <div>
                            <div class="combined-search-result-title"><?= e_name($pet['name']) ?> <span class="muted">ID #<?= (int)$pet['id'] ?></span></div>
                            <div class="muted combined-search-result-meta"><?= e_name($pet['animal_type']) ?> · <?= e_name($pet['breed'] ?: 'Mestizo / No especificado') ?></div>
                            <div class="muted combined-search-result-meta">Tutor: <strong><?= e_name($pet['owner_name']) ?></strong> (DNI <?= e($pet['owner_dni']) ?>)<?php if ($pet['co_owners']): ?> · Co-titular: <?= e($pet['co_owners']) ?><?php endif; ?></div>
                        </div>
                    </div>
                    <a class="btn" href="<?= url('mascotas/ver.php?id=' . (int)$pet['id']) ?>">Abrir ficha clínica <i class="fa-solid fa-arrow-right" aria-hidden="true"></i></a>
                </div>
            <?php endforeach; ?>
        <?php endif; ?>
    </div>
<?php endif; ?>

<?php require __DIR__ . '/../includes/footer.php'; ?>
