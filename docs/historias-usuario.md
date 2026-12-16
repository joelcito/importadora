# Historias de usuario

Los puntos (2, 3 y 5) estiman complejidad relativa. Must cubre la operación indispensable, Should agrega valor con una alternativa operativa y Could puede posponerse. Cada historia se puede preparar con datos propios.

## HU-01 · Acceso al panel

**Requisitos** RF-01 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero iniciar sesión con mi correo y contraseña, para operar el sistema con mi cuenta.

**Criterios de aceptación**

- Una cuenta administradora activa inicia sesión con las credenciales correctas.
- Una contraseña incorrecta impide el acceso.
- Una cuenta archivada queda excluida del acceso.

## HU-02 · Protección de operaciones

**Requisitos** RF-01 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero restringir las operaciones a cuentas autorizadas, para prevenir cambios no autorizados.

**Criterios de aceptación**

- Una cuenta autorizada puede consultar el catálogo.
- Una visita sin sesión debe identificarse.
- Una cuenta autenticada sin permiso recibe un rechazo.

## HU-03 · Cierre de sesión

**Requisitos** RF-01 · **Prioridad** Must · **Estimación** 2 puntos

Como administrador del comercio, quiero cerrar mi sesión, para evitar que otra persona use mi acceso.

**Criterios de aceptación**

- Una sesión activa se puede cerrar.
- La consulta protegida posterior exige autenticarse.
- El sistema impide usar el cierre como una operación autenticada cuando la sesión ya expiró.

## HU-04 · Alta de producto

**Requisitos** RF-07 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero registrar un producto con SKU, nombre, precio y mínimo, para tener una referencia única para operar el stock.

**Criterios de aceptación**

- Un SKU válido se guarda en mayúsculas.
- Un producto nuevo tiene cero existencias.
- Un precio cero impide el alta.

## HU-05 · Búsqueda de productos

**Requisitos** RF-07 · **Prioridad** Must · **Estimación** 2 puntos

Como administrador del comercio, quiero buscar un producto por SKU o nombre, para ubicarlo sin recorrer todo el catálogo.

**Criterios de aceptación**

- El filtro reconoce coincidencias parciales de SKU o nombre.
- Los productos archivados quedan fuera del listado activo.
- Una búsqueda sin coincidencias devuelve una lista vacía.

## HU-06 · Edición de producto

**Requisitos** RF-07 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero actualizar los datos comerciales de un producto, para mantener definido el precio y el umbral vigentes.

**Criterios de aceptación**

- El cambio de nombre y precio se conserva.
- Editar los datos comerciales mantiene el saldo.
- Un precio inválido se rechaza y conserva los datos anteriores.

## HU-07 · SKU único

**Requisitos** RF-07 · **Prioridad** Must · **Estimación** 2 puntos

Como administrador del comercio, quiero recibir un error al repetir un SKU, para evitar referencias ambiguas.

**Criterios de aceptación**

- Un SKU diferente se puede reservar aunque comparta el prefijo con otro.
- Las diferencias de mayúsculas no permiten duplicar el SKU.
- Archivar el producto no libera su SKU.

## HU-08 · Archivo y restauración

**Requisitos** RF-07 · **Prioridad** Could · **Estimación** 3 puntos

Como administrador del comercio, quiero archivar productos sin stock y restaurarlos, para retirar referencias que ya no uso y preservar su historial.

**Criterios de aceptación**

- Un producto sin stock se puede archivar y pasa al listado de archivados.
- La restauración lo devuelve al catálogo activo.
- Un producto con saldo positivo no se archiva.

## HU-09 · Entrada de stock

**Requisitos** RF-11 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero registrar el ingreso de unidades y una nota, para actualizar existencias con un registro auditable.

**Criterios de aceptación**

- Una entrada suma las unidades al saldo de la sucursal.
- El movimiento identifica fecha, producto y responsable.
- Una nota puede omitirse y una entrada de cero unidades se rechaza.

## HU-10 · Validación de entradas

**Requisitos** RF-11 · **Prioridad** Must · **Estimación** 2 puntos

Como administrador del comercio, quiero rechazar cantidades inválidas, para conservar un saldo consistente.

**Criterios de aceptación**

- Una entrada de una unidad es válida.
- Cero y cantidades negativas se rechazan.
- Las cantidades fraccionarias se rechazan sin modificar el saldo.

## HU-11 · Venta multiproducto

**Requisitos** RF-13, RF-14, RF-16 · **Prioridad** Must · **Estimación** 5 puntos

Como administrador del comercio, quiero registrar una venta con varios productos, para descontar unidades y obtener el total.

**Criterios de aceptación**

- Una venta con dos productos guarda dos líneas y descuenta cada cantidad.
- El total resulta de multiplicar cantidades por precios vigentes y sumar los subtotales.
- Repetir un producto en dos líneas rechaza la operación.

## HU-12 · Rechazo por falta de stock

**Requisitos** RF-13, RF-16 · **Prioridad** Must · **Estimación** 5 puntos

Como administrador del comercio, quiero recibir un rechazo si una línea supera las existencias, para evitar saldos negativos y ventas parciales.

**Criterios de aceptación**

- Se permite vender exactamente el saldo disponible y dejarlo en cero.
- Si una línea excede el saldo, se rechaza toda la venta.
- El rechazo conserva los saldos y no crea una venta parcial.

## HU-13 · Historial de ventas

**Requisitos** RF-14, RF-19, RF-20 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero consultar las ventas y el detalle guardado, para conocer qué se vendió y a qué precio.

**Criterios de aceptación**

- El listado contiene las ventas guardadas.
- El detalle conserva el precio anterior cuando cambia el catálogo.
- La consulta de una venta inexistente informa que no se encontró.

## HU-14 · Control de niveles

**Requisitos** RF-10 · **Prioridad** Could · **Estimación** 3 puntos

Como administrador del comercio, quiero filtrar los productos con stock bajo o agotado, para priorizar la reposición.

**Criterios de aceptación**

- El filtro de nivel bajo incluye un saldo igual al mínimo.
- El filtro de agotados devuelve solamente saldo cero.
- El saldo superior al mínimo queda fuera del filtro bajo.

## HU-15 · Movimientos por producto

**Requisitos** RF-12 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero consultar entradas y salidas por producto, para explicar el saldo de inventario.

**Criterios de aceptación**

- Una entrada aparece con la cantidad recibida.
- Una salida por venta aparece con la cantidad vendida y el saldo resultante.
- Un producto inexistente no presenta movimientos.

## HU-16 · Administración de acceso

**Requisitos** RF-02, RF-03 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador del comercio, quiero crear roles y usuarios vinculados, para mantener el catálogo de cuentas autorizado.

**Criterios de aceptación**

- Se puede crear un rol y asociarlo a una cuenta.
- La cuenta muestra el rol asignado.
- Se rechaza un correo que ya pertenece a otra cuenta.

## HU-17 · Crear un local

**Requisitos** RF-04 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador, quiero dar de alta una sucursal, para registrar operaciones en ella.

**Criterios de aceptación**

- Una sucursal nueva aparece en el catálogo con su código.
- El código debe ser único.
- Una sucursal sin nombre se rechaza.

## HU-18 · Asociar cliente a la venta

**Requisitos** RF-05, RF-13 · **Prioridad** Must · **Estimación** 3 puntos

Como vendedor, quiero registrar un cliente y asociarlo a una venta, para identificar al comprador.

**Criterios de aceptación**

- La venta puede vincularse con un cliente registrado.
- El detalle conserva el nombre del comprador asociado.
- Una referencia a un cliente inexistente impide registrar la venta.

## HU-19 · Clasificar productos

**Requisitos** RF-06, RF-07 · **Prioridad** Must · **Estimación** 2 puntos

Como administrador, quiero asignar una categoría al producto, para organizar el catálogo.

**Criterios de aceptación**

- Al crear un producto se puede elegir una categoría registrada.
- La consulta del producto muestra la categoría asignada.
- Se rechaza una categoría inexistente.

## HU-20 · Registrar series de recepción

**Requisitos** RF-08, RF-11 · **Prioridad** Must · **Estimación** 5 puntos

Como encargado de inventario, quiero ingresar una serie por unidad, para identificar físicamente los equipos.

**Criterios de aceptación**

- Una recepción de dos equipos requiere dos series distintas.
- Una serie repetida se rechaza incluso en otra sucursal.
- Si falta una serie, la recepción se rechaza y el saldo no cambia.

## HU-21 · Consultar disponibilidad

**Requisitos** RF-09 · **Prioridad** Must · **Estimación** 3 puntos

Como vendedor, quiero buscar una serie, para verificar si está disponible y en qué local.

**Criterios de aceptación**

- La consulta de una serie disponible identifica producto y sucursal.
- Una serie vendida queda fuera de los resultados disponibles.
- Una serie desconocida devuelve una lista vacía.

## HU-22 · Consultar stock por sucursal

**Requisitos** RF-10, RF-16 · **Prioridad** Must · **Estimación** 5 puntos

Como encargado de inventario, quiero ver el saldo de una sucursal, para controlar solamente sus existencias.

**Criterios de aceptación**

- Una entrada modifica solamente el saldo de su sucursal.
- Una venta descuenta solamente del local en que se registra.
- La consulta de un producto sin movimientos en el local devuelve saldo cero.

## HU-23 · Vender una unidad serializada

**Requisitos** RF-15, RF-16, RF-20 · **Prioridad** Must · **Estimación** 5 puntos

Como vendedor, quiero seleccionar una serie de la sucursal de venta, para que quede vinculada a la operación.

**Criterios de aceptación**

- Una unidad disponible queda vinculada a la línea de venta.
- Una serie vendida no se puede volver a vender.
- Una serie de otro local se rechaza y el saldo permanece igual.

## HU-24 · Emitir recibo comercial

**Requisitos** RF-17 · **Prioridad** Must · **Estimación** 3 puntos

Como vendedor, quiero imprimir el recibo de una venta, para entregar su constancia.

**Criterios de aceptación**

- El recibo de una venta existente conserva cantidades y total.
- Las series de las unidades vendidas figuran en el recibo.
- Una venta inexistente no puede tener recibo.

## HU-25 · Solicitar factura

**Requisitos** RF-18 · **Prioridad** Should · **Estimación** 5 puntos

Como vendedor autorizado, quiero solicitar la facturación y ver su estado, para conocer si la operación fue aceptada.

**Criterios de aceptación**

- Sin confirmación fiscal la factura queda pendiente y sin CUF.
- Una respuesta aceptada requiere CUF y código de recepción.
- Una venta inexistente no genera solicitud fiscal.

## HU-26 · Consultar reportes

**Requisitos** RF-21 · **Prioridad** Should · **Estimación** 3 puntos

Como administrador, quiero consultar entradas y ventas por sucursal y fechas, para resumir la operación.

**Criterios de aceptación**

- El reporte por sucursal muestra ventas, importe y unidades recibidas del local.
- El filtro de fechas restringe el período consultado.
- Una sucursal sin movimientos presenta totales en cero.

## HU-27 · Limitar operaciones por rol

**Requisitos** RF-03 · **Prioridad** Must · **Estimación** 3 puntos

Como administrador, quiero asignar permisos, para limitar las acciones de cada cuenta.

**Criterios de aceptación**

- Una cuenta con permiso de venta consulta el historial.
- La misma cuenta no puede administrar roles sin el permiso correspondiente.
- Una cuenta sin permiso de venta tampoco puede consultar el historial.

## Revisión INVEST

| Principio | Aplicación y comprobación |
| --- | --- |
| Independiente | Cada historia dispone de sus propias precondiciones. HU-23 prepara una recepción serializada en su escenario y puede probarse sin ejecutar antes HU-20. |
| Negociable | La historia describe el resultado esperado. HU-14 pide distinguir los niveles de inventario y permite acordar cómo presentar el filtro. |
| Valiosa | Cada historia identifica actor y beneficio. HU-12 evita saldos negativos y protege la integridad de la venta. |
| Estimable | Se asignan 2, 3 o 5 puntos según validaciones, entidades y complejidad. HU-05 tiene 2 puntos y HU-23 tiene 5 por actualizar venta, series y saldo. |
| Pequeña | Cada historia delimita una capacidad. La consulta de series (HU-21) y la venta serializada (HU-23) se especifican por separado. |
| Comprobable | Cada historia incluye criterios observables y escenarios trazables. HU-10 comprueba el límite inferior y el rechazo de cantidades inválidas mediante ejemplos. |

## Criterios transversales de la entrega final

HU-01 a HU-03 requieren Cache-Control con no-store en token y consulta de sesión incluso en respuesta 401. Se comprueban con ApiPrivacyTest. Para HU-11 y HU-12 se añade una prueba corta de confirmación de ventas que verifica el total en centavos. La aceptación de cada historia exige resultados asociados al commit y revisión independiente.
