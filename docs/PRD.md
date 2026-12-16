# PRD · Importadora Click

**Proyecto.** Sistema web de gestión de ventas, inventario y facturación para Importadora Click.
**Referencia.** PRD original v0.3, octubre de 2026. Los requisitos funcionales se identifican como RF y los no funcionales como RNF.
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
| RF-01 | Autenticación | Una cuenta habilitada con credenciales válidas accede. Se verifica con la API de sesión. |
| RF-02 | Gestión de usuarios | Un administrador autorizado administra cuentas y sus roles. |
| RF-03 | Roles y permisos | El menú y la API aplican los permisos de la cuenta. |
| RF-04 | Gestión de sucursales | Un código de sucursal único queda disponible para operaciones. |
| RF-05 | Gestión de clientes | El cliente registrado puede asociarse a una venta. |
| RF-06 | Gestión de categorías | La categoría queda disponible al editar el producto. |
| RF-07 | Gestión de productos | Un SKU único permite consultar y administrar el producto. |
| RF-08 | Registro de unidades por serie | El ingreso serializado exige una serie única por unidad. |
| RF-09 | Disponibilidad por número de serie | La consulta muestra producto, local y disponibilidad de la serie. |
| RF-10 | Stock independiente por sucursal | Los productos muestran sus existencias en la sucursal elegida. |
| RF-11 | Ingreso de stock | La cantidad recibida se suma solamente al local seleccionado. |
| RF-12 | Movimientos de inventario | Cada entrada y salida conserva la operación relacionada y su responsable. |
| RF-13 | Registro de ventas | El vendedor registra uno o varios productos con el precio vigente. |
| RF-14 | Detalle de venta | Cada línea guarda producto, cantidad y precio histórico. |
| RF-15 | Venta por número de serie | El equipo se asocia con la línea de venta y deja de estar disponible. |
| RF-16 | Descuento de existencias | La venta válida descuenta solo la existencia del local elegido. |
| RF-17 | Generación de recibo | La venta cuenta con un recibo comercial persistente e imprimible. |
| RF-18 | Emisión de factura | Se guarda la solicitud y el resultado de la integración. La emisión real queda pendiente de homologación y configuración autorizada. |
| RF-19 | Historial de ventas | El usuario autorizado consulta ventas por sucursal. |
| RF-20 | Consulta del detalle de una venta | El detalle muestra importes históricos, cliente y series cuando corresponda. |
| RF-21 | Reportes | El reporte presenta ventas, importes y unidades recibidas por local y fechas. |

## Requisitos no funcionales

| ID | Criterio |
| --- | --- |
| RNF-01 | Requerir sesión para las operaciones internas. |
| RNF-02 | Aplicar permisos en el servidor y en la navegación. |
| RNF-03 | Almacenar contraseñas con hash y usar protección CSRF en peticiones de escritura. |
| RNF-04 | Validar y registrar cada venta y el inventario en una transacción. |
| RNF-05 | Conciliar stock local y consolidado. |
| RNF-06 | Garantizar unicidad de series normalizadas. |
| RNF-07 | Validar requeridos, catálogos y restricciones numéricas. |
| RNF-08 | Mostrar mensajes de éxito, estado y errores. |
| RNF-09 | Usar API Laravel y frontend Quasar separados. |
| RNF-10 | Organizar modelos, servicios, controladores, migraciones y pruebas. |
| RNF-11 | Permitir operar desde un navegador. |
| RNF-12 | Usar HTTP en desarrollo y HTTPS en despliegue. |
| RNF-13 | Registrar la confirmación, rechazo o falta de respuesta del servicio fiscal. |
| RNF-14 | Verificar los flujos principales con pruebas funcionales. |
| RNF-15 | En un ambiente de aceptación con 10 vendedores simultáneos y 10 000 productos, al menos el 95 % de 200 ventas de hasta cinco líneas se confirma en ≤ 2 s desde la solicitud hasta la confirmación. Medir con una prueba de carga durante 15 minutos, sin incluir el trámite fiscal. |
| RNF-16 | Disponibilidad mensual ≥ 99,5 % entre las 08:00 y las 20:00, hora de Bolivia, de lunes a sábado. Medir cada minuto con una comprobación de acceso autenticado y consulta de inventario. Dividir los minutos disponibles entre los minutos del horario de servicio. |

## Supuestos y restricciones

- Cada operación afecta una sola sucursal. El comercio asigna permisos y mantiene el catálogo y los datos de sus clientes.
- Los equipos serializados ingresan con una serie legible, única en todo el comercio. Los precios se expresan en bolivianos y se almacenan en centavos.
- La operación interna requiere conexión al servidor. La facturación electrónica real depende de credenciales y homologación ante el servicio fiscal.
- Los valores de rendimiento y disponibilidad son objetivos de aceptación por medir en un entorno representativo.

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

| Riesgo | Probabilidad | Impacto | Mitigación |
| --- | --- | --- | --- |
| Ventas simultáneas sobre el mismo saldo | Media | Alto | Bloquear las existencias durante la transacción y validar el saldo antes de confirmar. |
| Duplicación de series entre sucursales | Media | Alto | Normalizar y validar antes de guardar, con restricción única en PostgreSQL. |
| Servicio fiscal indisponible o sin homologación | Alta | Alto | Conservar el estado pendiente y validar la integración con un proveedor simulado antes de homologar. |
| Pérdida de registros operativos | Baja | Alto | Definir respaldos y comprobar una restauración antes de producción. |

La [trazabilidad](trazabilidad.md) enlaza las historias con las pruebas. Los scripts SQL se verifican en PostgreSQL y el flujo fiscal en pruebas con un servicio simulado.

## Criterios técnicos de la entrega final

Las respuestas de API deben prohibir almacenamiento HTTP, incluso en fallos de sesión. Las revisiones deben identificar la versión evaluada y preservar la separación entre autor y aprobador. La [matriz de calidad](calidad/README.md) define el control de integración. La medición corta de ventas complementa RNF-15. Los cambios en privacidad y relaciones de Eloquent no alteran entidades ni cardinalidades.
