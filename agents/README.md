# Supervisión de historias

Se usa Codex con sesiones independientes porque permite revisar cambios locales y ejecutar las pruebas del repositorio. El estudiante selecciona una historia y su escenario, revisa los datos que compartirá y abre una sesión por rol con el prompt de su directorio. Cada sesión recibe el identificador, el SHA y la salida revisada del paso anterior. Un cambio de SHA invalida las revisiones.

```mermaid
flowchart LR
 H[Estudiante define alcance] --> D[Desarrollo] --> T[Pruebas] --> S[Seguridad] --> C[Calidad] --> A[Documentación] --> P[Revisión humana y CI] --> M[Merge por PR]
 T -->|Fallo| D
 S -->|Riesgo| D
 C -->|Umbral incumplido| D
```

El supervisor configura el aislamiento antes de empezar. Los permisos descritos en los prompts requieren restricciones del entorno. Nunca se proporcionan credenciales de producción. El supervisor conserva en evidencia/ la salida saneada, fecha, identidad de sesión, historia, SHA y decisión. Solo el estudiante autoriza cambios críticos y decide la integración tras revisar el diff final y los controles. Nadie revisa su propio trabajo.

## Ejecución con Codex CLI

En una copia saneada, con Python 3.13 y Codex CLI autenticado, preparar una rama por historia y guardar su cambio en un commit. Ejecutar por separado desde la raíz, deteniéndose si el código de salida es distinto de cero.

~~~sh
python agents/ciclo.py HU-01 desarrollador
python agents/ciclo.py HU-01 pruebas
python agents/ciclo.py HU-01 seguridad
python agents/ciclo.py HU-01 calidad
python agents/ciclo.py HU-01 documentacion
~~~

Cada llamada usa un proceso efímero de lectura. El prompt versionado se entrega por entrada estándar como instrucción de tarea. El programa escribe el informe JSON bajo evidencia/HU/SHA. Los agentes desarrollador y documentación entregan parches en texto para que el humano los revise y aplique. Para iniciar el desarrollo puede usarse primero el prompt del desarrollador con los criterios de la historia. El ciclo formal revisa el commit resultante. Entregar al revisor los reportes de CI saneados en ese directorio antes de iniciar su etapa. Un rechazo exige corregir en otro commit y volver al inicio.

Los informes locales no están firmados. Comparar SHA, autor, fecha del sistema de CI y diff antes de aceptar. La CI verifica el producto y el estudiante verifica la separación de revisores.
