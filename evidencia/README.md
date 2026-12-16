# Registro local de verificación

| Revisión | Herramienta | Resultado observado |
|---|---|---|
| 5a136e2 | PHPUnit ApiPrivacyTest | 2 fallos en líneas 12 y 18 |
| f441310 | PHPUnit | 12 pruebas correctas, 105 aserciones |
| f441310 → 8bada9d | composer audit | 32 avisos en 8 paquetes → 0 |
| 8bada9d | jscpd 4.0.5 app --threshold 3 | RECHAZADO, 45/1346 líneas repetidas |
| 24390c6 | jscpd con el mismo límite | 25/1347 líneas, 1,86 % |
| 24390c6 | PHPUnit | 12/12, 105 aserciones |
| 24390c6 y ajuste local del servidor de pruebas | Behave | 5 funcionalidades, 58 escenarios, 311 pasos correctos, 0 omitidos |

## Evidencia que requiere intervención independiente

El rechazo de duplicación es local y automático. Para obtener evidencia de GitHub se puede reproducir el cambio previo en una rama de demostración con el workflow activo y después aplicar la corrección. Conservar los dos enlaces específicos del [historial de Actions](https://github.com/joelcito/importadora/actions), SHA y capturas saneadas. No se han registrado ejecuciones remotas.

Para HU-01, HU-02 y HU-03, ejecutar el ciclo descrito en [agents](../agents/README.md) sobre el cambio de cada historia. Registrar decisiones incluidas las negativas, corrección, repetición y dictamen humano. Los resultados BDD no sustituyen las cinco sesiones. No se atribuye al estudiante un rechazo que no haya realizado.

## Defensa sugerida de 15 minutos

1. Minutos 0–4. Dibujar las fronteras e iniciar sesión. Recibir diez unidades, vender tres y rechazar ocho. Confirmar saldo siete.
2. Minutos 4–9. Recorrer HU-01 desde Gherkin hasta la prueba de privacidad y comparar los dos commits. Explicar qué revisa cada agente y qué autoriza el estudiante.
3. Minutos 9–12. Reproducir la duplicación antes y después. Explicar el trabajo gate y la protección de main.
4. Minutos 12–15. Presentar ASVS, riesgo de concurrencia y límites de la medición local. Mostrar las evidencias independientes disponibles.

## Verificación adicional

- Semgrep con reglas p/php y p/javascript, gravedad ERROR, ejecutó 32 reglas sobre 52 archivos. Cero hallazgos. La cobertura del analizador no abarca cada componente Vue.
- Gitleaks git con redacción habilitada no detectó secretos al evaluar los siete commits de la primera revisión.
- Playwright con Edge y SPA compilada confirmó acceso, vista Productos y sesión restaurada tras recarga.
- La [prueba pasiva ZAP](../tests/zap.py) registra alerta de riesgo alto y bloquea la aceptación local. Ver [informe](../docs/seguridad/README.md).
- La instrucción del estudiante fue mantener todo local. No se publicó la rama. Los apartados de protección remota y ejecuciones de Actions siguen pendientes.
- Los archivos HU-01.txt, HU-02.txt y HU-03.txt registran las ejecuciones separadas de Behave. Solo los pasos con resultado passed corresponden a la etiqueta elegida.
