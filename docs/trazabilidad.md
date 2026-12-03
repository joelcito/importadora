# Trazabilidad con el PRD presentado

| Requisito original | Funcionalidad | Historias | Entidades | Verificación |
| --- | --- | --- | --- | --- |
| FR-001 | Autenticación | HU-01, HU-02, HU-03 | Usuario, Rol | acceso.feature |
| FR-002 | Gestión de usuarios | HU-16 | Usuario, Rol | acceso.feature |
| FR-003 | Roles y permisos | HU-16, HU-27 | Usuario, Rol | ImportadoraClickTest |
| FR-004 | Gestión de sucursales | HU-17 | Sucursal | importadora-click.feature |
| FR-005 | Gestión de clientes | HU-18 | Cliente, Venta | importadora-click.feature |
| FR-006 | Gestión de categorías | HU-19 | Categoría, Producto | importadora-click.feature |
| FR-007 | Gestión de productos | HU-04, HU-05, HU-06, HU-07, HU-08, HU-19 | Producto, Categoría | productos.feature |
| FR-008 | Registro de unidades por serie | HU-20 | Unidad serializada, Entrada, Producto | importadora-click.feature |
| FR-009 | Disponibilidad por número de serie | HU-21 | Unidad serializada, Sucursal | importadora-click.feature |
| FR-010 | Stock independiente por sucursal | HU-22 | Existencia, Sucursal, Producto | importadora-click.feature |
| FR-011 | Ingreso de stock | HU-09, HU-10, HU-20 | Entrada, Existencia, Sucursal | inventario.feature; importadora-click.feature |
| FR-012 | Movimientos de inventario | HU-15 | Entrada, Venta, Línea de venta | inventario.feature |
| FR-013 | Registro de ventas | HU-11, HU-12, HU-18 | Venta, Cliente, Sucursal | ventas.feature |
| FR-014 | Detalle de venta | HU-11, HU-13 | Venta, Línea de venta | ventas.feature |
| FR-015 | Venta por número de serie | HU-23 | Unidad serializada, Línea de venta | importadora-click.feature |
| FR-016 | Descuento de existencias | HU-11, HU-12, HU-22, HU-23 | Existencia, Venta, Sucursal | ventas.feature; importadora-click.feature |
| FR-017 | Generación de recibo | HU-24 | Recibo, Venta | importadora-click.feature |
| FR-018 | Emisión de factura | HU-25 | Factura, Venta, Cliente | importadora-click.feature; ImportadoraClickTest |
| FR-019 | Historial de ventas | HU-13 | Venta, Sucursal | ventas.feature |
| FR-020 | Consulta del detalle de una venta | HU-13, HU-23 | Venta, Línea de venta, Unidad serializada | ventas.feature; importadora-click.feature |
| FR-021 | Reportes | HU-26 | Sucursal, Venta, Entrada | importadora-click.feature |

Los escenarios en `features/` identifican sus historias mediante etiquetas `@HU-xx`. La prueba de facturación simula al servicio autorizado y verifica una transición a aceptada con CUF y código de recepción. La emisión real queda pendiente de homologación y configuración.
