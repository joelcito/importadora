# Historias de usuario

Los puntos (2, 3 y 5) estiman complejidad relativa. Todas son **Must** porque cubren la operación mínima o sus salvaguardas. El documento de evaluación deja el mínimo como ejemplo, por lo que esta entrega cubre 27 historias. Las historias se pueden validar por separado con datos propios. El orden de entrega sigue dependencias técnicas como autenticación y catálogo.

## HU-01 · Acceso al panel

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero iniciar sesión con mi correo y contraseña, para operar el sistema con mi cuenta.

**Criterio de aceptación.** Una cuenta administradora activa con credenciales válidas recibe una sesión autenticada. Una contraseña incorrecta recibe 422.

**Escenario principal** `acceso.feature` · «Inicio de sesión válido».

## HU-02 · Protección de operaciones

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero restringir la API a cuentas administradoras, para prevenir cambios no autorizados.

**Criterio de aceptación.** Sin sesión, la consulta protegida recibe 401. Una cuenta autenticada sin el permiso correspondiente recibe 403 en la API.

**Escenario principal** `acceso.feature` · «Consulta sin sesión».

## HU-03 · Cierre de sesión

**Prioridad** Must · **Estimación** 2 puntos

Como administrador del comercio, quiero cerrar mi sesión, para evitar que otra persona use mi acceso.

**Criterio de aceptación.** Al cerrar sesión, la API devuelve 204 y la siguiente consulta protegida devuelve 401.

**Escenario principal** `acceso.feature` · «Cerrar una sesión activa».

## HU-04 · Alta de producto

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero registrar un producto con SKU, nombre, precio y mínimo, para tener una referencia única para operar el stock.

**Criterio de aceptación.** El alta válida devuelve 201, registra el precio en centavos y crea el producto con existencias en cero.

**Escenario principal** `productos.feature` · «Alta de un producto».

## HU-05 · Búsqueda de productos

**Prioridad** Must · **Estimación** 2 puntos

Como administrador del comercio, quiero buscar un producto por SKU o nombre, para ubicarlo sin recorrer todo el catálogo.

**Criterio de aceptación.** El filtro devuelve las coincidencias de productos activos y omite los archivados.

**Escenario principal** `productos.feature` · «Búsqueda por SKU o nombre».

## HU-06 · Edición de producto

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero actualizar los datos comerciales de un producto, para mantener definido el precio y el umbral vigentes.

**Criterio de aceptación.** Una edición válida actualiza los campos autorizados y conserva el stock registrado.

**Escenario principal** `productos.feature` · «Editar los datos de un producto».

## HU-07 · SKU único

**Prioridad** Must · **Estimación** 2 puntos

Como administrador del comercio, quiero recibir un error al repetir un SKU, para evitar referencias ambiguas.

**Criterio de aceptación.** La API normaliza el SKU a mayúsculas, rechaza duplicados con 422 y conserva la reserva del SKU archivado.

**Escenario principal** `productos.feature` · «SKU duplicado sin distinguir mayúsculas».

## HU-08 · Archivo y restauración

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero archivar productos sin stock y restaurarlos, para retirar referencias que ya no uso y preservar su historial.

**Criterio de aceptación.** Un producto con stock cero puede archivarse y restaurarse. Con existencias, el archivo devuelve 422.

**Escenario principal** `productos.feature` · «Archivar y restaurar un producto sin stock».

## HU-09 · Entrada de stock

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero registrar el ingreso de unidades y una nota, para actualizar existencias con un registro auditable.

**Criterio de aceptación.** Una entrada válida suma la cantidad, guarda el producto, fecha, usuario y nota opcional.

**Escenario principal** `inventario.feature` · «Registrar una entrada de unidades».

## HU-10 · Validación de entradas

**Prioridad** Must · **Estimación** 2 puntos

Como administrador del comercio, quiero rechazar cantidades inválidas, para conservar un saldo consistente.

**Criterio de aceptación.** Cero, negativos y cantidades no enteras devuelven 422 y no cambian el stock.

**Escenario principal** `inventario.feature` · «Rechazar cantidades inválidas».

## HU-11 · Venta multiproducto

**Prioridad** Must · **Estimación** 5 puntos

Como administrador del comercio, quiero registrar una venta con varios productos, para descontar unidades y obtener el total.

**Criterio de aceptación.** La venta devuelve 201, usa el precio vigente del catálogo, guarda las líneas y descuenta las cantidades.

**Escenario principal** `ventas.feature` · «Venta de dos productos».

## HU-12 · Rechazo por falta de stock

**Prioridad** Must · **Estimación** 5 puntos

Como administrador del comercio, quiero recibir un rechazo si una línea supera las existencias, para evitar saldos negativos y ventas parciales.

**Criterio de aceptación.** Si una línea no tiene stock suficiente, se devuelve 422, no se crea venta ni se modifica ningún saldo.

**Escenario principal** `ventas.feature` · «La falta de stock rechaza la venta completa».

## HU-13 · Historial de ventas

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero consultar las ventas y el detalle guardado, para conocer qué se vendió y a qué precio.

**Criterio de aceptación.** El listado permite consultar una venta y su detalle conserva el precio al momento de vender, incluso si cambia el catálogo.

**Escenario principal** `ventas.feature` · «Consultar detalle con precio histórico».

## HU-14 · Control de niveles

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero filtrar los productos con stock bajo o agotado, para priorizar la reposición.

**Criterio de aceptación.** El filtro de nivel bajo incluye existencias menores o iguales al mínimo. El filtro agotado muestra stock cero.

**Escenario principal** `inventario.feature` · «Filtrar productos en el mínimo».

## HU-15 · Movimientos por producto

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero consultar entradas y salidas por producto, para explicar el saldo de inventario.

**Criterio de aceptación.** El detalle devuelve el saldo actual y las cantidades registradas de entradas y salidas.

**Escenario principal** `inventario.feature` · «Consultar entradas y salidas de un producto».

## HU-16 · Administración de acceso

**Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero crear roles y usuarios vinculados, para mantener el catálogo de cuentas autorizado.

**Criterio de aceptación.** Una persona administradora puede crear un rol y asignarlo a un usuario. Los roles con permisos explícitos acceden a sus módulos; un rol sin permisos recibe rechazo de acceso.

**Escenario principal** `acceso.feature` · «Crear un rol y un usuario asociado».

## HU-17 · Crear un local

**Requisito original** FR-004 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador, quiero dar de alta una sucursal, para registrar operaciones en ella.

**Criterio de aceptación.** La sucursal activa aparece en el selector. El código es único.

## HU-18 · Asociar cliente a la venta

**Requisito original** FR-005 · **Prioridad** Must · **Estimación** 3 puntos

Como vendedor, quiero registrar un cliente y asociarlo a una venta, para identificar al comprador.

**Criterio de aceptación.** El detalle conserva la identidad y el nombre del cliente.

## HU-19 · Clasificar productos

**Requisito original** FR-006 · **Prioridad** Must · **Estimación** 2 puntos

Como administrador, quiero asignar una categoría al producto, para organizar el catálogo.

**Criterio de aceptación.** La consulta del producto muestra su categoría.

## HU-20 · Registrar series de recepción

**Requisito original** FR-008 · **Prioridad** Must · **Estimación** 5 puntos

Como encargado de inventario, quiero ingresar una serie por unidad, para identificar físicamente los equipos.

**Criterio de aceptación.** La recepción rechaza una serie repetida incluso en otra sucursal.

## HU-21 · Consultar disponibilidad

**Requisito original** FR-009 · **Prioridad** Must · **Estimación** 3 puntos

Como vendedor, quiero buscar una serie, para verificar si está disponible y en qué local.

**Criterio de aceptación.** El resultado identifica el producto, la sucursal y el estado.

## HU-22 · Consultar stock por sucursal

**Requisito original** FR-010 · **Prioridad** Must · **Estimación** 5 puntos

Como encargado de inventario, quiero ver el saldo de una sucursal, para controlar solamente sus existencias.

**Criterio de aceptación.** Una entrada o venta en un local no cambia el saldo de otro.

## HU-23 · Vender una unidad serializada

**Requisito original** FR-015 · **Prioridad** Must · **Estimación** 5 puntos

Como vendedor, quiero seleccionar una serie de la sucursal de venta, para que quede vinculada a la operación.

**Criterio de aceptación.** Se rechaza una serie ajena o vendida y se preserva el stock.

## HU-24 · Emitir recibo comercial

**Requisito original** FR-017 · **Prioridad** Must · **Estimación** 3 puntos

Como vendedor, quiero imprimir el recibo de una venta, para entregar su constancia.

**Criterio de aceptación.** El recibo persistido mantiene total, cantidades y series.

## HU-25 · Solicitar factura

**Requisito original** FR-018 · **Prioridad** Must · **Estimación** 5 puntos

Como vendedor autorizado, quiero solicitar la facturación y ver su estado, para conocer si la operación fue aceptada.

**Criterio de aceptación.** Sin confirmación permanece pendiente. Una aceptación requiere CUF y código de recepción; la prueba simula el proveedor fiscal.

## HU-26 · Consultar reportes

**Requisito original** FR-021 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador, quiero consultar entradas y ventas por sucursal y fechas, para resumir la operación.

**Criterio de aceptación.** Los conteos, cantidades e importes corresponden al filtro.

## HU-27 · Limitar operaciones por rol

**Requisito original** FR-003 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador, quiero asignar permisos, para limitar las acciones de cada cuenta.

**Criterio de aceptación.** El vendedor puede vender y recibe 403 en un módulo administrativo sin autorización.
