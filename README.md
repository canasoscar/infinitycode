# InfinityCode

## Configuración local

1. Crear una base de datos MariaDB/MySQL llamada `infinitycode`.
2. Importar `database/infinitycode.sql` desde phpMyAdmin o con el cliente MySQL.
3. Revisar las credenciales `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME` y `DB_PASSWORD` en `.env`.
4. Instalar dependencias y generar la clave de Laravel:

   ```bash
   composer install
   php artisan key:generate
   ```

5. Iniciar el servidor:

   ```bash
   php artisan serve
   ```

Abrir `http://127.0.0.1:8000`. El registro guarda cuentas en `usuario` y la información de roles en `rol`. El acceso verifica la contraseña cifrada y crea una sesión. Los productos se guardan en `producto`; categoría, ubicación y unidad de medida se relacionan con `categoria`, `ubicacion` y `medida`. Las ventas se registran en `venta` y `detalle_venta` (el disparador de la base descuenta el stock); las entradas se registran en `movimiento_inventario` y `detalle_movimiento`, actualizando también el stock.

## Campos de producto

Además del SKU y nombre, el formulario guarda descripción, precio unitario, stock actual, stock mínimo, peso, URL de imagen, categoría, ubicación y medida. El inventario muestra todos esos datos.

> El archivo SQL suministrado no contiene registros iniciales de roles, categorías, ubicaciones ni unidades; el registro crea el rol elegido cuando hace falta y el formulario crea las categorías, ubicaciones y medidas que se ingresen.


## Actualización InfinityCode (diciembre 2026)

1. Haz una copia de seguridad de la base de datos actual.
2. En phpMyAdmin selecciona `infinitycode` y ejecuta `database/actualizacion_infinitycode.sql` una sola vez. Este script agrega campos de fechas y datos de pago, crea métodos de pago faltantes y reasigna las cuentas con rol Cliente a Usuario antes de eliminar ese rol. No elimina tablas.
3. Configura `.env` con los datos de MySQL.
4. Para enviar enlaces reales de recuperación configura `MAIL_MAILER=smtp`, `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_ENCRYPTION=tls`, `MAIL_FROM_ADDRESS` y `MAIL_FROM_NAME`. En entorno local con `MAIL_MAILER=log`, el enlace se escribe en `storage/logs/laravel.log`; no se envía al buzón.
5. Ejecuta `composer install`, `php artisan optimize:clear` y `php artisan serve`.

Los reportes filtran por mes calendario (AAAA-MM). Para productos y usuarios históricos sin fecha, la actualización asigna la fecha de ejecución del script; no representa necesariamente la fecha real de creación.

El descuento de stock de ventas se realiza mediante el trigger existente `trg_actualizar_stock_venta`; el controlador valida el stock bajo bloqueo transaccional y no vuelve a descontarlo manualmente.
