# PRD · Importadora Click

**Proyecto.** Sistema web de gestión de ventas, inventario y facturación para Importadora Click.  
**Referencia.** PRD original v0.3, octubre de 2026. Se conservan los identificadores FR y BR del documento presentado.  
**Implementación.** Quasar Admin y Node.js para el frontend, Laravel 13 como API y PostgreSQL 17.7. Esta elección conserva la separación de proyectos solicitada para esta entrega. El PRD original describía Blade, Laravel 12 y MySQL.

## Problema y objetivos

La empresa comercializa computadoras, equipos y accesorios. Debe saber cuántas unidades hay en cada establecimiento y qué equipos identificados por serie se vendieron a un cliente. El sistema centraliza sucursales, clientes, catálogo y operaciones para reducir faltantes, duplicidad de series y saldos inconsistentes.

| Indicador | Meta de aceptación |
| --- | --- |
| Independencia de inventario | Una entrada o venta confirmada modifica solo el saldo de la sucursal elegida. |
| Integridad de venta | Cero registros parciales tras rechazar una línea por existencia o serie inválida. |
| Trazabilidad de equipos | Una unidad vendida tiene una línea de venta y se excluye de búsquedas disponibles. |
| Integridad fiscal | Una solicitud se marca aceptada solo con CUF y código de recepción confirmados por el servicio configurado. |

## Actores y alcance

- **Administrador** gestiona sucursales, catálogos, roles, usuarios y reportes.
- **Vendedor** consulta clientes y series, registra ventas y genera recibos o solicita facturación según sus permisos.
- **Encargado de inventario** registra entradas y consulta las existencias por sucursal.
- **Cliente** se registra y se vincula a ventas. Su interacción con el sistema es indirecta.
- **Impuestos Nacionales/SIAT** participa mediante el servicio fiscal autorizado cuando está configurado y validado.

Incluye los módulos del PRD presentado. Las entradas se registran directamente contra una sucursal. Compras, órdenes de compra, cuentas por pagar, comercio electrónico, aplicación móvil y operación para otras empresas quedan fuera del alcance.

## Requisitos funcionales

| ID | Funcionalidad | Criterio principal y verificación |
| --- | --- | --- |
| FR-001 | Autenticación | Una cuenta habilitada con credenciales válidas accede. Se verifica con la API de sesión. |
| FR-002 | Gestión de usuarios | Un administrador autorizado administra cuentas y sus roles. |
| FR-003 | Roles y permisos | El menú y la API aplican los permisos de la cuenta. |
| FR-004 | Gestión de sucursales | Un código de sucursal único queda disponible para operaciones. |
| FR-005 | Gestión de clientes | El cliente registrado puede asociarse a una venta. |
| FR-006 | Gestión de categorías | La categoría queda disponible al editar el producto. |
| FR-007 | Gestión de productos | Un SKU único permite consultar y administrar el producto. |
| FR-008 | Registro de unidades por serie | El ingreso serializado exige una serie única por unidad. |
| FR-009 | Disponibilidad por número de serie | La consulta muestra producto, local y disponibilidad de la serie. |
| FR-010 | Stock independiente por sucursal | Los productos muestran sus existencias en la sucursal elegida. |
| FR-011 | Ingreso de stock | La cantidad recibida se suma solamente al local seleccionado. |
| FR-012 | Movimientos de inventario | Cada entrada y salida conserva la operación relacionada y su responsable. |
| FR-013 | Registro de ventas | El vendedor registra uno o varios productos con el precio vigente. |
| FR-014 | Detalle de venta | Cada línea guarda producto, cantidad y precio histórico. |
| FR-015 | Venta por número de serie | El equipo se asocia con la línea de venta y deja de estar disponible. |
| FR-016 | Descuento de existencias | La venta válida descuenta solo la existencia del local elegido. |
| FR-017 | Generación de recibo | La venta cuenta con un recibo comercial persistente e imprimible. |
| FR-018 | Emisión de factura | Se guarda la solicitud y el resultado de la integración. La emisión real queda pendiente de homologación y configuración autorizada. |
| FR-019 | Historial de ventas | El usuario autorizado consulta ventas por sucursal. |
| FR-020 | Consulta del detalle de una venta | El detalle muestra importes históricos, cliente y series cuando corresponda. |
| FR-021 | Reportes | El reporte presenta ventas, importes y unidades recibidas por local y fechas. |

## Requisitos no funcionales del PRD original

| ID | Criterio |
| --- | --- |
| NFR-001 | Requerir sesión para las operaciones internas. |
| NFR-002 | Aplicar permisos en el servidor y en la navegación. |
| NFR-003 | Almacenar contraseñas con hash y usar protección CSRF en peticiones de escritura. |
| NFR-004 | Validar y registrar cada venta y el inventario en una transacción. |
| NFR-005 | Conciliar stock local y consolidado. |
| NFR-006 | Garantizar unicidad de series normalizadas. |
| NFR-007 | Validar requeridos, catálogos y restricciones numéricas. |
| NFR-008 | Mostrar mensajes de éxito, estado y errores. |
| NFR-009 | Usar API Laravel y frontend Quasar separados. |
| NFR-010 | Organizar modelos, servicios, controladores, migraciones y pruebas. |
| NFR-011 | Permitir operar desde un navegador. |
| NFR-012 | Usar HTTP en desarrollo y HTTPS en despliegue. |
| NFR-013 | Registrar la confirmación, rechazo o falta de respuesta del servicio fiscal. |
| NFR-014 | Verificar los flujos principales con pruebas funcionales. |

## Reglas de negocio

| ID | Regla |
| --- | --- |
| BR-001 | Solo acceden las cuentas autenticadas y con permisos. |
| BR-002 | Cada operación requiere el permiso correspondiente. |
| BR-003 | Los productos serializados requieren identificar las unidades individualmente. |
| BR-004 | Una unidad vendida no puede volver a venderse. |
| BR-005 | Cada sucursal mantiene existencias propias. |
| BR-006 | Toda entrada se vincula a una sucursal. |
| BR-007 | Una venta requiere existencia suficiente y series disponibles en su sucursal. |
| BR-008 | La confirmación de venta descuenta existencias del local. |
| BR-009 | El estado fiscal depende de la respuesta confirmada por el servicio autorizado. |
| BR-010 | El ingreso de stock se registra sin una compra a proveedor. |

## Riesgos y verificación

Los errores de concurrencia se controlan con bloqueos y transacciones. La duplicidad de serie tiene una restricción SQL y validación de entrada. Las facturas quedan pendientes si falta configuración o respuesta fiscal. La homologación requiere datos válidos del emisor y acceso a un servicio autorizado. La validación legal y la política de respaldos siguen sujetas a revisión del proyecto.

La [trazabilidad](trazabilidad.md) enlaza las historias con las pruebas. Los scripts SQL se verifican en PostgreSQL y el flujo fiscal en pruebas con un servicio simulado.
