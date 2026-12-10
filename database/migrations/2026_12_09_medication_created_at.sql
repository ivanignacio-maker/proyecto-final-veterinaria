-- Agrega fecha de ingreso para ordenar el inventario.
-- En los productos anteriores se usa updated_at como aproximación disponible.
ALTER TABLE medications
    ADD COLUMN created_at TIMESTAMP NULL DEFAULT NULL AFTER last_restock_quantity;

UPDATE medications
SET created_at = updated_at
WHERE created_at IS NULL;

ALTER TABLE medications
    MODIFY COLUMN created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
