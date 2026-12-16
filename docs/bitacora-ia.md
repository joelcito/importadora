# Bitácora de uso de IA

## Herramientas y alcance

Se usó OpenAI Codex (familia GPT-6, versión exacta sin exponer en esta sesión) como asistente para leer requisitos, editar el proyecto, generar borradores y ejecutar verificaciones. Se usaron Laravel Boost como guía del framework, Behave para ejecutar Gherkin, PostgreSQL para verificar SQL y Quasar para compilar. Estas últimas herramientas no generaron texto con IA. Los datos de ejemplo son ficticios.

## Solicitudes principales

| Entregable | Instrucción principal del estudiante, resumida |
| --- | --- |
| Implementación y PRD | Tomar el proyecto `compu` como referencia y limitarlo a productos, ingresos de stock, ventas e inventario. |
| Historias y BDD | Cumplir el PDF de Segundo Parcial, incluyendo aceptación por historia y Gherkin ejecutable. |
| ER, diccionario y SQL | Entregar la estructura del documento y modelar la misma base PostgreSQL del backend. |
| Trazabilidad y README | Conectar requisitos, historias, entidades y escenarios. Preparar la entrega local para que el estudiante la suba. |

## Incidencias observadas y correcciones

| Deficiencia | Detección | Corrección |
| --- | --- | --- |
| Inicialmente se eligió el starter de Quasar por falta de enlace. | El estudiante indicó el repositorio exacto solicitado. | Se usó `pratik227/quasar-admin` y se integró la API en su formulario y su navegación. |
| Se indicó abrir el frontend compilado desde Laravel cuando el estudiante quería el servidor Node. | El estudiante aclaró la separación entre frontend y backend. | Se documentaron arranques de dos procesos y la comunicación por proxy HTTP. |
| El primer comando de arranque de Quasar supuso que npm estaba en PATH. | CMD del estudiante mostró que `npm.cmd` no se reconocía. | Se verificó una ruta explícita a Node y npm de Laragon y se incluyó el comando en el README. |
| La primera prueba de los scripts en una sola conexión perdió el esquema activo. | PostgreSQL indicó que la tabla de roles no existía al iniciar la carga, aunque el DDL ya había creado las tablas. | Se fijó el esquema público y se repitió la importación en una base nueva. |
| Un paso de Behave confundió el signo arroba de un correo con una referencia a un identificador. | La prueba de crear un usuario falló antes de llamar a Laravel. | Se ajustó el patrón para distinguir los correos de las referencias y se ejecutó de nuevo toda la suite. |

## Decisiones del estudiante

- El estudiante sustituyó la sugerencia inicial de un starter oficial por Quasar Admin de Pratik Patel para mantener un panel administrativo concreto.
- El estudiante pidió la ejecución independiente del frontend en Node y del backend en Laravel para que la API sea el punto de integración.
- El estudiante reservó la subida al repositorio, de modo que el trabajo del asistente termina con artefactos locales revisables.

La revisión y defensa final de estos documentos corresponde al estudiante.

## Revisión contra el PRD presentado

El estudiante solicitó recuperar los módulos del documento original v0.3 de Importadora Click. El primer alcance de cuatro módulos ya no cubría sucursales, clientes, categorías, series, permisos operativos, recibos, facturación y reportes. Se detectó al comparar los 21 requisitos originales con las rutas y pantallas. Se ampliaron la aplicación, el modelo y las pruebas usando la correspondencia entre los requisitos originales y los RF.

Se mantuvieron Quasar, Laravel y PostgreSQL por la decisión previa de separar frontend y backend. La confirmación fiscal se verificó mediante un proveedor simulado. La configuración y homologación ante el servicio real siguen pendientes.


## Correcciones de contenido en la revisión del parcial

| Hallazgo en el contenido asistido por IA | Corrección |
| --- | --- |
| Los identificadores FR y NFR contradicen el formato del enunciado. | Se usa RF-xx y RNF-xx con la misma numeración significativa. |
| La historia de protección general decía que las operaciones eran exclusivas de administradores, aunque otros roles tienen permisos propios. | La historia distingue acceso sin sesión, permiso concedido y permiso denegado. |
| La semilla concentraba los productos de cada tipo en un local y dejaba una sola venta, lo que impedía comparar saldos y reportes de forma representativa. | Se incluyen productos compartidos entre locales, varias ventas y series disponibles y vendidas. |
| El SQL académico incluía tablas de infraestructura como caché y sesiones. | El DDL documenta el dominio y conserva las claves, restricciones y auditoría de las entidades del negocio. |

## Proyecto final

Codex revisó la consigna y el código, preparó pruebas de privacidad y corrigió el almacenamiento de respuestas. El estudiante autorizó expresamente actualizar paquetes afectados tras recibir el resultado de Composer. Se separaron las pruebas de la instalación tras una carrera al cambiar vendor. Se corrigieron las relaciones repetidas después del rechazo de jscpd. La [evidencia local](../evidencia/README.md) distingue los controles automáticos de la revisión independiente que falta.
