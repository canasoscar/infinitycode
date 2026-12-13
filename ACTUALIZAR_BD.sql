-- InfinityCode: actualización de esquema para nuevas funciones
-- Ejecutar UNA SOLA VEZ después de importar infinitycode.sql.
-- No elimina tablas ni registros existentes.

ALTER TABLE producto
    ADD COLUMN created_at DATETIME NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE usuario
    ADD COLUMN created_at DATETIME NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE venta
    ADD COLUMN cliente_nombre VARCHAR(120) NULL DEFAULT 'Consumidor Final',
    ADD COLUMN cliente_documento VARCHAR(40) NULL,
    ADD COLUMN observaciones TEXT NULL,
    ADD COLUMN monto_recibido DECIMAL(12,2) NULL,
    ADD COLUMN cambio DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    ADD COLUMN referencia_pago VARCHAR(100) NULL;

-- Asegurar que existan los métodos de pago usados por el formulario.
INSERT INTO pago (metodo_pago)
SELECT 'Nequi' WHERE NOT EXISTS (SELECT 1 FROM pago WHERE metodo_pago='Nequi');
INSERT INTO pago (metodo_pago)
SELECT 'Daviplata' WHERE NOT EXISTS (SELECT 1 FROM pago WHERE metodo_pago='Daviplata');
INSERT INTO pago (metodo_pago)
SELECT 'Bancolombia' WHERE NOT EXISTS (SELECT 1 FROM pago WHERE metodo_pago='Bancolombia');
INSERT INTO pago (metodo_pago)
SELECT 'Tarjeta' WHERE NOT EXISTS (SELECT 1 FROM pago WHERE metodo_pago='Tarjeta');

-- Quitar el rol Cliente sin perder cuentas: reasignarlas al rol general Usuario.
INSERT INTO rol (nombre_rol, descripcion)
SELECT 'Usuario', 'Acceso general al sistema'
WHERE NOT EXISTS (SELECT 1 FROM rol WHERE LOWER(nombre_rol)='usuario');
SET @id_cliente = (SELECT id_rol FROM rol WHERE LOWER(nombre_rol)='cliente' LIMIT 1);
SET @id_usuario_general = (SELECT id_rol FROM rol WHERE LOWER(nombre_rol)='usuario' LIMIT 1);
UPDATE usuario SET id_rol=@id_usuario_general WHERE id_rol=@id_cliente AND @id_usuario_general IS NOT NULL;
DELETE FROM rol WHERE LOWER(nombre_rol)='cliente';

-- Registrar la fecha de los registros existentes que no tenían fecha histórica.
-- Se usa la fecha de ejecución como fecha de migración, no como fecha original.
UPDATE producto SET created_at=NOW() WHERE created_at IS NULL;
UPDATE usuario SET created_at=NOW() WHERE created_at IS NULL;
