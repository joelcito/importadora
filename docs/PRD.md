# PRD de Importadora

## Problema y objetivo

Un comercio de equipos y accesorios requiere saber qué productos tiene y cómo cambian sus existencias al recibir mercadería o vender. Actualmente esos movimientos pueden registrarse por separado, lo que dificulta detectar faltantes y conciliar el saldo. Importadora reúne catálogo, entradas, ventas e inventario en un panel.

## Objetivos e indicadores

| Objetivo | Indicador y meta |
| --- | --- |
| Conciliar el stock | El 100 % de los productos de la prueba cumple saldo = entradas − salidas. |
| Evitar sobreventa | El 100 % de las solicitudes de venta con stock insuficiente se rechaza sin modificación parcial. |
| Rastrear movimientos | El 100 % de las entradas y ventas guarda fecha y usuario responsable. |
| Facilitar el uso | Completar el alta, la entrada y la venta desde el panel en 3 minutos durante la demostración. |

Estas cifras son metas y criterios de prueba. El tiempo de operación requiere medición con la persona usuaria.

## Actores

| Actor | Necesidad |
| --- | --- |
| Persona administradora del comercio | Acceder al panel, gestionar productos, ingresar stock, vender y revisar movimientos. |
| Usuario registrado con otro rol | Contar con una identidad registrada. La primera versión reserva las operaciones a la administración. |

## Alcance

Incluye un catálogo con SKU único, existencias por producto en un almacén, entradas manuales, ventas internas en bolivianos, alertas visuales de reposición, historial de movimientos y el módulo preexistente de cuentas y roles. Quedan fuera facturación fiscal, SIAT, compras y proveedores, sucursales, lotes y números de serie, cobros en línea, devoluciones, anulaciones y ajustes directos de saldo.

## Requisitos funcionales

| ID | Requisito |
| --- | --- |
| RF-01 | **Acceso al panel.** Una cuenta administradora activa con credenciales válidas recibe una sesión autenticada. Una contraseña incorrecta recibe 422. |
| RF-02 | **Protección de operaciones.** Sin sesión, la consulta protegida recibe 401. Una cuenta sin rol administrador recibe 403 en la API si ya tiene una sesión. |
| RF-03 | **Cierre de sesión.** Al cerrar sesión, la API devuelve 204 y la siguiente consulta protegida devuelve 401. |
| RF-04 | **Alta de producto.** El alta válida devuelve 201, registra el precio en centavos y crea el producto con existencias en cero. |
| RF-05 | **Búsqueda de productos.** El filtro devuelve las coincidencias de productos activos y omite los archivados. |
| RF-06 | **Edición de producto.** Una edición válida actualiza los campos autorizados y conserva el stock registrado. |
| RF-07 | **SKU único.** La API normaliza el SKU a mayúsculas, rechaza duplicados con 422 y conserva la reserva del SKU archivado. |
| RF-08 | **Archivo y restauración.** Un producto con stock cero puede archivarse y restaurarse. Con existencias, el archivo devuelve 422. |
| RF-09 | **Entrada de stock.** Una entrada válida suma la cantidad, guarda el producto, fecha, usuario y nota opcional. |
| RF-10 | **Validación de entradas.** Cero, negativos y cantidades no enteras devuelven 422 y no cambian el stock. |
| RF-11 | **Venta multiproducto.** La venta devuelve 201, usa el precio vigente del catálogo, guarda las líneas y descuenta las cantidades. |
| RF-12 | **Rechazo por falta de stock.** Si una línea no tiene stock suficiente, se devuelve 422, no se crea venta ni se modifica ningún saldo. |
| RF-13 | **Historial de ventas.** El listado permite consultar una venta y su detalle conserva el precio al momento de vender, incluso si cambia el catálogo. |
| RF-14 | **Control de niveles.** El filtro de nivel bajo incluye existencias menores o iguales al mínimo. El filtro agotado muestra stock cero. |
| RF-15 | **Movimientos por producto.** El detalle devuelve el saldo actual y las cantidades registradas de entradas y salidas. |
| RF-16 | **Administración de acceso.** Una persona administradora puede crear un rol y asignarlo a un usuario. Los roles distintos de Administrador carecen de acceso al panel. |

## Requisitos no funcionales

| ID | Categoría | Criterio verificable |
| --- | --- | --- |
| RNF-01 | Seguridad | Contraseñas con hash, cookies de sesión, CSRF para escrituras, límite de intentos de acceso y respuesta 401/403 para peticiones protegidas sin autorización. |
| RNF-02 | Rendimiento | Consultas principales paginadas en 20 filas y detalle de inventario en 10 por grupo. Meta de p95 menor a 1 segundo en una instalación local con 1.000 productos y 10 consultas concurrentes. |
| RNF-03 | Disponibilidad | Frontend y backend se levantan con procesos independientes. Tras un reinicio, las operaciones confirmadas siguen disponibles en PostgreSQL. |
| RNF-04 | Usabilidad | Interfaz en español, importes en BOB, formularios con feedback de validación y navegación en escritorio y móvil. |
| RNF-05 | Integridad | Entradas y ventas usan transacciones. El producto se bloquea durante el cambio de stock y el esquema impide saldos negativos. |

La meta de latencia y la accesibilidad visual requieren revisión adicional en el entorno de entrega.

## Supuestos y restricciones

- Un solo almacén, cantidades enteras y moneda BOB. El catálogo define el precio de venta vigente. El registro conserva ese precio como dato histórico.
- Cada entrada registra un producto. Una venta registra de 1 a 50 productos sin repetir SKU.
- Las operaciones de inventario quedan bajo el rol Administrador. El catálogo aplica borrado lógico y permite archivar solo un producto sin existencias.
- Quasar + Node.js, Laravel 13 con PHP 8.3 y PostgreSQL 17.7. El frontend consume `/api/v1` mediante el proxy de desarrollo.
- La entrega académica se prepara en disco. La publicación del repositorio corresponde al estudiante.

## Riesgos

| Riesgo | Control |
| --- | --- |
| Ventas concurrentes sobre las mismas existencias | Bloqueos por producto, orden de bloqueo por identificador y transacciones. |
| Reposición registrada por error | Validación de cantidades, historial y confirmación visual. Los ajustes contables quedan fuera de alcance. |
| Inconsistencia por escritura SQL ajena a la aplicación | Las escrituras operativas pasan por la API. SQL de ejemplo se verifica contra el saldo derivado. |
| Pérdida del servidor local | Usar copias de seguridad de PostgreSQL antes de una operación real. |
