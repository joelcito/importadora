# Trazabilidad de requisitos e historias

| Requisito | Funcionalidad | Historia | Entidades | Escenarios BDD |
| --- | --- | --- | --- | --- |
| RF-01 | Autenticación | HU-01 | Usuario, Rol | [Inicio de sesión válido](../features/acceso.feature); [Rechazar una contraseña incorrecta](../features/acceso.feature) |
| RF-01 | Autenticación | HU-02 | Usuario, Rol | [Consultar productos con permiso](../features/acceso.feature); [Bloquear una consulta sin sesión](../features/acceso.feature) |
| RF-01 | Autenticación | HU-03 | Usuario, Rol | [Cerrar una sesión activa](../features/acceso.feature); [Intentar cerrar una sesión inexistente](../features/acceso.feature) |
| RF-02 | Gestión de usuarios | HU-16 | Usuario, Rol | [Crear un usuario con rol asignado](../features/acceso.feature); [Rechazar un correo de usuario duplicado](../features/acceso.feature) |
| RF-03 | Roles y permisos | HU-16 | Usuario, Rol | [Crear un usuario con rol asignado](../features/acceso.feature); [Rechazar un correo de usuario duplicado](../features/acceso.feature) |
| RF-03 | Roles y permisos | HU-27 | Usuario, Rol | [Permitir al vendedor consultar sus operaciones](../features/acceso.feature); [Denegar al vendedor la administración de roles](../features/acceso.feature) |
| RF-04 | Gestión de sucursales | HU-17 | Sucursal | [Dar de alta una sucursal](../features/importadora-click.feature); [Rechazar el código de una sucursal existente](../features/importadora-click.feature) |
| RF-05 | Gestión de clientes | HU-18 | Cliente, Venta | [Registrar una venta a nombre de una cliente](../features/importadora-click.feature); [Rechazar una venta con cliente inexistente](../features/importadora-click.feature) |
| RF-06 | Gestión de categorías | HU-19 | Categoría, Producto | [Clasificar un portátil en Computadoras](../features/importadora-click.feature); [Rechazar una categoría inexistente al registrar el producto](../features/importadora-click.feature) |
| RF-07 | Gestión de productos | HU-19 | Producto, Categoría | [Clasificar un portátil en Computadoras](../features/importadora-click.feature); [Rechazar una categoría inexistente al registrar el producto](../features/importadora-click.feature) |
| RF-07 | Gestión de productos | HU-04 | Producto, Categoría | [Dar de alta un producto con saldo inicial cero](../features/productos.feature); [Rechazar un producto con precio cero](../features/productos.feature) |
| RF-07 | Gestión de productos | HU-05 | Producto, Categoría | [Encontrar coincidencias parciales en el catálogo](../features/productos.feature); [Buscar un producto inexistente](../features/productos.feature) |
| RF-07 | Gestión de productos | HU-06 | Producto, Categoría | [Editar los datos comerciales sin cambiar el saldo](../features/productos.feature); [Rechazar un cambio de precio inválido](../features/productos.feature) |
| RF-07 | Gestión de productos | HU-07 | Producto, Categoría | [Aceptar un SKU diferente con el mismo prefijo](../features/productos.feature); [Rechazar SKU duplicado con diferencias de mayúsculas](../features/productos.feature) |
| RF-07 | Gestión de productos | HU-08 | Producto, Categoría | [Archivar y restaurar un producto sin stock](../features/productos.feature); [Proteger un producto con existencias](../features/productos.feature) |
| RF-08 | Registro de unidades por serie | HU-20 | Unidad serializada, Entrada, Producto | [Recibir dos portátiles con sus series](../features/importadora-click.feature); [Rechazar una serie ya usada en otra sucursal](../features/importadora-click.feature) |
| RF-09 | Disponibilidad por número de serie | HU-21 | Unidad serializada, Sucursal | [Consultar una serie disponible en su sucursal](../features/importadora-click.feature); [Buscar una serie desconocida](../features/importadora-click.feature) |
| RF-10 | Stock independiente por sucursal | HU-22 | Existencia, Sucursal, Producto | [Mantener existencias separadas por sucursal](../features/importadora-click.feature); [Rechazar una consulta con sucursal inexistente](../features/importadora-click.feature) |
| RF-10 | Stock independiente por sucursal | HU-14 | Existencia, Sucursal, Producto | [Incluir el saldo igual al mínimo](../features/inventario.feature); [Buscar niveles bajos cuando el saldo supera el mínimo](../features/inventario.feature) |
| RF-11 | Ingreso de stock | HU-20 | Entrada, Existencia, Sucursal | [Recibir dos portátiles con sus series](../features/importadora-click.feature); [Rechazar una serie ya usada en otra sucursal](../features/importadora-click.feature) |
| RF-11 | Ingreso de stock | HU-09 | Entrada, Existencia, Sucursal | [Registrar una reposición con nota](../features/inventario.feature); [Proteger el saldo de una entrada vacía](../features/inventario.feature) |
| RF-11 | Ingreso de stock | HU-10 | Entrada, Existencia, Sucursal | [Aceptar una entrada de una sola unidad](../features/inventario.feature); [Rechazar cantidades de entrada fuera de rango](../features/inventario.feature) |
| RF-12 | Movimientos de inventario | HU-15 | Entrada, Venta, Línea de venta | [Consultar entradas y salidas del concentrador](../features/inventario.feature); [Consultar movimientos de un producto inexistente](../features/inventario.feature) |
| RF-13 | Registro de ventas | HU-18 | Venta, Cliente, Sucursal | [Registrar una venta a nombre de una cliente](../features/importadora-click.feature); [Rechazar una venta con cliente inexistente](../features/importadora-click.feature) |
| RF-13 | Registro de ventas | HU-11 | Venta, Cliente, Sucursal | [Registrar una venta de dos productos](../features/ventas.feature); [Rechazar productos repetidos en una venta](../features/ventas.feature) |
| RF-13 | Registro de ventas | HU-12 | Venta, Cliente, Sucursal | [Vender exactamente las existencias disponibles](../features/ventas.feature); [Rechazar la venta completa si una línea supera el stock](../features/ventas.feature) |
| RF-14 | Detalle de venta | HU-11 | Venta, Línea de venta | [Registrar una venta de dos productos](../features/ventas.feature); [Rechazar productos repetidos en una venta](../features/ventas.feature) |
| RF-14 | Detalle de venta | HU-13 | Venta, Línea de venta | [Consultar el precio histórico de una venta](../features/ventas.feature); [Consultar el detalle de una venta inexistente](../features/ventas.feature) |
| RF-15 | Venta por número de serie | HU-23 | Unidad serializada, Línea de venta | [Vender una unidad serializada disponible](../features/importadora-click.feature); [Rechazar la segunda venta de una misma serie](../features/importadora-click.feature) |
| RF-16 | Descuento de existencias | HU-22 | Existencia, Venta, Sucursal | [Mantener existencias separadas por sucursal](../features/importadora-click.feature); [Rechazar una consulta con sucursal inexistente](../features/importadora-click.feature) |
| RF-16 | Descuento de existencias | HU-11 | Existencia, Venta, Sucursal | [Registrar una venta de dos productos](../features/ventas.feature); [Rechazar productos repetidos en una venta](../features/ventas.feature) |
| RF-16 | Descuento de existencias | HU-12 | Existencia, Venta, Sucursal | [Vender exactamente las existencias disponibles](../features/ventas.feature); [Rechazar la venta completa si una línea supera el stock](../features/ventas.feature) |
| RF-16 | Descuento de existencias | HU-23 | Existencia, Venta, Sucursal | [Vender una unidad serializada disponible](../features/importadora-click.feature); [Rechazar la segunda venta de una misma serie](../features/importadora-click.feature) |
| RF-17 | Generación de recibo | HU-24 | Recibo, Venta | [Emitir un recibo con serie y total histórico](../features/importadora-click.feature); [Impedir el recibo de una venta inexistente](../features/importadora-click.feature) |
| RF-18 | Emisión de factura | HU-25 | Factura, Venta, Cliente | [Mantener pendiente la factura sin confirmación fiscal](../features/importadora-click.feature); [Impedir la factura de una venta inexistente](../features/importadora-click.feature) |
| RF-19 | Historial de ventas | HU-13 | Venta, Sucursal | [Consultar el precio histórico de una venta](../features/ventas.feature); [Consultar el detalle de una venta inexistente](../features/ventas.feature) |
| RF-20 | Consulta del detalle de una venta | HU-13 | Venta, Línea de venta, Unidad serializada | [Consultar el precio histórico de una venta](../features/ventas.feature); [Consultar el detalle de una venta inexistente](../features/ventas.feature) |
| RF-20 | Consulta del detalle de una venta | HU-23 | Venta, Línea de venta, Unidad serializada | [Vender una unidad serializada disponible](../features/importadora-click.feature); [Rechazar la segunda venta de una misma serie](../features/importadora-click.feature) |
| RF-21 | Reportes | HU-26 | Sucursal, Venta, Entrada | [Resumir ingresos y ventas de Sur](../features/importadora-click.feature); [Rechazar un período con fechas invertidas](../features/importadora-click.feature) |

Las etiquetas de cada escenario vinculan su historia y los requisitos que comprueba.

## Requisitos no funcionales cubiertos por BDD

| Requisito | Historias | Escenarios representativos |
| --- | --- | --- |
| RNF-01 | HU-01, HU-02, HU-03 | [Inicio de sesión válido](../features/acceso.feature); [Consultar productos con permiso](../features/acceso.feature); [Cerrar una sesión activa](../features/acceso.feature) |
| RNF-02 | HU-02, HU-16, HU-27 | [Consultar productos con permiso](../features/acceso.feature); [Crear un usuario con rol asignado](../features/acceso.feature); [Permitir al vendedor consultar sus operaciones](../features/acceso.feature) |
| RNF-04 | HU-11, HU-12, HU-23 | [Registrar una venta de dos productos](../features/ventas.feature); [Vender exactamente las existencias disponibles](../features/ventas.feature); [Vender una unidad serializada disponible](../features/importadora-click.feature) |
| RNF-05 | HU-11, HU-12, HU-22 | [Registrar una venta de dos productos](../features/ventas.feature); [Vender exactamente las existencias disponibles](../features/ventas.feature); [Mantener existencias separadas por sucursal](../features/importadora-click.feature) |
| RNF-06 | HU-20, HU-23 | [Recibir dos portátiles con sus series](../features/importadora-click.feature); [Vender una unidad serializada disponible](../features/importadora-click.feature) |
| RNF-07 | HU-07, HU-09, HU-10 | [Aceptar un SKU diferente con el mismo prefijo](../features/productos.feature); [Registrar una reposición con nota](../features/inventario.feature); [Aceptar una entrada de una sola unidad](../features/inventario.feature) |
| RNF-13 | HU-25 | [Mantener pendiente la factura sin confirmación fiscal](../features/importadora-click.feature) |

RNF-15 y RNF-16 requieren las mediciones de carga y disponibilidad definidas en el PRD.
