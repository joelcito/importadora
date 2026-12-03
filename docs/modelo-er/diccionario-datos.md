# Diccionario de datos

Motor PostgreSQL 17.7. Un guion en longitud indica que el tipo no declara un límite de caracteres.

## branch_stocks

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Identificador de la fila. |
| branch_id | bigint | - | No | FK a branches.id; UNIQUE junto con product_id. | Sucursal de la operación o existencia. |
| product_id | bigint | - | No | FK a products.id; UNIQUE junto con branch_id. | Producto asociado. |
| quantity | bigint | - | No | CHECK mayor o igual a cero. Predeterminado: '0'::bigint | Existencia del producto en la sucursal. |
| usuario_registro_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta que registró la fila. |
| usuario_modificador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta de la última modificación. |
| usuario_eliminador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta del último borrado lógico. |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación. |
| updated_at | timestamp without time zone | - | Sí | — | Fecha del último cambio. |

## branches

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Identificador de la fila. |
| code | character varying | 30 | No | UNIQUE. | Código operativo de la sucursal. |
| name | character varying | 160 | No | — | Nombre visible de la sucursal. |
| address | character varying | 255 | Sí | — | Dirección del establecimiento. |
| usuario_registro_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta que registró la fila. |
| usuario_modificador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta de la última modificación. |
| usuario_eliminador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta del último borrado lógico. |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación. |
| updated_at | timestamp without time zone | - | Sí | — | Fecha del último cambio. |
| deleted_at | timestamp without time zone | - | Sí | — | Fecha del archivo lógico. |

## cache

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| key | character varying | 255 | No | PK | Clave de la entrada |
| value | text | - | No | — | Valor serializado |
| expiration | bigint | - | No | — | Vencimiento Unix |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## cache_locks

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| key | character varying | 255 | No | PK | Clave del bloqueo |
| owner | character varying | 255 | No | — | Propietario |
| expiration | bigint | - | No | — | Vencimiento Unix |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## categories

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Identificador de la fila. |
| name | character varying | 160 | No | UNIQUE. | Nombre de la categoría. |
| description | character varying | 255 | Sí | — | Descripción comercial de la categoría. |
| usuario_registro_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta que registró la fila. |
| usuario_modificador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta de la última modificación. |
| usuario_eliminador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta del último borrado lógico. |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación. |
| updated_at | timestamp without time zone | - | Sí | — | Fecha del último cambio. |
| deleted_at | timestamp without time zone | - | Sí | — | Fecha del archivo lógico. |

## customers

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Identificador de la fila. |
| name | character varying | 160 | No | — | Nombre del cliente. |
| document | character varying | 40 | Sí | UNIQUE. | Identificador de la persona o empresa. |
| email | character varying | 255 | Sí | — | Correo de contacto. |
| phone | character varying | 40 | Sí | — | Teléfono de contacto. |
| usuario_registro_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta que registró la fila. |
| usuario_modificador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta de la última modificación. |
| usuario_eliminador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta del último borrado lógico. |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación. |
| updated_at | timestamp without time zone | - | Sí | — | Fecha del último cambio. |
| deleted_at | timestamp without time zone | - | Sí | — | Fecha del archivo lógico. |

## failed_jobs

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id interno |
| uuid | character varying | 255 | No | UNIQUE | Identificador UUID |
| connection | character varying | 255 | No | — | Conexión usada |
| queue | character varying | 255 | No | — | Cola |
| payload | text | - | No | — | Contenido serializado |
| exception | text | - | No | — | Excepción |
| failed_at | timestamp without time zone | - | No | Predeterminado: CURRENT_TIMESTAMP | Fecha del fallo |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## invoices

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Identificador de la fila. |
| sale_id | bigint | - | No | FK a sales.id y UNIQUE. | Venta asociada. |
| status | character varying | 20 | No | CHECK pending, processing, accepted o rejected. Predeterminado: 'pending'::character varying | Estado de la solicitud de facturación. |
| cuf | character varying | 128 | Sí | UNIQUE; requerido en estado aceptado. | Código Único de Factura recibido del servicio autorizado. |
| reception_code | character varying | 128 | Sí | Requerido en estado aceptado. | Código de recepción confirmado. |
| message | character varying | 500 | Sí | — | Resultado recibido o motivo de estado pendiente. |
| usuario_registro_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta que registró la fila. |
| usuario_modificador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta de la última modificación. |
| usuario_eliminador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta del último borrado lógico. |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación. |
| updated_at | timestamp without time zone | - | Sí | — | Fecha del último cambio. |

## job_batches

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
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## jobs

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id del trabajo |
| queue | character varying | 255 | No | — | Nombre de la cola |
| payload | text | - | No | — | Contenido serializado |
| attempts | smallint | - | No | — | Número de intentos |
| reserved_at | integer | - | Sí | — | Reserva Unix |
| available_at | integer | - | No | — | Disponibilidad Unix |
| created_at | integer | - | No | — | Creación Unix |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## migrations

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | integer | - | No | PK, autoincremento | Id de registro |
| migration | character varying | 255 | No | — | Nombre de migración |
| batch | integer | - | No | — | Número de lote |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## password_reset_tokens

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| email | character varying | 255 | No | PK | Correo asociado |
| token | character varying | 255 | No | — | Token de recuperación |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## products

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id del producto |
| sku | character varying | 40 | No | UNIQUE | Código SKU único |
| name | character varying | 160 | No | — | Nombre comercial |
| description | character varying | 500 | Sí | — | Descripción |
| price_cents | integer | - | No | CHECK 1 a 10.000.000 | Precio en centavos de BOB |
| minimum_stock | integer | - | No | CHECK 0 a 100.000. Predeterminado: 0 | Umbral de reposición |
| stock | bigint | - | No | CHECK ≥ 0. Predeterminado: '0'::bigint | Saldo consolidado de todas las sucursales. |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |
| deleted_at | timestamp without time zone | - | Sí | — | Fecha de archivo |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |
| category_id | bigint | - | Sí | FK a categories.id. | Categoría del producto. |
| requires_serial | boolean | - | No | — Predeterminado: false | Indica que se controla cada unidad por número de serie. |

## receipts

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Identificador de la fila. |
| sale_id | bigint | - | No | FK a sales.id y UNIQUE. | Venta asociada. |
| details | json | - | No | — | Datos comerciales e importes fijados al generar el recibo. |
| usuario_registro_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta que registró la fila. |
| usuario_modificador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta de la última modificación. |
| usuario_eliminador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta del último borrado lógico. |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación. |
| updated_at | timestamp without time zone | - | Sí | — | Fecha del último cambio. |

## roles

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id del rol |
| name | character varying | 255 | No | UNIQUE | Nombre único |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |
| deleted_at | timestamp without time zone | - | Sí | — | Fecha de archivo |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |
| permissions | json | - | Sí | Lista JSON de permisos admitidos por la API. | Permisos específicos del rol. |

## sale_lines

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id de la línea |
| sale_id | bigint | - | No | FK → sales.id; UNIQUE junto a product_id | Venta registrada |
| product_id | bigint | - | No | FK → products.id; UNIQUE junto a sale_id | Producto vendido |
| quantity | integer | - | No | CHECK 1 a 100.000 | Unidades descontadas |
| unit_price_cents | integer | - | No | CHECK 1 a 10.000.000 | Precio unitario histórico en centavos de BOB |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## sales

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id de la venta |
| user_id | bigint | - | No | FK → users.id | Cuenta responsable |
| customer | character varying | 160 | Sí | — | Nombre del cliente capturado para consulta histórica. |
| total_cents | bigint | - | No | CHECK > 0 | Importe total en centavos de BOB |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |
| branch_id | bigint | - | Sí | FK a branches.id. | Sucursal de la operación o existencia. |
| customer_id | bigint | - | Sí | FK a customers.id. | Cliente vinculado a la venta. |

## serial_units

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Identificador de la fila. |
| branch_id | bigint | - | No | FK a branches.id. | Sucursal de la operación o existencia. |
| product_id | bigint | - | No | FK a products.id. | Producto asociado. |
| stock_entry_id | bigint | - | No | FK a stock_entries.id. | Ingreso que dio de alta la unidad. |
| sale_line_id | bigint | - | Sí | FK a sale_lines.id. | Línea que vendió la unidad; NULL si está disponible. |
| serial | character varying | 120 | No | UNIQUE. Se normaliza a mayúsculas. | Identificador físico único de la unidad. |
| usuario_registro_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta que registró la fila. |
| usuario_modificador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta de la última modificación. |
| usuario_eliminador_id | bigint | - | Sí | FK a users.id; SET NULL en borrado físico. | Cuenta del último borrado lógico. |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación. |
| updated_at | timestamp without time zone | - | Sí | — | Fecha del último cambio. |

## sessions

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | character varying | 255 | No | PK | Id de sesión |
| user_id | bigint | - | Sí | — | Cuenta asociada sin FK |
| ip_address | character varying | 45 | Sí | — | IP del cliente |
| user_agent | text | - | Sí | — | Agente de usuario |
| payload | text | - | No | — | Datos serializados de sesión |
| last_activity | integer | - | No | — | Última actividad Unix |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## stock_entries

| Campo | Tipo | Longitud | Nulo | Restricciones y valor inicial | Descripción |
| --- | --- | --- | --- | --- | --- |
| id | bigint | - | No | PK, autoincremento | Id de la entrada |
| product_id | bigint | - | No | FK → products.id | Producto recibido |
| user_id | bigint | - | No | FK → users.id | Cuenta responsable |
| quantity | integer | - | No | CHECK 1 a 100.000 | Unidades recibidas |
| note | character varying | 255 | Sí | — | Observación |
| created_at | timestamp without time zone | - | Sí | — | Fecha de creación |
| updated_at | timestamp without time zone | - | Sí | — | Fecha de actualización |
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |
| branch_id | bigint | - | Sí | FK a branches.id. | Sucursal de la operación o existencia. |

## users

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
| usuario_registro_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario que creó el registro. |
| usuario_modificador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario de la última modificación registrada. |
| usuario_eliminador_id | bigint | - | Sí | FK → users.id; SET NULL en borrado físico | Usuario del último archivo lógico, cuando se aplica. |

## Reglas y normalización

- Una sucursal mantiene un saldo por producto. La clave alternativa compuesta evita duplicidades.
- Una unidad serial pertenece a un producto, una sucursal y una entrada. Una línea de venta puede tener varias unidades; una unidad asignada ya no está disponible.
- Cada venta tiene hasta un recibo y una solicitud de factura. La cabecera conserva importe y nombre del cliente para consultas históricas.
- El modelo separa catálogos y transacciones hasta la tercera forma normal. El saldo por sucursal, el saldo consolidado, el total de la venta y la copia del recibo son valores derivados o instantáneas deliberadas. Los cambios operativos se registran en transacciones.
- Los tres campos de auditoría de cada tabla apuntan opcionalmente a users.id. Laravel registra al usuario autenticado cuando existe un actor. El borrado lógico conserva las referencias.
- Los índices únicos apoyan SKU, código de sucursal, documento, serie y un documento por venta. Los índices compuestos soportan existencias por local, series disponibles, historial de entradas y ventas filtrado por sucursal.
- El diagrama presenta las 13 entidades operativas. El diccionario incluye además las ocho tablas internas del framework.
