# Arquitectura de Importadora Click

## C4 nivel 1 · contexto

~~~mermaid
flowchart LR
 A[Administrador] -->|Cuentas y roles| I[Importadora Click]
 V[Vendedor] -->|Ventas y recibos| I
 D[Almacén] -->|Entradas y series| I
 I -->|Solicitud fiscal opcional| G[Pasarela SIAT autorizada]
~~~

## C4 nivel 2 · contenedores

~~~mermaid
flowchart LR
 U[Personal] --> F[SPA Quasar y Vue 3 en navegador]
 F -->|JSON, cookie y CSRF| B[API Laravel 13 en PHP 8.3]
 B -->|PDO| P[(PostgreSQL 17)]
 B -->|HTTPS y token de servidor| S[Pasarela fiscal]
~~~

Apache sirve la SPA y la API en el mismo origen en Compose. El proxy de desarrollo de Quasar conserva ese contrato. El usuario nunca se conecta directamente al motor.

## C4 nivel 3 · ventas dentro de Laravel

~~~mermaid
flowchart TD
 R[web.php y permisos sell] --> V[StoreSaleRequest]
 V --> C[SaleController.store]
 C -->|Transacción| B[BranchInventory]
 C -->|Verificar disponibilidad| S[Product y SerialUnit]
 C -->|Cabecera y detalle| L[Sale y SaleLine]
 B --> P[(PostgreSQL)]
 S --> P
 L --> P
 D[SaleDocumentController] -->|Recibo o solicitud posterior| L
 D --> G[Pasarela fiscal]
~~~

Si una línea no dispone de saldo se revierte la operación completa. En PostgreSQL se bloquea la sucursal durante la transacción. SQLite sirve para pruebas funcionales y no reproduce ese bloqueo.

## Decisiones de arquitectura aceptadas en la implementación

| ADR | Contexto | Decisión | Alternativa considerada | Consecuencia |
|---|---|---|---|---|
| 01 Stack | El panel ya usa componentes reactivos | Quasar y API Laravel versionada | Blade integrado | Dos compilaciones y contrato [OpenAPI](openapi.yaml) compartido |
| 02 Autenticación | Usuarios internos con roles variables | Auth y gates del servidor | Permisos exclusivamente visuales | Cada ruta necesita autorización y pruebas de denegación |
| 03 Sesión | El navegador maneja datos personales | Cookie de sesión, token CSRF y no-store | JWT persistido en navegador | Renovar token y conservar mismo origen |
| 04 Persistencia | Dos vendedores pueden reclamar el mismo saldo | PostgreSQL y transacción con bloqueo por sucursal | Actualización eventual | Consistencia a cambio de contención por local |
| 05 Fiscal | Un tercero debe confirmar la factura | Solicitud idempotente y estado pendiente | Confirmar al emitir el recibo | Requiere conciliación si el tercero no responde |
| 06 Despliegue | Defender el proyecto en otra máquina | Compose, Apache y volumen PostgreSQL | Entorno manual Laragon | Requiere Docker y secretos al arranque, evita diferencias de proxy |

El contrato usa sintaxis JSON compatible con YAML 1.2. Se documentan rutas, autenticación, entradas principales y estados. Las respuestas con forma variable se dejan como objetos JSON. Ajustar el nombre de cookie si se cambia APP_NAME.
