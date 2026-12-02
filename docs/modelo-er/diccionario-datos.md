# Diccionario de datos

Motor PostgreSQL 17.7. Se indica la longitud declarada de VARCHAR. El guion señala que el tipo no declara longitud.

## cache

Caché de Laravel.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| key | character varying | 255 | No | PK | Clave de la entrada |
| value | text | - | No | — | Valor serializado |
| expiration | bigint | - | No | — | Vencimiento Unix |

## cache_locks

Bloqueos de caché de Laravel.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| key | character varying | 255 | No | PK | Clave del bloqueo |
| owner | character varying | 255 | No | — | Propietario |
| expiration | bigint | - | No | — | Vencimiento Unix |

## failed_jobs

Historial de trabajos fallidos.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id interno |
| uuid | character varying | 255 | No | UNIQUE | Identificador UUID |
| connection | character varying | 255 | No | — | Conexión usada |
| queue | character varying | 255 | No | — | Cola |
| payload | text | - | No | — | Contenido serializado |
| exception | text | - | No | — | Excepción |
| failed_at | timestamp without time zone | - | No | Predeterminado: CURRENT_TIMESTAMP | Fecha del fallo |

## job_batches

Lotes de trabajos de Laravel.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | character varying | 255 | No | PK | Id del lote |
| name | character varying | 255 | No | — | Nombre |
| total_jobs | integer | - | No | — | Total de trabajos |
| pending_jobs | integer | - | No | — | Trabajos pendientes |
| failed_jobs | integer | - | No | — | Trabajos fallidos |
| failed_job_ids | text | - | No | — | Ids fallidos serializados |
| options | text | - | Sí | — | Opciones serializadas |
| cancelled_at | integer | - | Sí | — | Cancelación Unix |
| created_at | integer | - | No | — | Creación Unix |
| finished_at | integer | - | Sí | — | Finalización Unix |

## jobs

Cola de trabajos de Laravel.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id del trabajo |
| queue | character varying | 255 | No | — | Nombre de la cola |
| payload | text | - | No | — | Contenido serializado |
| attempts | smallint | - | No | — | Número de intentos |
| reserved_at | integer | - | Sí | — | Reserva Unix |
| available_at | integer | - | No | — | Disponibilidad Unix |
| created_at | integer | - | No | — | Creación Unix |

## migrations

Versionado del esquema.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | integer | - | No | PK, autoincremento | Id de registro |
| migration | character varying | 255 | No | — | Nombre de migración |
| batch | integer | - | No | — | Número de lote |

## password_reset_tokens

Tabla técnica de recuperación de credenciales.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| email | character varying | 255 | No | PK | Correo asociado |
| token | character varying | 255 | No | — | Token de recuperación |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |

## products

Catálogo y saldo actual.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id del producto |
| sku | character varying | 40 | No | UNIQUE | Código SKU único |
| name | character varying | 160 | No | — | Nombre comercial |
| description | character varying | 500 | Sí | — | Descripción |
| price_cents | integer | - | No | CHECK 1 a 10.000.000 | Precio en centavos de BOB |
| minimum_stock | integer | - | No | CHECK 0 a 100.000. Predeterminado: 0 | Umbral de reposición |
| stock | bigint | - | No | CHECK ≥ 0. Predeterminado: '0'::bigint | Saldo operativo de unidades |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |
| deleted_at | timestamp without time zone | - | Sí | — | Fecha de archivo |

## roles

Rol de acceso.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id del rol |
| name | character varying | 255 | No | UNIQUE | Nombre único |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |
| deleted_at | timestamp without time zone | - | Sí | — | Fecha de archivo |

## sale_lines

Detalle histórico de productos vendidos.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id de la línea |
| sale_id | bigint | - | No | FK → sales.id; UNIQUE junto a product_id | Venta registrada |
| product_id | bigint | - | No | FK → products.id; UNIQUE junto a sale_id | Producto vendido |
| quantity | integer | - | No | CHECK 1 a 100.000 | Unidades descontadas |
| unit_price_cents | integer | - | No | CHECK 1 a 10.000.000 | Precio unitario histórico en centavos de BOB |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |

## sales

Cabecera de la venta interna.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id de la venta |
| user_id | bigint | - | No | FK → users.id | Cuenta responsable |
| customer | character varying | 160 | Sí | — | Nombre del cliente |
| total_cents | bigint | - | No | CHECK > 0 | Importe total en centavos de BOB |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |

## sessions

Sesiones de Laravel.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | character varying | 255 | No | PK | Id de sesión |
| user_id | bigint | - | Sí | — | Cuenta asociada sin FK |
| ip_address | character varying | 45 | Sí | — | IP del cliente |
| user_agent | text | - | Sí | — | Agente de usuario |
| payload | text | - | No | — | Datos serializados de sesión |
| last_activity | integer | - | No | — | Última actividad Unix |

## stock_entries

Recepciones de mercadería.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id de la entrada |
| product_id | bigint | - | No | FK → products.id | Producto recibido |
| user_id | bigint | - | No | FK → users.id | Cuenta responsable |
| quantity | integer | - | No | CHECK 1 a 100.000 | Unidades recibidas |
| note | character varying | 255 | Sí | — | Observación |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |

## users

Cuenta de acceso.

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id de la cuenta |
| name | character varying | 255 | No | — | Nombre visible |
| email | character varying | 255 | No | UNIQUE | Correo único |
| email_verified_at | timestamp without time zone | - | Sí | — | Fecha de verificación de correo |
| password | character varying | 255 | No | — | Hash de contraseña |
| remember_token | character varying | 100 | Sí | — | Token persistente |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |
| role_id | bigint | - | Sí | FK → roles.id | Rol de la cuenta |
| deleted_at | timestamp without time zone | - | Sí | — | Fecha de archivo |

## Cardinalidades

- Un rol admite cero o muchas cuentas. Cada cuenta tiene de cero a un rol.
- Una cuenta puede registrar múltiples entradas y ventas. Cada entrada y venta pertenece a una cuenta.
- Cada producto puede recibir cero o muchas entradas y aparecer en cero o muchas líneas de venta.
- La API requiere al menos una línea por venta. Cada línea apunta a una venta y un producto. La pareja venta/producto es única.
- Todas las FK del dominio restringen el borrado físico de su referencia. El archivo lógico conserva el historial.

## Normalización

El modelo conserva valores atómicos (1FN). El detalle de venta separa la cabecera de los productos y los datos de cada línea dependen de la clave completa de negocio, venta y producto (2FN). Los atributos de identidad, rol, producto y transacción están en sus respectivas tablas (3FN). El precio vigente del catálogo y el precio histórico son hechos distintos.

Se guardan dos resultados derivados: `products.stock` para consultar y bloquear el saldo, y `sales.total_cents` para consultar el importe histórico. Laravel los mantiene en las mismas transacciones de las entradas y ventas. El saldo se reconcilia con entradas menos líneas vendidas y el total con cantidad por precio histórico. La validación de venta y el CHECK de PostgreSQL protegen el stock negativo.

El diagrama Crow’s Foot muestra las seis entidades del dominio. Este diccionario incluye también las tablas técnicas para sesiones, caché, cola, recuperación y migraciones.

## Índices

| Tabla | Índice | Justificación |
| --- | --- | --- |
| Todas | Claves primarias | Identidad y búsquedas por identificador. |
| roles, users, products, failed_jobs | Nombre, correo, SKU y UUID únicos respectivamente | Previenen duplicados y aceleran las validaciones. |
| users | role_id | Búsqueda de cuentas asociadas con un rol. |
| stock_entries, sale_lines | product_id, id | Historial de movimientos filtrado por producto y ordenado por identificador. |
| sale_lines | sale_id, product_id único | Recupera los detalles y evita repetir un producto en una venta. |
| sessions | user_id y last_activity | Localización de sesiones y limpieza por antigüedad. |
| jobs | queue | Selección de trabajos por cola. |
