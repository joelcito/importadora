# Importadora

Sistema académico de ventas e inventario para Importadora Click. Incluye sucursales, clientes, categorías, productos, entradas por local, números de serie, recibos, solicitudes de facturación y reportes. El frontend usa el template [Quasar Admin de Pratik Patel](https://github.com/pratik227/quasar-admin), con su licencia MIT en `frontend-app/LICENSE.md`. Laravel administra la API y PostgreSQL persiste los datos.

**Integrante (modalidad individual)** Joel Flores Quispe (código de estudiante pendiente).
**Curso** Taller de Sistemas III · Proyecto Final · Universidad Boliviana de Informática.

## Estructura

| Ruta | Contenido |
| --- | --- |
| `app/`, `routes/`, `database/migrations/` | Backend Laravel. |
| `frontend-app/` | Proyecto Quasar independiente, con su propio `package.json` y archivo de dependencias bloqueadas. |
| [docs/PRD.md](docs/PRD.md) | Requisitos y alcance. |
| [docs/historias-usuario.md](docs/historias-usuario.md) | 27 historias y criterios de aceptación. |
| [docs/modelo-er/](docs/modelo-er/) | Diagrama en PNG, fuente Mermaid y diccionario. |
| [docs/trazabilidad.md](docs/trazabilidad.md) | Relación entre requisitos, historias, entidades y escenarios. |
| [docs/bitacora-ia.md](docs/bitacora-ia.md) | Uso y revisión de IA. |
| `database/schema.sql`, `database/seed.sql` | PostgreSQL 17.7 y datos de demostración. |
| `features/` | Gherkin en español y pasos de Behave. |

## Inicio local

Requisitos: PHP 8.3 con Composer y extensiones PDO PostgreSQL y SQLite, PostgreSQL 17 y Node 22.22 o posterior dentro de la rama 22.

### Backend Laravel · terminal 1

```cmd
cd /d C:\laragon\www\importadora
composer install
copy .env.example .env
php artisan key:generate
```

Los comandos `copy` y `key:generate` son para instalaciones nuevas. Si el archivo `.env` ya existe, consérvalo. Crea una base PostgreSQL vacía, configura `DB_DATABASE`, `DB_USERNAME` y `DB_PASSWORD` en `.env` y define `ADMIN_EMAIL` y `ADMIN_PASSWORD` para el seeder. Mantén PostgreSQL activo.

```cmd
php artisan migrate --seed
php artisan serve --host=127.0.0.1 --port=8000
```

### Frontend Quasar · terminal 2

```cmd
cd /d C:\laragon\www\importadora\frontend-app
npm ci
npm run dev -- --hostname localhost --port 9000
```

Si en esta computadora CMD indica que npm no está en PATH, usa las instalaciones de Laragon y Node de esta sesión.

```cmd
set "PATH=%TEMP%\importadora-node\node_modules\node\bin;C:\laragon\bin\nodejs\node-v22;%PATH%"
node "C:\laragon\bin\nodejs\node-v22\node_modules\npm\bin\npm-cli.js" ci
node "C:\laragon\bin\nodejs\node-v22\node_modules\npm\bin\npm-cli.js" run dev -- --hostname localhost --port 9000
```

Abre [el login de Quasar](http://localhost:9000/#/login). El servidor Node reenvía `/api/v1` a Laravel en `127.0.0.1:8000`. La variable opcional `IMPORTADORA_API_URL` permite cambiar el destino del proxy. Para un despliegue separado, compila con `npm run build`, sirve `frontend-app/dist/spa` y configura el proxy de `/api` en el mismo origen público que el frontend para conservar sesiones y protección CSRF.

### Base de demostración con SQL

Ejecuta los dos archivos en una base PostgreSQL **vacía** y separada para consultar los datos del negocio. Para ejecutar Laravel con su infraestructura de sesiones, caché y colas, prepara la base de la aplicación con las migraciones de la sección Backend Laravel.

```cmd
createdb -h localhost -U postgres importadora_demo
psql -h localhost -U postgres -d importadora_demo -v ON_ERROR_STOP=1 -f database/schema.sql -f database/seed.sql
```

Los datos SQL son ficticios. La semilla incluye tres perfiles, dos sucursales, tres clientes, tres ventas y equipos con series disponibles y vendidas. La base habitual utiliza la cuenta configurada en su propio `.env`.

### Verificación

```cmd
php artisan test --compact
python -m pip install -r features/requirements.txt
python -m behave features
```

Behave levanta un servidor PHP con una base SQLite temporal por escenario. La importación SQL se verifica aparte en PostgreSQL para cubrir las restricciones específicas del motor.

Desde el panel, el recorrido de demostración es **Productos → Entradas → Ventas → Inventario**. Crea un producto, registra 10 unidades, vende 3 y busca el saldo de 7 y ambos movimientos. Intenta vender 8 unidades del mismo producto para comprobar el rechazo y la conservación del saldo.

## Facturación SIAT

La solicitud requiere una venta asociada a un cliente registrado con documento. En desarrollo queda pendiente hasta recibir confirmación fiscal. El comprobante de Ventas es un recibo comercial.

El backend permite conectar un servicio autorizado mediante SIAT_GATEWAY_URL y SIAT_GATEWAY_TOKEN. La API envía un POST JSON con venta, sucursal, cliente, moneda, importes en centavos y líneas. El servicio debe implementar la comunicación oficial, manejar CUIS/CUFD e interpretar la respuesta del SIN. Para confirmar debe devolver status=accepted, cuf y reception_code. Para rechazo definitivo puede devolver status=rejected y message. Debe respetar Idempotency-Key para evitar emitir dos veces la misma venta; se recomienda asignar un servicio o espacio de idempotencia propio a cada instalación. Las solicitudes sin confirmación permanecen pendientes. Antes de emitir comprobantes fiscales se requiere configuración y pruebas con el entorno autorizado.

## Proyecto final · Taller de Sistemas III

- [Arquitectura, C4, seis ADR y contrato](docs/arquitectura/README.md)
- [Amenazas, ASVS, Top 10 y hallazgos](docs/seguridad/README.md)
- [ISO/IEC 25010 y pruebas](docs/calidad/README.md)
- [Cinco agentes y ejecución](agents/README.md)
- [Evidencia y defensa](evidencia/README.md) y [reflexión](docs/reflexion.md)

### Entorno reproducible para demostración

Con Docker Compose v2, usar una copia local de .env.example. Definir APP_KEY mediante php artisan key:generate --no-interaction, una clave DB_PASSWORD exclusiva para esta instalación y ADMIN_EMAIL y ADMIN_PASSWORD de demostración. No reutilizar credenciales personales. Ejecutar docker compose up --build y abrir el puerto local 8080. El panel aplica migraciones y crea el administrador si no existe. El volumen conserva la base tras docker compose down. Cambiar las variables de inicialización no cambia credenciales de usuarios ya creados.

### Integración

[Calidad](.github/workflows/calidad.yml) se activa en push y pull request. En GitHub configurar la regla de main para exigir pull request, revisión humana y el control obligatorio gate, sin bypass ni force push. En una entrega individual se necesita otro revisor habilitado para una aprobación formal en GitHub. La regla remota se configura en el repositorio y no se activa por incluir YAML.

Se conserva la estructura Laravel. app/ y frontend-app/src/ contienen el código fuente, tests/Feature/ cubre integración, tests/Unit/ lógica aislada y features/ aceptación. No se duplica el backend bajo src/.
