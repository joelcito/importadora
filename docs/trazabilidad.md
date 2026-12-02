# Trazabilidad

| Requisito | Historia | Entidades involucradas | Escenario principal |
| --- | --- | --- | --- |
| RF-01 | HU-01 | Usuario, Rol | `acceso.feature` · «Inicio de sesión válido» |
| RF-02 | HU-02 | Usuario, Rol | `acceso.feature` · «Consulta sin sesión» |
| RF-03 | HU-03 | Usuario | `acceso.feature` · «Cerrar una sesión activa» |
| RF-04 | HU-04 | Producto | `productos.feature` · «Alta de un producto» |
| RF-05 | HU-05 | Producto | `productos.feature` · «Búsqueda por SKU o nombre» |
| RF-06 | HU-06 | Producto | `productos.feature` · «Editar los datos de un producto» |
| RF-07 | HU-07 | Producto | `productos.feature` · «SKU duplicado sin distinguir mayúsculas» |
| RF-08 | HU-08 | Producto | `productos.feature` · «Archivar y restaurar un producto sin stock» |
| RF-09 | HU-09 | Usuario, Producto, Entrada de stock | `inventario.feature` · «Registrar una entrada de unidades» |
| RF-10 | HU-10 | Producto, Entrada de stock | `inventario.feature` · «Rechazar cantidades inválidas» |
| RF-11 | HU-11 | Usuario, Producto, Venta, Línea de venta | `ventas.feature` · «Venta de dos productos» |
| RF-12 | HU-12 | Producto, Venta, Línea de venta | `ventas.feature` · «La falta de stock rechaza la venta completa» |
| RF-13 | HU-13 | Venta, Línea de venta, Producto | `ventas.feature` · «Consultar detalle con precio histórico» |
| RF-14 | HU-14 | Producto | `inventario.feature` · «Filtrar productos en el mínimo» |
| RF-15 | HU-15 | Producto, Entrada de stock, Venta, Línea de venta | `inventario.feature` · «Consultar entradas y salidas de un producto» |
| RF-16 | HU-16 | Usuario, Rol | `acceso.feature` · «Crear un rol y un usuario asociado» |

## Requisitos transversales

| Requisito | Evidencia o criterio pendiente |
| --- | --- |
| RNF-01 | `acceso.feature`, validación CSRF en cliente HTTP y hash del seeder de Laravel. |
| RNF-02 | Paginación de catálogo, ventas y detalle de existencias. La medición de p95 se define en el PRD. |
| RNF-03 | Inicio independiente en README y persistencia de operaciones en PostgreSQL. |
| RNF-04 | Etiquetas, retroalimentación y navegación en Quasar Admin. |
| RNF-05 | `inventario.feature`, `ventas.feature`, restricciones de `database/schema.sql` y bloqueo de filas en Laravel. |

Las tablas técnicas de Laravel soportan la autenticación (RF-01 a RF-03) y la operación del framework (RNF-03). El diccionario distingue esas tablas de las seis entidades del dominio.
