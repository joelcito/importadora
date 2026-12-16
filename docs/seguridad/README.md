# Seguridad · evaluación del proyecto

## Flujo de datos y fronteras

~~~mermaid
flowchart LR
 subgraph Cliente no confiable
 N[Navegador Quasar]
 end
 subgraph Servidor de aplicación
 A[Sesión, CSRF y permisos] --> B[Validación y servicios]
 B --> L[(Logs restringidos)]
 end
 subgraph Red privada
 P[(PostgreSQL)]
 end
 subgraph Tercero fiscal
 G[Pasarela]
 end
 N -->|Credenciales, cookie y pedidos| A
 B -->|JSON privado| N
 B <-->|Consultas y transacciones| P
 B <-->|Token, datos fiscales y confirmación| G
~~~

HTTPS obligatorio fuera del entorno local. El límite de confianza de la pasarela exige comprobar la respuesta antes de acreditar una factura.

## STRIDE

Probabilidad e impacto de 1 a 3. Riesgo inicial igual al producto. Desde 6 requiere atención prioritaria. La estimación orienta la revisión y no equivale a una frecuencia observada.

| Clase y componente | Evento | P × I | Control y evidencia | Estado |
|---|---|---|---|---|
| S · login | Suplantación de vendedor | 2 × 3 = 6 | Auth, límite 10/min y error uniforme en SessionController | Mitigado parcialmente, sin MFA |
| T · venta | Alterar precio o cantidad | 3 × 3 = 9 | StoreSaleRequest y cálculo con price_cents del producto | Mitigado |
| R · movimientos | Negar una operación | 2 × 2 = 4 | RecordsAuditActors y ActorAuditTest | Parcial, falta almacenamiento inmutable |
| I · navegador | Conservar token tras cerrar sesión | 2 × 3 = 6 | PreventApiStorage y ApiPrivacyTest | Corregido para almacenamiento HTTP |
| D · ventas | Saturar locks de sucursal | 2 × 3 = 6 | Máximo 50 líneas, prueba ventas.py | Abierto para carga sostenida |
| E · administración | Vendedor modifica roles | 2 × 3 = 6 | can:manage-administration y escenario HU-27 | Mitigado |

## Lista de verificación seleccionada de [ASVS 5](https://owasp.org/www-project-application-security-verification-standard/) · nivel objetivo 1

Revisión de los controles siguientes, sin certificación. La falta de evidencia se trata como incumplimiento para esta entrega.

| Área y comprobación | Estado | Evidencia reproducible |
|---|---|---|
| V6 autenticación con mensaje uniforme | Cumple | SessionController.store, HU-01 |
| V6 límite de intentos | Cumple | routes/web.php, throttle del login |
| V7 renovar ID y cerrar sesión | Cumple | SessionController.store y destroy, HU-03 |
| V7 cookie Secure en todo despliegue | No cumple | config/session.php depende del entorno, Compose local HTTP |
| V8 autorización en servidor | Cumple | routes/web.php, AdministrationTest y HU-27 |
| V2 límites y lista de campos de venta | Cumple | StoreSaleRequest.rules |
| V1 consultas parametrizadas en ventas | Cumple | SaleController.index y store usan Eloquent |
| V11 hash de claves | Cumple | User.casts hashed |
| V12 TLS de extremo a extremo | No cumple | docker-compose.yml solo publica HTTP local |
| V13 secretos fuera del repositorio en todo el historial | Cumple | git log de .env vacío y Gitleaks sin coincidencias en siete commits |
| V14 evitar caché de datos sensibles | Cumple | ApiPrivacyTest, cabecera no-store |
| V16 errores sin depuración en contenedor | Cumple | APP_DEBUG deshabilitado en Compose |
| V16 registro central de accesos denegados | No cumple | bootstrap/app.php sin canal dedicado |
| V9 verificación de JWT propios | No aplica | Inicio de sesión por cookie sin JWT |

## [OWASP Top 10 de 2025](https://top10.owasp.org/2025/)

| Categoría | Mitigación y riesgo residual |
|---|---|
| A01 Acceso roto | Gates en API y HU-02/27. Revisar alcance por sucursal con el negocio |
| A02 Configuración | Debug desactivado en Compose, falta terminación TLS en producción |
| A03 Cadena de suministro | Archivos lock y auditorías de Composer y npm. Revisar también imágenes y acciones |
| A04 Criptografía | Hash de contraseña y APP_KEY externa. Pendiente verificar rotación |
| A05 Inyección | Validación de SKU, consultas Eloquent y listas de campos |
| A06 Diseño inseguro | Precio calculado en servidor y transacción de venta |
| A07 Autenticación | Límite de intentos, regeneración e invalidación de sesión |
| A08 Integridad | PR y control gate propuestos. Falta activar protección remota |
| A09 Registros y alertas | Auditoría de actores. Falta alerta por denegaciones repetidas |
| A10 Condiciones excepcionales | Rollback por stock insuficiente y factura pendiente sin confirmación |

## [Seguridad de IA generativa](https://genai.owasp.org/llm-top-10/)

- LLM01. Instrucciones directas que contradigan el rol y órdenes indirectas de commits, tickets o archivos se rechazan. Un humano selecciona el diff.
- LLM02. Usar copia limpia y datos sintéticos. Excluir secretos antes de enviar datos al modelo. El filtro del orquestador solo detecta algunos patrones a la salida.
- LLM05. Validar esquema de salida y contrastar afirmaciones con CI. Ningún informe se ejecuta como shell.
- LLM06. Sesiones de lectura, sin publicación ni merge. El supervisor aplica cambios de código en rama y documentación solo en docs. El aislamiento de lectura por sí solo permite ver archivos locales, por eso se requiere copia saneada.
- LLM09. Comprobar resultados con pruebas independientes y revisión humana del parche.

## Hallazgos reproducibles

1. [Prueba roja 5a136e2](https://github.com/joelcito/importadora/commit/5a136e2) y [corrección f441310](https://github.com/joelcito/importadora/commit/f441310). Antes faltaba no-store en el token y en el 401 de sesión. Esto permitía almacenamiento privado con revalidación. Después se prohíbe guardar la respuesta. Ejecutar php vendor/bin/phpunit --filter ApiPrivacyTest en cada revisión. No se observó una fuga de datos.
2. [Dependencias iniciales](https://github.com/joelcito/importadora/commit/f441310) y [actualización 8bada9d](https://github.com/joelcito/importadora/commit/8bada9d). Composer pasó de 32 avisos en ocho paquetes de producción a cero en el lock completo. Laravel pasó de 13.45 a 13.48. La versión local de Composer también indicó que requiere actualización administrativa.

Los enlaces de commits locales se activarán al publicar la rama. Se pueden consultar sin red con git show y su identificador.

## Análisis dinámico local del 16 de diciembre de 2026

ZAP 2.17.1 en modo pasivo solicitó solamente /up, /api/v1/csrf y /api/v1/session en la instancia temporal creada por tests/zap.py. Para reproducir, definir ZAP_JAR con la ruta absoluta al archivo de ZAP y ejecutar python tests/zap.py desde la raíz con Java 17. El proceso devuelve error ante cualquier alerta alta. No guardar respuestas crudas porque pueden contener cookies.

Se corrigió la lista de orígenes que admitía cualquier sitio. La aplicación usa mismo origen y el cliente de desarrollo cuenta con proxy. También se protegieron las respuestas con X-Frame-Options, nosniff y una política de contenido restrictiva para API y salud. ApiPrivacyTest comprueba que un origen externo no recibe autorización de lectura.

El aviso 20020 apareció con PHP 8.3.28 de Laragon y también al repetir con un binario temporal 8.3.37. Es una identificación por cabecera. No prueba explotación ni identifica por sí sola un CVE aplicable. Antes de liberar, contrastar la versión del entorno definitivo con los avisos de PHP y repetir ZAP. No se suprime el resultado. Quedan además observaciones sobre recursos externos de la página de salud, integridad, exposición de versión y cookie sin HttpOnly. Distinguir la cookie CSRF legible por el cliente de la cookie privada de sesión al revisar este último punto.
