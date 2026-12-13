-- InfinityCode: proteger stock_minimo al insertar detalles de venta.
-- Ejecutar UNA SOLA VEZ en phpMyAdmin > infinitycode > SQL.
-- No modifica columnas ni elimina datos.
DROP TRIGGER IF EXISTS trg_validar_stock_minimo_venta;
DELIMITER $$
CREATE TRIGGER trg_validar_stock_minimo_venta
BEFORE INSERT ON detalle_venta
FOR EACH ROW
BEGIN
    DECLARE v_stock INT DEFAULT 0;
    DECLARE v_minimo INT DEFAULT 0;

    SELECT stock_actual, stock_minimo
      INTO v_stock, v_minimo
      FROM producto
     WHERE id_producto = NEW.id_producto;

    IF (v_stock - NEW.cantidad) < v_minimo THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock insuficiente: la venta no puede dejar el inventario por debajo del stock minimo.';
    END IF;
END$$
DELIMITER ;
