// ============================================================================
// Funcionalidades de Formularios Médicos y Sistema (Backend)
// ============================================================================
document.addEventListener('change', function(e) {
    // Alternar campos de vacunación en consultas
    if (e.target.matches('[name="motivo"]')) {
        const box = document.querySelector('#vacuna-fields');
        if (box) box.hidden = (e.target.value !== 'Vacuna');
    }
    // Alternar campo de 'otro medicamento' en consultas
    if (e.target.matches('[name="medicamento_id"]')) {
        const box = document.querySelector('#otro-medicamento');
        if (box) box.hidden = (e.target.value !== 'otro');
    }
});

// Confirmaciones automáticas para enlaces y botones con data-confirm
document.addEventListener('click', function(e) {
    const previewLink = e.target.closest('.js-attachment-preview');
    if (previewLink) {
        e.preventDefault();
        openAttachmentPreview(previewLink);
        return;
    }

    if (e.target.closest('[data-close-attachment-viewer]') || e.target.id === 'attachmentPreviewModal') {
        closeAttachmentPreview();
    }

    const el = e.target.closest('[data-confirm]');
    if (el) {
        if (!confirm(el.dataset.confirm || '¿Estás seguro de continuar?')) {
            e.preventDefault();
        }
    }
});

function openAttachmentPreview(link) {
    const modal = document.getElementById('attachmentPreviewModal');
    if (!modal) return;

    const image = modal.querySelector('.attachment-viewer-image');
    const pdf = modal.querySelector('.attachment-viewer-pdf');
    const unsupported = modal.querySelector('.attachment-viewer-unsupported');
    const download = modal.querySelector('.attachment-viewer-download');
    const title = modal.querySelector('#attachmentViewerTitle');
    const type = link.dataset.fileType || '';
    const previewUrl = link.dataset.previewUrl || link.href;

    image.hidden = true;
    image.removeAttribute('src');
    pdf.hidden = true;
    pdf.removeAttribute('src');
    unsupported.hidden = true;
    title.textContent = link.dataset.fileName || 'Vista previa del archivo';
    download.href = link.dataset.downloadUrl || '#';
    download.setAttribute('download', link.dataset.fileName || '');

    if (type === 'application/pdf') {
        pdf.src = previewUrl;
        pdf.hidden = false;
    } else if (['image/jpeg', 'image/png', 'image/webp'].includes(type)) {
        image.src = previewUrl;
        image.alt = link.dataset.fileName || 'Imagen adjunta';
        image.hidden = false;
    } else {
        unsupported.hidden = false;
    }

    modal.classList.add('is-open');
    modal.setAttribute('aria-hidden', 'false');
    document.body.classList.add('attachment-viewer-open');
    modal.querySelector('.attachment-viewer-close').focus();
}

function closeAttachmentPreview() {
    const modal = document.getElementById('attachmentPreviewModal');
    if (!modal) return;
    modal.classList.remove('is-open');
    modal.setAttribute('aria-hidden', 'true');
    document.body.classList.remove('attachment-viewer-open');
    modal.querySelector('.attachment-viewer-image').removeAttribute('src');
    modal.querySelector('.attachment-viewer-pdf').removeAttribute('src');
}

document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') closeAttachmentPreview();
});

// Estilo para inputs de tipo fecha
document.querySelectorAll('input[type="date"]').forEach(input => {
    input.addEventListener('change', () => input.classList.toggle('has-value', !!input.value));
});

// ============================================================================
// Interactividad para Páginas Públicas (Landing, Planes, FAQ, Contacto)
// ============================================================================
document.addEventListener('DOMContentLoaded', () => {
    // 1. Menú Móvil Desplegable
    const mobileBtn = document.getElementById('mobileMenuBtn');
    const mobileDrawer = document.getElementById('mobileNavDrawer');
    if (mobileBtn && mobileDrawer) {
        mobileBtn.addEventListener('click', () => {
            const isOpen = mobileDrawer.classList.toggle('open');
            mobileBtn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
        });
        
        mobileDrawer.querySelectorAll('a').forEach(link => {
            link.addEventListener('click', () => {
                mobileDrawer.classList.remove('open');
            });
        });
    }

    // 2. Acordeón de Preguntas Frecuentes (FAQ)
    const faqItems = document.querySelectorAll('.faq-item');
    faqItems.forEach(item => {
        const btn = item.querySelector('.faq-question-btn');
        if (btn) {
            btn.setAttribute('aria-expanded', item.classList.contains('active') ? 'true' : 'false');
            btn.addEventListener('click', () => {
                const isActive = item.classList.toggle('active');
                btn.setAttribute('aria-expanded', isActive ? 'true' : 'false');
            });
        }
    });

    // 3. Toggle de Precios (Mensual / Anual con 20% de descuento)
    const pricingSwitch = document.getElementById('pricingSwitch');
    if (pricingSwitch) {
        pricingSwitch.addEventListener('click', () => {
            const isAnnual = pricingSwitch.classList.toggle('active');
            const periodLabels = document.querySelectorAll('.price-period');
            const amounts = document.querySelectorAll('.price-amount');
            const totalLabels = document.querySelectorAll('.price-total-note');
            
            amounts.forEach(amt => {
                const monthlyPrice = amt.getAttribute('data-monthly');
                const annualPrice = amt.getAttribute('data-annual');
                if (monthlyPrice && annualPrice) {
                    amt.textContent = isAnnual ? annualPrice : monthlyPrice;
                }
            });

            periodLabels.forEach(lbl => {
                lbl.textContent = isAnnual ? '/mes (facturado anual)' : '/mes';
            });

            totalLabels.forEach(lbl => {
                lbl.textContent = isAnnual ? lbl.getAttribute('data-annual') : lbl.getAttribute('data-monthly');
            });
        });
    }

    // 4. Selector de Tipo de Usuario en Formulario de Contacto
    const userTypeOptions = document.querySelectorAll('.user-type-option');
    const userTypeHidden = document.getElementById('user_type_hidden');
    if (userTypeOptions.length && userTypeHidden) {
        userTypeOptions.forEach(opt => {
            opt.addEventListener('click', () => {
                userTypeOptions.forEach(o => o.classList.remove('selected'));
                opt.classList.add('selected');
                const val = opt.getAttribute('data-value');
                userTypeHidden.value = val;
            });
        });
    }

    // 5. Scroll suave para enlaces ancla internos (#soluciones, #migracion, #faq)
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function(e) {
            const targetId = this.getAttribute('href').substring(1);
            if (!targetId) return;
            const targetElement = document.getElementById(targetId);
            if (targetElement) {
                e.preventDefault();
                targetElement.scrollIntoView({
                    behavior: 'smooth',
                    block: 'start'
                });
            }
        });
    });

    // 6. Inicialización de componentes de Carga de Archivos (Attachments & FlowButton)
    initPortalInteractiveGridBackground();
    initAttachmentUploaders();
    initLandingCardReveal();
    initClientTopographyBackground();
    initDemoPrefillButtons();
});

// Carga un ejemplo local en formularios de los tres portales para agilizar demos.
const DEMO_EXAMPLE_PROFILES = [
    { firstName: 'Lucía', lastName: 'Gómez', petName: 'Mora', clinicName: 'Veterinaria Los Tilos', city: 'Buenos Aires', province: 'Buenos Aires', species: 'Perro', sex: 'Hembra', breed: 'Mestiza', weight: '8.4', height: '43', age: 4, staffCount: 4, reason: 'Consulta general', diagnosis: 'Gastroenteritis leve; estado general estable.', treatment: 'Alimentación liviana, hidratación y control en 48 horas.', note: 'Paciente activa y bien hidratada. Se recomienda control en 48 horas.', product: 'Amoxicilina 250 mg', brand: 'VetCare' },
    { firstName: 'Mateo', lastName: 'Fernández', petName: 'Tango', clinicName: 'Veterinaria del Parque', city: 'Córdoba', province: 'Córdoba', species: 'Gato', sex: 'Macho', breed: 'Atigrado', weight: '5.2', height: '31', age: 3, staffCount: 5, reason: 'Control preventivo', diagnosis: 'Buen estado general. Vacunación al día.', treatment: 'Mantener controles anuales y agua fresca disponible.', note: 'Paciente tranquilo, con apetito normal y signos vitales estables.', product: 'Antiparasitario felino', brand: 'PetCare' },
    { firstName: 'Camila', lastName: 'Pérez', petName: 'Nube', clinicName: 'Clínica Veterinaria Centro', city: 'Rosario', province: 'Santa Fe', species: 'Perro', sex: 'Hembra', breed: 'Caniche', weight: '6.7', height: '38', age: 6, staffCount: 3, reason: 'Seguimiento', diagnosis: 'Evolución favorable; sin hallazgos relevantes.', treatment: 'Continuar el tratamiento indicado y repetir control en una semana.', note: 'La tutora informa buena respuesta al tratamiento y actividad normal.', product: 'Meloxicam 1 mg', brand: 'VetCare' },
    { firstName: 'Bruno', lastName: 'López', petName: 'Simón', clinicName: 'Veterinaria San Roque', city: 'Mendoza', province: 'Mendoza', species: 'Gato', sex: 'Macho', breed: 'Común europeo', weight: '4.8', height: '29', age: 2, staffCount: 6, reason: 'Consulta general', diagnosis: 'Irritación leve; estado clínico estable.', treatment: 'Limpieza local y observación durante las próximas 48 horas.', note: 'Paciente activo. Se revisaron antecedentes y esquema sanitario.', product: 'Solución ótica', brand: 'Animalia' },
    { firstName: 'Valentina', lastName: 'Suárez', petName: 'Pipo', clinicName: 'Veterinaria Huellas', city: 'La Plata', province: 'Buenos Aires', species: 'Perro', sex: 'Macho', breed: 'Beagle', weight: '10.3', height: '41', age: 5, staffCount: 4, reason: 'Vacunación', diagnosis: 'Examen clínico apto para vacunación.', treatment: 'Aplicar refuerzo y controlar posibles reacciones durante 24 horas.', note: 'Se encuentra en buen estado y tolera correctamente la revisión.', product: 'Vacuna séxtuple', brand: 'VetCare' },
    { firstName: 'Tomás', lastName: 'Romero', petName: 'Milo', clinicName: 'Centro Veterinario Norte', city: 'San Miguel de Tucumán', province: 'Tucumán', species: 'Gato', sex: 'Macho', breed: 'Siamés', weight: '5.6', height: '32', age: 7, staffCount: 7, reason: 'Control preventivo', diagnosis: 'Paciente estable, sin alteraciones en el examen.', treatment: 'Continuar con alimentación habitual y controles periódicos.', note: 'Buen ánimo y respuesta normal durante el examen físico.', product: 'Antiparasitario interno', brand: 'PetCare' },
    { firstName: 'Sofía', lastName: 'Díaz', petName: 'Oliva', clinicName: 'Veterinaria El Ombú', city: 'Mar del Plata', province: 'Buenos Aires', species: 'Perro', sex: 'Hembra', breed: 'Labrador', weight: '18.5', height: '54', age: 3, staffCount: 5, reason: 'Seguimiento', diagnosis: 'Mejoría clínica sostenida desde el último control.', treatment: 'Completar la pauta indicada y volver para control.', note: 'La familia observa más energía y apetito normal.', product: 'Suplemento vitamínico', brand: 'Animalia' },
    { firstName: 'Julián', lastName: 'Castro', petName: 'Copo', clinicName: 'Veterinaria Patitas', city: 'Salta', province: 'Salta', species: 'Gato', sex: 'Macho', breed: 'Blanco europeo', weight: '4.3', height: '27', age: 8, staffCount: 3, reason: 'Consulta general', diagnosis: 'Leve sensibilidad digestiva; hidratación adecuada.', treatment: 'Ofrecer dieta suave y observar la evolución por 48 horas.', note: 'Paciente colaborador. Se aconseja registrar cualquier cambio.', product: 'Probiótico veterinario', brand: 'VetCare' }
];

const DEMO_TURNOS_DNIS = ['464646', '474747', '505050'];

function nextDemoExample(form) {
    const formKey = form.id || form.getAttribute('action') || form.querySelector('h1, h2, h3, legend')?.textContent || 'formulario';
    const storageKey = `vetcare-demo-example:${location.pathname}:${normalizeDemoText(formKey)}`;
    let sequence;

    try {
        const previous = window.sessionStorage.getItem(storageKey);
        sequence = previous === null ? Math.floor(Math.random() * 90) : Number(previous) + 1;
        if (!Number.isInteger(sequence) || sequence < 0) sequence = Math.floor(Math.random() * 90);
        window.sessionStorage.setItem(storageKey, String(sequence));
    } catch (_) {
        const previous = Number(form.dataset.demoExampleSequence);
        sequence = form.dataset.demoExampleSequence !== undefined && Number.isInteger(previous)
            ? previous + 1
            : Math.floor(Math.random() * 90);
    }

    form.dataset.demoExampleSequence = String(sequence);
    const profile = DEMO_EXAMPLE_PROFILES[sequence % DEMO_EXAMPLE_PROFILES.length];
    const pair = String(10 + (sequence % 90)).padStart(2, '0');

    return {
        ...profile,
        sequence,
        dni: form.id === 'turnoForm' ? DEMO_TURNOS_DNIS[sequence % DEMO_TURNOS_DNIS.length] : pair.repeat(3),
        emailTag: `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`,
        cuit: `30-${String(12345678 + (sequence % 80000000)).padStart(8, '0')}-${sequence % 10}`,
        phone: `+54 9 11 5555-${String(100 + (sequence % 9900)).padStart(4, '0')}`,
        address: `Av. Rivadavia ${1200 + (sequence % 7000)}`,
        postalCode: String(1000 + (sequence % 8000)),
        openingTime: ['09:00', '08:30', '10:00'][sequence % 3],
        closingTime: ['18:00', '17:30', '19:00'][sequence % 3]
    };
}

function initDemoPrefillButtons() {
    const inPortal = document.body.matches('.veterinary-portal, .client-portal, .admin-portal');
    if (!inPortal && !document.querySelector('form[data-demo-prefill="true"]')) return;

    document.querySelectorAll(inPortal ? 'form' : 'form[data-demo-prefill="true"]').forEach((form) => {
        if (!isDemoPrefillForm(form)) return;

        const row = document.createElement('div');
        row.className = 'demo-prefill-row';

        const button = document.createElement('button');
        button.type = 'button';
        button.className = 'btn-demo-prefill';
        button.innerHTML = '<i class="fa-solid fa-wand-magic-sparkles" aria-hidden="true"></i><span>Cargar ejemplo</span>';

        const status = document.createElement('span');
        status.className = 'demo-prefill-status';
        status.setAttribute('role', 'status');
        status.setAttribute('aria-live', 'polite');

        row.append(button, status);
        form.insertBefore(row, form.firstChild);
        button.addEventListener('click', async () => {
            button.disabled = true;
            status.textContent = '';
            try {
                const preparedFiles = Array.from(form.querySelectorAll('input[type="file"][data-demo-prefill-ready="true"]'));
                if (preparedFiles.length) {
                    status.textContent = 'Subiendo el archivo de ejemplo…';
                    preparedFiles.forEach((input) => {
                        delete input.dataset.demoPrefillReady;
                        input.dispatchEvent(new Event('input', { bubbles: true }));
                        input.dispatchEvent(new Event('change', { bubbles: true }));
                    });
                    return;
                }

                const updated = [];
                const pendingFiles = [];
                const example = nextDemoExample(form);
                getDemoFields(form).forEach((field) => {
                    if (field.type === 'file') {
                        pendingFiles.push(loadDemoFile(field, form, example));
                    } else if (fillDemoField(field, form, example)) {
                        updated.push(field);
                    }
                });
                const filesLoaded = (await Promise.all(pendingFiles)).filter(Boolean).length;
                let demoAuthCodeLoaded = false;
                const authCodeInput = form.querySelector('input[name="auth_code"]');
                if (authCodeInput && form.dataset.demoAuthUrl) {
                    const body = new URLSearchParams({
                        csrf: form.querySelector('input[name="csrf"]')?.value || '',
                        pet_id: form.dataset.demoPetId || ''
                    });
                    const response = await fetch(form.dataset.demoAuthUrl, {
                        method: 'POST',
                        credentials: 'same-origin',
                        headers: {
                            'Accept': 'application/json',
                            'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
                        },
                        body: body.toString()
                    });
                    const payload = await response.json().catch(() => null);
                    if (!response.ok || !payload?.ok || !payload.code) {
                        throw new Error(payload?.error || 'No se pudo generar el código temporal. Completalo manualmente.');
                    }
                    authCodeInput.value = payload.formatted || payload.code;
                    authCodeInput.dispatchEvent(new Event('input', { bubbles: true }));
                    authCodeInput.dispatchEvent(new Event('change', { bubbles: true }));
                    demoAuthCodeLoaded = true;
                }

                if (updated.length || filesLoaded || demoAuthCodeLoaded) {
                    const needsExistingPet = form.id === 'turnoForm' && form.querySelector('#turnoPet')?.disabled;
                    const needsUploadClick = filesLoaded && form.querySelector('input[type="file"][data-demo-prefill-ready="true"]');
                    if (needsUploadClick) {
                        button.querySelector('span').textContent = 'Subir archivo de ejemplo';
                        status.textContent = 'Archivo de muestra listo. Tocá de nuevo para subirlo.';
                    } else if (demoAuthCodeLoaded) {
                        status.textContent = 'Ejemplo y código temporal cargados. El código vence en 30 minutos; revisá los datos antes de guardar.';
                    } else if (needsExistingPet) {
                        status.textContent = 'Ejemplo cargado. Buscá un tutor registrado para habilitar la selección de mascota.';
                    } else {
                        status.textContent = 'Ejemplo cargado. Revisá los datos antes de guardar.';
                    }
                } else {
                    status.textContent = 'No se encontraron campos que se puedan completar.';
                }
            } catch (error) {
                status.textContent = error?.message?.includes('código temporal')
                    ? error.message
                    : 'No se pudo cargar el ejemplo. Podés completar el formulario manualmente.';
            } finally {
                button.disabled = false;
            }
        });
    });
}

function isDemoPrefillForm(form) {
    const method = (form.getAttribute('method') || '').toLowerCase();
    const explicitlyEnabled = form.dataset.demoPrefill === 'true';
    if (form.dataset.noDemoPrefill === 'true') return false;
    if (method === 'get' || form.hidden || (!explicitlyEnabled && form.matches('.auth-form, [role="search"]')) || form.matches('[data-confirm]') || form.style.display === 'none') return false;
    if (/delete|eliminar|borrar|estado|status|logout|buscar|search/i.test(form.id || '')) return false;
    if ((form.getAttribute('onsubmit') || '').toLowerCase().includes('confirm(')) return false;

    const action = (form.querySelector('input[type="hidden"][name="action"]')?.value || '').trim();
    if (/delete|eliminar|borrar|status|estado|cambiar_estado/i.test(action)) return false;

    const newRecordAction = /^(crear|create|nuevo|new|registrar|register|agregar|add)(?:_|$)/i.test(action);
    const editAction = /^(editar|edit|actualizar|update|modificar|modify)(?:_|$)/i.test(action);
    const editRoute = /\/(?:editar|edit)[^/]*\.php$/i.test(location.pathname);
    const editForm = /edit|editar|actualizar|update|profile|perfil/i.test(form.id || '');
    if (!explicitlyEnabled && !newRecordAction && (editAction || editRoute || editForm)) return false;

    const fields = getDemoFields(form);
    if (!fields.length) return false;
    return fields.some((field) => field.type === 'file' || field.dataset.datePickerEnhanced || field.dataset.appointmentPickerEnhanced || field.matches('textarea, input[type="text"], input[type="email"], input[type="tel"], input[type="url"], input[type="number"], input[type="date"], input[type="datetime-local"], input[type="time"], input[type="radio"], input[type="password"]'));
}

function getDemoFields(form) {
    return Array.from(form.querySelectorAll('input, select, textarea')).filter((field) => {
        if (field.matches('select[data-date-picker-part]')) return false;
        if (field.disabled || field.readOnly || (field.type === 'hidden' && !field.dataset.datePickerEnhanced && !field.dataset.appointmentPickerEnhanced) || field.type === 'submit' || field.type === 'button' || field.type === 'reset' || field.type === 'image' || field.type === 'search' || field.type === 'checkbox') return false;
        if (field.type === 'password' && field.autocomplete !== 'new-password') return false;
        return true;
    });
}

function fillDemoField(field, form, example) {
    const context = getDemoContext(form, field);

    if (field.type === 'radio') {
        if (field.checked) return true;
        const options = Array.from(form.querySelectorAll(`input[type="radio"][name="${CSS.escape(field.name)}"]`));
        const choice = options.find((option) => !option.disabled && !option.closest('[hidden]')) || options.find((option) => !option.disabled);
        if (!choice) return false;
        choice.closest('.tc-item')?.removeAttribute('hidden');
        choice.checked = true;
        choice.dispatchEvent(new Event('input', { bubbles: true }));
        choice.dispatchEvent(new Event('change', { bubbles: true }));
        return true;
    }

    if (field.tagName === 'SELECT') {
        const preferred = getPreferredOption(context, example);
        const options = Array.from(field.options).filter((option) => !option.disabled && option.value !== '');
        const choice = options.find((option) => preferred.some((term) => normalizeDemoText(`${option.value} ${option.textContent}`).includes(term))) || options[0];
        if (!choice) return false;
        field.value = choice.value;
        field.dispatchEvent(new Event('input', { bubbles: true }));
        field.dispatchEvent(new Event('change', { bubbles: true }));
        return true;
    }

    if (field.type === 'file') return false;
    if (field.name === 'auth_code' || /\bauth_code\b/i.test(field.name || '')) return false;

    if (field.dataset.datePickerEnhanced && field._vcDatePicker) {
        const value = getDemoDateValue(context, example);
        window.setDatePickerValue(field, value);
        field.dispatchEvent(new Event('input', { bubbles: true }));
        field.dispatchEvent(new Event('change', { bubbles: true }));
        return true;
    }

    if (field.type === 'datetime-local' || field.dataset.appointmentPickerEnhanced) {
        const value = getDemoAppointmentValue(field);
        if (field._vcAppointmentPicker) {
            setDemoAppointmentPicker(field, value);
        } else {
            field.value = value;
        }
        field.dispatchEvent(new Event('input', { bubbles: true }));
        field.dispatchEvent(new Event('change', { bubbles: true }));
        return true;
    }

    const value = getDemoFieldValue(field, context, example);
    if (value === null) return false;
    field.value = value;
    field.dispatchEvent(new Event('input', { bubbles: true }));
    return true;
}

function getDemoContext(form, field) {
    const labelParts = [];
    let node = field.parentElement;
    while (node && node !== form) {
        const label = node.querySelector(':scope > label') || node.querySelector('label');
        if (label?.textContent) {
            labelParts.push(label.textContent);
            break;
        }
        node = node.parentElement;
    }
    const formTitle = form.querySelector('h1, h2, h3, legend')?.textContent || '';
    return normalizeDemoText([
        location.pathname,
        form.id,
        formTitle,
        field.name,
        field.id,
        field.placeholder,
        field.title,
        labelParts.join(' '),
        Array.from(form.querySelectorAll('input[type="hidden"]')).map((input) => `${input.name} ${input.value}`).join(' '),
        Array.from(form.querySelectorAll('input[type="text"], input[type="email"]')).map((input) => input.name).join(' ')
    ].join(' '));
}

function getDemoFieldValue(field, context, example) {
    const name = normalizeDemoText(`${field.name} ${field.id} ${field.placeholder}`);
    if (/dni|documento/.test(name)) return example.dni;
    if (field.dataset.demoField === 'clinic-name') return example.clinicName;
    if (field.dataset.demoField === 'user-first-name') return example.firstName;
    if (field.dataset.demoField === 'user-last-name') return example.lastName;
    if (field.dataset.demoValue !== undefined) return field.dataset.demoValue;
    if (/password|contrasena/.test(name)) return 'VetDemo2026!';
    if (/responsible.?name|responsable/.test(name)) return `${example.firstName} ${example.lastName}`;
    if (/staff.?count|cantidad.?de.?usuarios/.test(name)) return String(example.staffCount);
    if (/email|correo/.test(name) || field.type === 'email') {
        const toEmailPart = (value) => normalizeDemoText(value).replace(/[^a-z0-9]+/g, '.').replace(/^\.+|\.+$/g, '');
        const prefix = /clinic|veterinaria/.test(name)
            ? `contacto.${toEmailPart(example.clinicName)}`
            : toEmailPart(`${example.firstName}.${example.lastName}`);
        return `${prefix}.${example.emailTag}@example.com`;
    }
    if (/cuit|tax.?id/.test(name)) return example.cuit;
    if (/phone|telefono|celular|movil/.test(name) || field.type === 'tel') return example.phone;
    if (/address|direccion|domicilio|street|calle/.test(name)) return example.address;
    if (/username|usuario/.test(name)) return `${example.firstName} ${example.lastName}`;
    if (/localidad|city|ciudad/.test(name)) return example.city;
    if (/zip|postal|codigo.?postal/.test(name)) return example.postalCode;

    if (/breed|raza/.test(name)) return example.breed;
    if (/animal.?type|especie/.test(name)) return example.species;
    if (/\bsexo\b|\bsex\b/.test(name)) return example.sex;
    if (/weight|peso/.test(name)) return example.weight;
    if (/height|altura/.test(name)) return example.height;

    if (/subject|asunto/.test(name)) return `Consulta de ${example.firstName} sobre VetCare.`;
    if (/diagnos/.test(name)) return example.diagnosis;
    if (/treatment|tratamiento/.test(name)) return example.treatment;
    if (/notes|notas|observaciones|symptom|sintomas|mensaje|message|descripcion|description/.test(name)) {
        if (/ayuda|contacto|support/.test(context)) return `Hola, soy ${example.firstName} y quisiera recibir más información sobre VetCare.`;
        return /consulta|historia|clinical|medic|symptom|sintoma/.test(context)
            ? example.note
            : `Datos de ejemplo de ${example.clinicName} para una presentación de VetCare.`;
    }

    const isGenericNameField = ['name', 'nombre'].includes(String(field.name || '').toLowerCase());
    if (/clinic.?name|veterinaria/.test(name)
        || (isGenericNameField && /nombre de la veterinaria|alta de nueva clinica veterinaria/.test(context))) {
        return example.clinicName;
    }
    if (/pet.?name|mascota/.test(name) || /nombre de la mascota/.test(context)) return example.petName;
    if (/full.?name|nombre.?completo|nombre.?y.?apellido/.test(name)) return `${example.firstName} ${example.lastName}`;
    if (/\bapellido\b|last.?name|surname/.test(name)) return example.lastName;
    if (/\bnombre\b|first.?name/.test(name)) {
        return example.firstName;
    }
    if (/medication|medicamento|farmaco/.test(name)) return /stock/.test(context) ? 'Producto de ejemplo' : example.product;
    if (/brand|marca/.test(name)) return example.brand;
    if (/^role$|rol$/.test(name)) return 'doctor';

    if (field.type === 'number') {
        const min = Number(field.min);
        if (Number.isFinite(min)) return String(Math.max(min, 1));
        return '1';
    }
    if (field.type === 'password') return 'VetDemo2026!';
    if (field.type === 'time') return /closing|cierre/i.test(name) ? example.closingTime : example.openingTime;
    if (field.type === 'url') return `https://example.com/vetcare-demo-${example.sequence + 1}`;
    if (field.type === 'text') return `Ejemplo ${example.sequence + 1} · ${example.firstName}`;
    if (field.tagName === 'TEXTAREA') return `Datos del ejemplo ${example.sequence + 1} de ${example.clinicName} para la presentación de VetCare.`;
    return null;
}

function getPreferredOption(context, example) {
    if (/animal.?type|especie/.test(context)) return [normalizeDemoText(example.species)];
    if (/\bsexo\b|\bsex\b/.test(context)) return [normalizeDemoText(example.sex)];
    if (/province|provincia/.test(context)) return [normalizeDemoText(example.province)];
    if (/reason|motivo/.test(context)) return [normalizeDemoText(example.reason), 'consulta general', 'consulta', 'control'];
    if (/status|estado/.test(context)) return ['confirmado', 'pendiente', 'activo'];
    if (/role|rol/.test(context)) return ['doctor', 'veterinario', 'jefe'];
    if (/medication|medicamento|farmaco/.test(context)) return ['otro'];
    return [];
}

function getDemoDateValue(context, example) {
    const date = new Date();
    if (/birth|nacimiento|\bfecha de nacimiento\b/.test(context)) date.setFullYear(date.getFullYear() - example.age);
    else if (/next.?dose|proxima.?dosis|proximo.?refuerzo/.test(context)) date.setDate(date.getDate() + 20 + (example.sequence % 25));
    else date.setFullYear(date.getFullYear() + 1 + (example.sequence % 2));
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
}

function getDemoAppointmentValue(field) {
    const allowedDays = (field.dataset.days || '').split(',').map(Number).filter(Boolean);
    const taken = new Set((field.dataset.taken || '').split(',').filter(Boolean));
    const preferredDay = Number(field.dataset.demoDay) || 0;
    const startMatch = /^(\d{2}):(\d{2})$/.exec(field.dataset.timeStart || '09:00');
    const endMatch = /^(\d{2}):(\d{2})$/.exec(field.dataset.timeEnd || '18:00');
    const start = startMatch ? Number(startMatch[1]) * 60 + Number(startMatch[2]) : 9 * 60;
    const end = endMatch ? Number(endMatch[1]) * 60 + Number(endMatch[2]) : 18 * 60;

    for (let offset = 1; offset <= (preferredDay ? 370 : 30); offset += 1) {
        const date = new Date();
        date.setHours(0, 0, 0, 0);
        date.setDate(date.getDate() + offset);
        if (preferredDay && date.getDate() !== preferredDay) continue;
        const isoDate = `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
        const isoDay = date.getDay() || 7;
        if (allowedDays.length && !allowedDays.includes(isoDay)) continue;

        for (let minutes = start; minutes <= end; minutes += 15) {
            const time = `${String(Math.floor((minutes % 1440) / 60)).padStart(2, '0')}:${String(minutes % 60).padStart(2, '0')}`;
            if (!taken.has(`${isoDate}T${time}`)) return `${isoDate}T${time}`;
        }
    }

    if (preferredDay) {
        const now = new Date();
        const fallback = new Date(now.getFullYear(), now.getMonth(), preferredDay, 10, 0, 0, 0);
        if (fallback <= now) fallback.setMonth(fallback.getMonth() + 1);
        return `${fallback.getFullYear()}-${String(fallback.getMonth() + 1).padStart(2, '0')}-${String(fallback.getDate()).padStart(2, '0')}T10:00`;
    }

    const fallback = new Date();
    fallback.setDate(fallback.getDate() + 2);
    fallback.setHours(10, 0, 0, 0);
    return `${fallback.getFullYear()}-${String(fallback.getMonth() + 1).padStart(2, '0')}-${String(fallback.getDate()).padStart(2, '0')}T10:00`;
}

function setDemoAppointmentPicker(field, value) {
    const picker = field._vcAppointmentPicker;
    const [datePart, timePart] = value.split('T');
    const [year, month, day] = datePart.split('-');
    picker.year.value = year;
    picker.year.dispatchEvent(new Event('change', { bubbles: true }));
    picker.month.value = String(Number(month));
    picker.month.dispatchEvent(new Event('change', { bubbles: true }));
    picker.day.value = String(Number(day));
    picker.day.dispatchEvent(new Event('change', { bubbles: true }));
    picker.time.value = timePart;
    picker.sync();
}

async function loadDemoFile(input, form, example) {
    const acceptsWebp = /\.webp|image\/webp/i.test(input.accept || '');
    const hasAnimalType = Boolean(form?.querySelector('[name="animal_type"]'));
    const isPetImage = hasAnimalType || /pet|mascota/i.test(`${input.name} ${input.id}`);
    const animalType = form?.querySelector('[name="animal_type"]')?.value || example?.species || '';
    const petAvatarUrl = isPetImage ? detectPetAvatar(animalType) : '';
    const petAvatarAsset = petAvatarUrl ? petAvatarUrl.split('/').pop().split('?')[0] : '';
    let asset = isPetImage && acceptsWebp ? (petAvatarAsset || 'otro_generico.webp') : 'admin_generico.jpg';
    if (!acceptsWebp && /image\/jpeg|\.jpe?g/i.test(input.accept || '')) asset = 'admin_generico.jpg';
    if (!isDemoFileAccepted(input.accept, asset)) {
        asset = isPetImage && acceptsWebp ? (petAvatarAsset || 'otro_generico.webp') : 'admin_generico.jpg';
        if (!isDemoFileAccepted(input.accept, asset)) return false;
    }

    const base = String(window.BASE_URL || '').replace(/\/$/, '');
    const response = await fetch(`${base}/assets/${asset}`, { credentials: 'same-origin' });
    if (!response.ok) return false;
    const blob = await response.blob();
    const filename = `ejemplo-vetcare.${asset.split('.').pop()}`;
    const file = new File([blob], filename, { type: blob.type || (asset.endsWith('.webp') ? 'image/webp' : 'image/jpeg') });
    const transfer = new DataTransfer();
    transfer.items.add(file);
    input.files = transfer.files;
    if (input.hasAttribute('data-auto-submit')) {
        input.dataset.demoPrefillReady = 'true';
        return true;
    }
    input.dispatchEvent(new Event('input', { bubbles: true }));
    input.dispatchEvent(new Event('change', { bubbles: true }));
    return true;
}

function isDemoFileAccepted(accept, asset) {
    if (!accept) return true;
    const extension = `.${asset.split('.').pop()}`.toLowerCase();
    const mime = extension === '.webp' ? 'image/webp' : 'image/jpeg';
    return accept.split(',').some((item) => {
        const value = item.trim().toLowerCase();
        return value === extension || value === mime || value === 'image/*';
    });
}

function normalizeDemoText(value) {
    return String(value || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
}

function initPortalInteractiveGridBackground() {
    const svg = document.getElementById('portalInteractiveGridBackground');
    if (!svg) return;

    const cellSize = 40;
    const namespace = 'http://www.w3.org/2000/svg';
    let columns = 0;
    let rows = 0;

    function createGrid() {
        const width = window.innerWidth;
        const height = window.innerHeight;
        columns = Math.ceil(width / cellSize);
        rows = Math.ceil(height / cellSize);

        const fragment = document.createDocumentFragment();
        for (let row = 0; row < rows; row++) {
            for (let column = 0; column < columns; column++) {
                const cell = document.createElementNS(namespace, 'rect');
                cell.setAttribute('x', String(column * cellSize));
                cell.setAttribute('y', String(row * cellSize));
                cell.setAttribute('width', String(cellSize));
                cell.setAttribute('height', String(cellSize));
                cell.setAttribute('fill', 'none');
                cell.setAttribute('stroke', 'currentColor');
                cell.setAttribute('stroke-opacity', '.11');
                fragment.appendChild(cell);
            }
        }
        svg.replaceChildren(fragment);
    }

    createGrid();
    window.addEventListener('resize', createGrid, { passive: true });
}

function initClientTopographyBackground() {
    const canvas = document.getElementById('clientTopographyBackground');
    if (!canvas) return;

    const ctx = canvas.getContext('2d', { alpha: true });
    if (!ctx) return;

    const gridSpacing = 32;
    const contourStep = 0.105;
    let width = 0;
    let height = 0;
    let pixelRatio = 1;
    let columns = 0;
    let rows = 0;
    let grid = new Float32Array(0);

    function addCrossing(points, count, ax, ay, av, bx, by, bv, level) {
        if ((av < level && bv >= level) || (bv < level && av >= level)) {
            const fraction = (level - av) / (bv - av);
            points[count] = ax + (bx - ax) * fraction;
            points[count + 1] = ay + (by - ay) * fraction;
            return count + 2;
        }
        return count;
    }

    function sampleTerrain(x, y) {
        return Math.sin(x * .006 + Math.sin(y * .0038) * .8) * .38
            + Math.cos(y * .007 - x * .0022) * .31
            + Math.sin((x + y) * .0042) * .2
            + Math.cos((x * .45 - y) * .009) * .11;
    }

    function drawContours() {
        const darkMode = document.documentElement.dataset.theme === 'dark';
        ctx.strokeStyle = darkMode ? 'rgba(111, 205, 168, .24)' : 'rgba(27, 112, 93, .21)';
        ctx.lineWidth = 1.15;
        ctx.lineCap = 'round';
        ctx.lineJoin = 'round';

        for (let row = 0; row < rows; row++) {
            const y = row * gridSpacing;
            for (let column = 0; column < columns; column++) {
                const x = column * gridSpacing;
                grid[row * columns + column] = sampleTerrain(x, y);
            }
        }

        const firstLevel = -16;
        const lastLevel = 16;
        const intersections = new Float32Array(8);
        for (let levelIndex = firstLevel; levelIndex <= lastLevel; levelIndex++) {
            const level = levelIndex * contourStep;
            ctx.beginPath();

            for (let row = 0; row < rows - 1; row++) {
                const y = row * gridSpacing;
                const rowOffset = row * columns;
                for (let column = 0; column < columns - 1; column++) {
                    const x = column * gridSpacing;
                    const v0 = grid[rowOffset + column];
                    const v1 = grid[rowOffset + column + 1];
                    const v2 = grid[rowOffset + columns + column + 1];
                    const v3 = grid[rowOffset + columns + column];
                    const min = Math.min(v0, v1, v2, v3);
                    const max = Math.max(v0, v1, v2, v3);
                    if (level < min || level > max) continue;

                    let count = 0;
                    count = addCrossing(intersections, count, x, y, v0, x + gridSpacing, y, v1, level);
                    count = addCrossing(intersections, count, x + gridSpacing, y, v1, x + gridSpacing, y + gridSpacing, v2, level);
                    count = addCrossing(intersections, count, x + gridSpacing, y + gridSpacing, v2, x, y + gridSpacing, v3, level);
                    count = addCrossing(intersections, count, x, y + gridSpacing, v3, x, y, v0, level);

                    if (count === 4) {
                        ctx.moveTo(intersections[0], intersections[1]);
                        ctx.lineTo(intersections[2], intersections[3]);
                    } else if (count === 8) {
                        const centerIsHigh = (v0 + v1 + v2 + v3) / 4 >= level;
                        if (centerIsHigh) {
                            ctx.moveTo(intersections[0], intersections[1]);
                            ctx.lineTo(intersections[2], intersections[3]);
                            ctx.moveTo(intersections[4], intersections[5]);
                            ctx.lineTo(intersections[6], intersections[7]);
                        } else {
                            ctx.moveTo(intersections[0], intersections[1]);
                            ctx.lineTo(intersections[6], intersections[7]);
                            ctx.moveTo(intersections[2], intersections[3]);
                            ctx.lineTo(intersections[4], intersections[5]);
                        }
                    }
                }
            }

            ctx.stroke();
        }
    }

    function drawScene() {
        ctx.clearRect(0, 0, width, height);
        drawContours();
    }

    function resizeCanvas() {
        pixelRatio = Math.min(window.devicePixelRatio || 1, 1.25);
        width = window.innerWidth;
        height = window.innerHeight;
        canvas.width = Math.round(width * pixelRatio);
        canvas.height = Math.round(height * pixelRatio);
        canvas.style.width = `${width}px`;
        canvas.style.height = `${height}px`;
        ctx.setTransform(pixelRatio, 0, 0, pixelRatio, 0, 0);
        columns = Math.ceil(width / gridSpacing) + 1;
        rows = Math.ceil(height / gridSpacing) + 1;
        grid = new Float32Array(columns * rows);
        drawScene();
    }

    resizeCanvas();
    window.addEventListener('resize', resizeCanvas, { passive: true });
    const themeObserver = new MutationObserver(() => drawScene());
    themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
}

function initLandingCardReveal() {
    const main = document.querySelector('main.main-landing');
    if (!main || !('IntersectionObserver' in window) || window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;

    const selector = '.feature-card-clean, .pricing-card, .pricing-guarantee-card, .value-card, .about-side-card, .migration-card, .faq-item, .stat-item-box, .mockup-card-main, .migration-banner-container, .migration-steps-box, .about-story-card, .legal-article-card, .final-cta-box, .contact-card-form, .contact-sidebar-card, .contact-map-card, .card, .panel';
    const targets = Array.from(main.querySelectorAll(selector));
    if (!targets.length) return;

    const observer = new IntersectionObserver((entries, currentObserver) => {
        entries.forEach(entry => {
            if (!entry.isIntersecting) return;
            entry.target.classList.add('is-revealed');
            currentObserver.unobserve(entry.target);
        });
    }, { threshold: 0.06, rootMargin: '0px 0px -20px 0px' });

    targets.forEach((element, index) => {
        element.style.setProperty('--reveal-delay', `${(index % 4) * 75}ms`);
        element.classList.add('scroll-reveal');
        observer.observe(element);
    });
}

// ============================================================================
// COMPONENTE ATTACHMENTS & FLOW BUTTON (Vanilla JS)
// Inspirado en @syeddhasnainn/attachments y @xubohuah/flow-button de 21st.dev
// ============================================================================
function initAttachmentUploaders() {
    document.querySelectorAll('.attachment-uploader').forEach(uploader => {
        if (uploader.dataset.initialized === 'true') return;
        uploader.dataset.initialized = 'true';

        const dropzone = uploader.querySelector('.attachment-dropzone');
        const input = uploader.querySelector('.attachment-input-hidden');
        const card = uploader.querySelector('.attachment-preview-card');
        const errorAlert = uploader.querySelector('.attachment-upload-error');
        const removeBtn = uploader.querySelector('.attachment-remove-btn');
        const filenameEl = uploader.querySelector('.attachment-filename');
        const sizeEl = uploader.querySelector('.attachment-filesize');
        const thumbEl = uploader.querySelector('.attachment-thumb');
        const progressBar = uploader.querySelector('.attachment-progress-bar');
        const form = uploader.closest('form');
        const flowBtn = form ? form.querySelector('.btn-flow') : null;

        if (!input || !dropzone) return;
        if (flowBtn) flowBtn.disabled = true;

        // Abrir selector al hacer clic o presionar Enter en el dropzone
        dropzone.addEventListener('click', () => input.click());
        dropzone.setAttribute('tabindex', '0');
        dropzone.setAttribute('role', 'button');
        dropzone.setAttribute('aria-label', 'Seleccionar o arrastrar archivo');

        dropzone.addEventListener('keydown', (e) => {
            if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                input.click();
            }
        });

        // Eventos Drag & Drop
        ['dragenter', 'dragover'].forEach(eventName => {
            dropzone.addEventListener(eventName, (e) => {
                e.preventDefault();
                e.stopPropagation();
                dropzone.classList.add('is-dragover');
            });
        });

        ['dragleave', 'drop'].forEach(eventName => {
            dropzone.addEventListener(eventName, (e) => {
                e.preventDefault();
                e.stopPropagation();
                dropzone.classList.remove('is-dragover');
            });
        });

        dropzone.addEventListener('drop', (e) => {
            const dt = e.dataTransfer;
            if (dt && dt.files && dt.files.length) {
                const file = dt.files[0];
                if (!validateFile(file)) {
                    clearSelectedFile();
                    showFileError(file);
                    return;
                }
                clearFileError();
                input.files = dt.files;
                handleFileSelect(file);
                if (input.dataset.autoSubmit === 'true' && form) {
                    form.requestSubmit();
                }
            }
        });

        // Cambio manual en el input de archivo
        input.addEventListener('change', () => {
            if (input.files && input.files[0]) {
                const file = input.files[0];
                if (!validateFile(file)) {
                    clearSelectedFile();
                    showFileError(file);
                    return;
                }
                clearFileError();
                handleFileSelect(file);
                if (input.dataset.autoSubmit === 'true' && form) {
                    form.requestSubmit();
                }
            }
        });

        function validateFile(file) {
            const extension = file.name.split('.').pop().toLowerCase();
            const accept = (input.getAttribute('accept') || '').toLowerCase();
            const allowedExtensions = accept.split(',')
                .map(value => value.trim().replace(/^\./, ''))
                .filter(value => value && !value.includes('/'));
            const maxSize = Number(input.dataset.maxSizeBytes || 5 * 1024 * 1024);
            return allowedExtensions.includes(extension) && file.size <= maxSize;
        }

        function showFileError(file) {
            if (!errorAlert) return;
            const maxSize = Number(input.dataset.maxSizeBytes || 5 * 1024 * 1024);
            const message = file.size > maxSize
                ? `El archivo supera el límite de ${Math.round(maxSize / (1024 * 1024))} MB. No se adjuntó.`
                : 'Formato no permitido. Revisá los formatos aceptados. El archivo no se adjuntó.';
            errorAlert.innerHTML = '<i class="fa-solid fa-circle-exclamation notice-icon"></i><span></span>';
            errorAlert.querySelector('span').textContent = message;
            errorAlert.style.display = 'flex';
        }

        function clearFileError() {
            if (errorAlert) errorAlert.style.display = 'none';
        }

        function clearSelectedFile() {
            input.value = '';
            if (card) card.classList.remove('has-file');
            dropzone.style.display = 'block';
            if (thumbEl) thumbEl.innerHTML = '';
            if (flowBtn) flowBtn.disabled = true;
        }

        function formatBytes(bytes, decimals = 1) {
            if (!bytes || bytes === 0) return '0 Bytes';
            const k = 1024;
            const dm = decimals < 0 ? 0 : decimals;
            const sizes = ['Bytes', 'KB', 'MB', 'GB'];
            const i = Math.floor(Math.log(bytes) / Math.log(k));
            return parseFloat((bytes / Math.pow(k, i)).toFixed(dm)) + ' ' + sizes[i];
        }

        function handleFileSelect(file) {
            if (filenameEl) filenameEl.textContent = file.name;
            if (sizeEl) sizeEl.textContent = formatBytes(file.size);

            // Generar vista previa en miniatura o icono representativo
            if (thumbEl) {
                thumbEl.innerHTML = '';
                if (file.type.startsWith('image/')) {
                    const img = document.createElement('img');
                    img.src = URL.createObjectURL(file);
                    img.alt = file.name;
                    img.onload = () => URL.revokeObjectURL(img.src);
                    thumbEl.appendChild(img);
                } else if (file.type === 'application/pdf' || file.name.toLowerCase().endsWith('.pdf')) {
                    thumbEl.innerHTML = '<i class="fa-solid fa-file-pdf" style="color: #dc2626;"></i>';
                } else if (file.name.match(/\.(doc|docx)$/i)) {
                    thumbEl.innerHTML = '<i class="fa-solid fa-file-word" style="color: #2b579a;"></i>';
                } else if (file.name.match(/\.(xls|xlsx|csv)$/i)) {
                    thumbEl.innerHTML = '<i class="fa-solid fa-file-excel" style="color: #217346;"></i>';
                } else {
                    thumbEl.innerHTML = '<i class="fa-solid fa-file-lines" style="color: var(--green);"></i>';
                }
            }

            // Ocultar zona de soltar y mostrar tarjeta de adjunto con animación
            if (card) {
                dropzone.style.display = 'none';
                card.classList.add('has-file');
            }

            if (flowBtn) {
                flowBtn.removeAttribute('disabled');
            }
        }

        // Botón (×) para remover el archivo seleccionado
        if (removeBtn) {
            removeBtn.addEventListener('click', (e) => {
                e.preventDefault();
                e.stopPropagation();
                clearSelectedFile();
                clearFileError();
            });
        }

        // Animación fluida al enviar el formulario (FlowButton + Progress Bar)
        if (form && flowBtn) {
            form.addEventListener('submit', (e) => {
                if (!input.files || input.files.length === 0) {
                    e.preventDefault();
                    if (errorAlert) {
                        errorAlert.innerHTML = '<i class="fa-solid fa-circle-exclamation notice-icon"></i><span></span>';
                        errorAlert.querySelector('span').textContent = 'Seleccioná un archivo antes de enviarlo.';
                        errorAlert.style.display = 'flex';
                    }
                    return;
                }

                uploader.classList.add('is-uploading');
                flowBtn.classList.add('is-flowing');
                flowBtn.innerHTML = '<i class="fa-solid fa-circle-notch fa-spin btn-flow-icon"></i> <span>Subiendo archivo...</span>';

                if (progressBar) {
                    progressBar.style.width = '25%';
                    setTimeout(() => progressBar.style.width = '65%', 350);
                    setTimeout(() => progressBar.style.width = '95%', 700);
                }
            });
        }
    });
}

// ============================================================================
// Detección y Vista Previa Dinámica de Avatar de Mascotas por Tipo de Animal
// ============================================================================
function detectPetAvatar(animalType) {
    const typeNorm = (animalType || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').trim();

    const avatars = window.PET_GENERIC_AVATARS || {
        dog: (window.BASE_URL || '') + '/assets/perro_generico.webp',
        cat: (window.BASE_URL || '') + '/assets/gato_generico.webp',
        bird: (window.BASE_URL || '') + '/assets/ave_generico.webp',
        rodent: (window.BASE_URL || '') + '/assets/roedor_generico.webp',
        reptile: (window.BASE_URL || '') + '/assets/reptil_generico.webp',
        other: (window.BASE_URL || '') + '/assets/otro_generico.webp'
    };

    switch (typeNorm) {
        case 'perro':
            return avatars.dog;
        case 'gato':
            return avatars.cat;
        case 'ave':
            return avatars.bird;
        case 'roedor':
            return avatars.rodent;
        case 'reptil':
            return avatars.reptile;
        case 'otro':
        default:
            return avatars.other;
    }
}
window.detectPetAvatar = detectPetAvatar;

function setupPetAvatarLivePreview(cfg) {
    const { typeInput, photoInput, previewImg, titleEl, subEl } = cfg;
    if (!previewImg) return;

    let hasCustomPhoto = false;

    function update() {
        if (hasCustomPhoto) return;
        const type = typeInput ? typeInput.value : '';
        const src = detectPetAvatar(type);
        if (previewImg.src !== src) {
            previewImg.style.transform = 'scale(0.88)';
            setTimeout(() => {
                previewImg.src = src;
                previewImg.style.transform = 'scale(1)';
            }, 120);
        }
        if (titleEl) {
            titleEl.textContent = type ? 'Avatar ilustrado: ' + type : 'Avatar ilustrado: Otro';
        }
        if (subEl) {
            subEl.textContent = type 
                ? 'Ilustración genérica asignada para ' + type + '. Podés adjuntar una foto propia si lo preferís.'
                : 'Seleccioná un tipo de animal para asignar su avatar o subí una foto propia.';
        }
    }

    if (typeInput) {
        typeInput.addEventListener('change', update);
        typeInput.addEventListener('input', update);
    }

    if (photoInput) {
        photoInput.addEventListener('change', function() {
            if (this.files && this.files[0]) {
                const file = this.files[0];
                const reader = new FileReader();
                reader.onload = function(e) {
                    hasCustomPhoto = true;
                    previewImg.src = e.target.result;
                    if (titleEl) titleEl.textContent = 'Foto personalizada seleccionada';
                    if (subEl) subEl.textContent = file.name + ' (' + (file.size / 1024).toFixed(0) + ' KB)';
                };
                reader.readAsDataURL(file);
            } else {
                hasCustomPhoto = false;
                update();
            }
        });
    }

    update();
}
window.setupPetAvatarLivePreview = setupPetAvatarLivePreview;

