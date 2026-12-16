# Modelo de calidad de Importadora Click

Se seleccionan características de [ISO/IEC 25010:2023](https://www.iso.org/standard/78176.html) según los riesgos de vender sin stock, perder una sesión y divulgar datos. Los límites son criterios del proyecto. La norma aporta el modelo de producto y no certifica estos resultados.

## Matriz de control de integración

| Característica | Métrica y alcance | Herramienta | Umbral | Resultado local |
|---|---|---|---|---|
| Adecuación funcional | Escenarios correctos sobre ejecutables | Behave | 100 %, sin omisiones | 58/58, 311 pasos |
| Fiabilidad | Pruebas correctas y conservación de saldo ante rechazo | PHPUnit y ventas.feature | 100 % | 13/13, 111 aserciones, BDD en verde |
| Mantenibilidad | Sentencias cubiertas en app | PHPUnit, Clover y Xdebug local o PCOV en CI | ≥ 70 % | 427/468 = 91,24 % |
| Mantenibilidad | Líneas duplicadas en app | jscpd 4.0.5 | ≤ 3 % | 3,34 % → 1,85 % |
| Seguridad | Avisos producción npm altos o críticos y avisos Composer lock | npm audit y composer audit | 0 | npm 0, Composer 32 → 0 |
| Seguridad | Secretos detectables en historial | Gitleaks 8.24.2 | 0 | 0 en 7 commits al primer escaneo |
| Seguridad | Hallazgos ERROR y alertas FAIL | Semgrep y ZAP baseline | 0 | Semgrep 0 en 52 archivos. ZAP 1 alta, 1 media, 3 bajas y 2 informativas. Bloqueado |
| Eficiencia de desempeño | p95 de POST sales, 40 ventas, 4 sesiones | tests/performance/ventas.py | < 500 ms y cero errores | 1084,31 ms sin OPcache, 147,22 ms con OPcache |
| Capacidad de interacción | Inicio, catálogo y recarga conservando sesión | Playwright | 1/1 flujo | Correcto en Edge local |
| Flexibilidad | Instalación en contenedor limpio | Compose con PostgreSQL 17 | Arranque y E2E correctos | Pendiente en CI |

La tasa de duplicación se redujo al extraer BelongsToInventory. La medición de latencia usa rango más próximo, observación 38 de 40. La segunda ejecución se hizo con caché de bytecode y otro nivel de actividad del equipo. La comparación no aísla una causa única. SQLite temporal y el servidor PHP de desarrollo no representan un despliegue con múltiples procesos.

## Pirámide y reproducción

1. Lógica aislada. php vendor/bin/phpunit tests/Unit/RoleTest.php comprueba el filtrado de permisos.
2. Integración. php vendor/bin/phpunit tests/Feature comprueba API, base temporal, auditoría y privacidad. Para medir usar php vendor/bin/phpunit --coverage-clover coverage.xml con un controlador de cobertura habilitado.
3. Aceptación. python -m behave features -f progress. Cada escenario prepara una base temporal. Para una historia añadir --tags @HU-01.
4. E2E. Con Playwright para Python y Chromium instalados usar python tests/e2e/panel.py contra Compose exportando ADMIN_EMAIL y ADMIN_PASSWORD. Para la SPA compilada y servidor temporal usar python tests/e2e/local.py y BROWSER_CHANNEL=msedge si se usa Edge. La prueba local intercepta la ruta de API y reenvía al backend real.
5. Rendimiento. python tests/performance/ventas.py crea producto y stock temporales, realiza 40 transacciones y comprueba sus importes. En Windows presupone la extensión OPcache de Laragon. En Linux configurar IMPORTADORA_BDD_FLAGS=-dopcache.enable_cli=1 si la extensión está cargada.

RNF-15 exige además 10 vendedores, 10 000 productos, 200 ventas en 15 minutos y p95 ≤ 2 s. RNF-16 exige 99,5 % de disponibilidad mensual en horario de atención. Ambos siguen pendientes de un ambiente de aceptación y de observación prolongada.

## Decisión

El trabajo gate exige éxito de pruebas, seguridad y sistema para el mismo SHA. Semgrep revisa PHP y JavaScript. ZAP baseline realiza revisión pasiva de páginas públicas sin credenciales y deja advertencias para revisión humana. No evalúa por sí solo autorización interna. El resultado global sigue pendiente hasta ejecutar todas las etapas. Los registros de GitHub y el artefacto Clover permiten localizar la causa de un rechazo.
