# Laboratorio 7 · Respuestas · E017

<!--
CÓMO SE RELLENA
- Copia este archivo como docs/bitacora/lab7-respuestas.md y pon tu código en el título.
- Responde con TUS números: cada respuesta cita el archivo de evidencia de donde sale (docs/bitacora/lab7/evidencia/...).
  Una cifra sin evidencia no puntúa. Las cifras del PPTX son de referencia: las tuyas serán parecidas, no iguales.
- 3 a 6 líneas por pregunta. No pegues salidas enteras: el archivo de evidencia ya las tiene.
- No borres los títulos: scripts/lab7/09-verificacion-final.sh comprueba que están todos.
-->

## Parte B · C01 · Más sesiones no es más rendimiento
1. ¿Cuántas llamadas por segundo y qué p95 tuviste con 1, 2 y 8 sesiones? ¿Qué número de sesiones recomiendas y por qué?
2. ¿Qué evento domina con 8 sesiones y qué significa en Oracle Free?
3. Comprueba la ley de Little (N = X · R) con tus tres medidas.

Con 1 sesión medí 6,0 llamadas/s y un p95 de 179,7 ms. Con 2 sesiones, 10,7 llamadas/s y 252 ms. Con 8 sesiones, 9,7 llamadas/s y 1.319,2 ms. Recomiendo un pool de 2 sesiones: atendió algo más que el pool de 8 y redujo el p95 aproximadamente un 81 %. Además, coincide con las 2 CPU disponibles. Evidencias: 20261202T201332Z_C01_entender.txt y 20261202T203137Z_C01_validar.txt.

Con 8 sesiones dominó resmgr:cpu quantum, con el 73,7 % de las muestras. Indica que las sesiones esperan su turno de CPU porque Oracle Free limita la instancia a 2 CPU. El AAS fue 7,4, muy por encima de CPU_COUNT = 2, señal de que se acumuló cola. Evidencia: 20261202T202126Z_C01_diagnosticar.txt.

Para la ley de Little, N = X · R, uso el throughput X y la latencia media R en segundos:
- 1 sesión: 6,0 × 0,1619 = 0,97 ≈ 1,0
- 2 sesiones: 10,7 × 0,1836 = 1,96 ≈ 2,0
- 8 sesiones: 9,7 × 0,8039 = 7,80 ≈ 7,8


## Parte C · C03 · Literales y análisis completos
1. Análisis completos y tiempo con literales, con variables de enlace y con CURSOR_SHARING = FORCE (tus cifras).
2. ¿Por qué FORCE es un puente y no la solución? ¿Qué ve el DBA en V$SQL que lo delata (FORCE_MATCHING_SIGNATURE)?

## Parte C · C04 · El informe que se desborda a TEMP
1. Bloques de TEMP, tipo de pasada y tiempo del informe antes y después. ¿Qué hacía el disparador de logon?
2. ¿Por qué el TOP 100 cabe en memoria y el informe completo no?

## Parte D · C07 · EXPLAIN PLAN frente al plan real
1. Copia el predicado que delata el problema en el plan real y explica de dónde sale.
2. Lecturas y p95 de V1 y V2. ¿Por qué EXPLAIN PLAN no lo vio?

## Parte D · C08 · E-Rows frente a A-Rows
1. Estimación y filas reales antes y después del grupo de columnas. ¿En qué línea del plan se separan por primera vez?
2. ¿Por qué el optimizador multiplicaba mal las dos selectividades?

## Parte E · C12 · Estadísticas obsoletas
1. Filas según las estadísticas y reales; método de unión y lecturas antes y después.
2. ¿Por qué la tarea automática no lo habría arreglado a tiempo? ¿Quién debe recoger y cuándo?

## Parte E · C13 · El ciclo de estadísticas con red
1. Describe el ciclo que seguiste (pendientes, probar, publicar, restaurar, bloquear) con la vista que comprueba cada paso.
2. ¿Qué error obtuviste al recoger sobre estadísticas bloqueadas y cómo se recoge si de verdad hace falta?

## Parte E · C14 · El índice invisible
1. Lecturas por apertura del panel antes y después. ¿Cómo probaste el índice sin que lo viera nadie más?
2. Redo con el índice INVISIBLE y VISIBLE: ¿qué demuestra?

## Parte F · C17 · INC-604 con AWR, ASH y ADDM
1. SLI y SLO; p95 antes y después; instantáneas AWR que usaste.
2. ¿Qué dijeron ASH, AWR y ADDM, y qué no podían decirte? ¿Cuál fue el ÚNICO cambio?

## Parte F · C18 · SQL Plan Management
1. PLAN_HASH_VALUE y lecturas del lunes, del martes y con la línea base.
2. ¿Qué hizo la evolución con el plan nuevo y por qué? ¿Qué queda pendiente para que no vuelva a pasar?

- **Síntoma (con números):**
- **Playbook y pasos seguidos (herramientas y vistas):**
- **Causa raíz:**
- **Arreglo aplicado (órdenes exactas) y por qué ese:**
- **Verificación (archivo de evidencia con todo OK):**
- **Prevención (qué evitaría que se repita):**

- **Síntoma (con números):**
- **Playbook y pasos seguidos (herramientas y vistas):**
- **Causa raíz:**
- **Arreglo aplicado (órdenes exactas) y por qué ese:**
- **Verificación (archivo de evidencia con todo OK):**
- **Prevención (qué evitaría que se repita):**

- **Síntoma (con números):**
- **Playbook y pasos seguidos (herramientas y vistas):**
- **Causa raíz:**
- **Arreglo aplicado (órdenes exactas) y por qué ese:**
- **Verificación (archivo de evidencia con todo OK):**
- **Prevención (qué evitaría que se repita):**

## Parte H · Reflexión
1. De todo el laboratorio, ¿qué cambio dio más mejora por menos riesgo? Justifícalo con tus números.
2. Un caso no evaluable (sin ★) que hayas hecho y qué aprendiste de él (opcional, cuenta para la certificación).

## C03 · Tormenta de hard parse

- Con literales, las 5.000 llamadas tardaron 4.270 ms (0,854 ms por ficha), generaron 5.049 hard parses y dejaron hasta 1.251 cursores en la shared pool.
- Con variables de enlace, tardaron 220 ms (0,044 ms por ficha), con 31 hard parses y 1 cursor. Recomiendo corregir la aplicación para usar binds: Oracle puede reutilizar el cursor y reduce el análisis y el consumo de CPU.
- `CURSOR_SHARING=FORCE` redujo el tiempo a 310 ms y a 28 hard parses, pero es un parche; al sustituir literales de forma general puede afectar la selectividad que ve el optimizador. Se puede usar temporalmente mientras se corrige la aplicación.


## C04 · Ordenación y TEMP

- El modo legado ordenó 1.000.000 de pedidos en 3.820 ms, pero escribió y leyó 5.460 bloques de TEMP (42,7 MB). El diagnóstico encontró un trigger de inicio de sesión que imponía WORKAREA_SIZE_POLICY=MANUAL y SORT_AREA_SIZE=1 MB, aunque la ordenación necesitaba 48 MB.
- Al retirar el trigger, la PGA automática completó el informe en 1.030 ms sin escrituras ni lecturas de TEMP.
- Para la pantalla, limitar la consulta a las 100 primeras filas fue aún más rápido: 190 ms, sin TEMP y con ordenación OPTIMAL. Conviene reducir las filas antes de ordenar cuando la interfaz no necesita el informe completo.


## C07 · Plan estimado y ejecución real

- EXPLAIN PLAN mostraba un INDEX RANGE SCAN, pero la ejecución real hacía TABLE ACCESS FULL. El bind llegaba como NUMBER mientras CODIGO_POSTAL es texto; Oracle aplicaba TO_NUMBER sobre la columna y no podía usar el índice normal.
- La corrección fue enviar el bind con el tipo correcto desde la aplicación. La V2 usó IX_T6_PED_CP: las lecturas bajaron de 5.262 a 95 por búsqueda y el p95 de 76 a 2,7 ms.
- EXPLAIN PLAN solo predice; DISPLAY_CURSOR permite revisar el plan real y los valores de bind. Una función o conversión sobre la columna en el predicado puede impedir el acceso por índice.


## C08 · Estimaciones y columnas correlacionadas

- La consulta devolvió 56 clientes. Con estadísticas por columna, el optimizador estimaba 2,9 porque asumía independencia entre CIUDAD y COMUNIDAD; en estos datos cada ciudad pertenece a una sola comunidad.
- Se creó una estadística extendida para (CIUDAD, COMUNIDAD). El plan posterior estimó 50 clientes frente a 56 reales.
- Incidencia del kit: las fases diagnosticar/validar buscan los cursores etiquetados en V$SQL. En esta ejecución no los encontraron y devolvieron estimaciones vacías; por eso la validación automática queda incompleta. La fase entender sí mostró 2,9 frente a 56, y la primera salida de solucionar mostró 50 frente a 56.


## C12 · Estadísticas obsoletas tras la carga

- Antes de actualizar estadísticas, CARRITO tenía 100 filas registradas, pero contenía 200.100; la tabla estaba marcada STALE=YES. El plan estimó 100 y procesó 200.000, con 212.257 lecturas lógicas y NESTED LOOPS.
- Tras GATHER_TABLE_STATS, estimó y procesó 200.000 filas, eligió HASH JOIN y bajó a 5.907 lecturas lógicas.
- La recogida automática ocurre en la ventana de mantenimiento nocturna y usa STALE_PERCENT=10. Para que un informe posterior a una carga use datos representativos, el proceso de carga debe recoger estadísticas al terminar.


## C13 · Cambios de estadísticas con red

- Con las estadísticas antiguas, el optimizador estimaba 250.000 pedidos con estado E; había 185.277. Se recogieron estadísticas nuevas con PUBLISH=FALSE y se probaron en una sola sesión: la estimación pasó a 185.277.
- Como la prueba fue adecuada, se publicaron. La validación confirmó la estimación exacta, un histograma FREQUENCY, ninguna estadística pendiente y PUBLISH=TRUE.
- Para revertir un cambio se puede usar RESTORE_TABLE_STATS con el historial. LOCK_TABLE_STATS protege tablas de trabajo de recogidas involuntarias; una recogida normal devuelve ORA-20005 hasta desbloquearlas.


## C14 · Índice compuesto para el panel

- El panel devolvía 2.056 pedidos, pero hacía un recorrido completo: 5.265 lecturas lógicas y 21,9 ms por apertura.
- Con IX_T6_C14_PEND (ESTADO, CANAL, FECHA_PEDIDO), el plan usó INDEX RANGE SCAN y bajó a 118 lecturas y 0,32 ms por apertura. El orden pone primero las igualdades y después el rango.
- Mantener el índice también tiene coste: el cambio de canal generó 9.008 KB de redo sin mantenerlo y 10.403 KB con él (invisible o visible).
- Incidencia del kit/estado previo: al crear el índice, Oracle devolvió ORA-00955 porque IX_T6_C14_PEND ya existía y estaba VISIBLE. La validación confirma el plan publicado y la mejora, pero esta ejecución no demuestra la prueba aislada del índice invisible.


## C17 · Incidente INC-604

- El SLO era p95 < 20 ms; la V1 dio 107,6 ms. ASH, AWR y ADDM señalaron la consulta 0dbx7196jdajy. El plan mostraba TABLE ACCESS FULL porque APP.BUSCAR_CP_V1 recibía NUMBER y Oracle aplicaba TO_NUMBER a CODIGO_POSTAL, que es VARCHAR2.
- El único cambio fue usar APP.BUSCAR_CP_V2, que recibe VARCHAR2. Su plan usa INDEX RANGE SCAN en IX_T6_PED_CP.
- Con la misma carga, la p95 bajó a 0,63 ms, las búsquedas aumentaron de 3.345 a 33.610 y las lecturas por ejecución bajaron de 5.264 a 96.
- El cierre se comprobó con los deltas AWR antes/después, además de la validación del SLO, el índice usado y la línea base registrada.


## C18 · SQL Plan Management

- El mismo informe pasó del plan 1767728868, con 195 lecturas por ejecución, al 2571571058, con 5.227 lecturas, después de que las estadísticas perdieran el histograma de ESTADO.
- Se cargó desde AWR el plan bueno como baseline aceptada. Con las estadísticas del martes todavía vigentes, SPM siguió usando el índice IX_T6_PED_ESTADO y bajó a 192 lecturas por ejecución.
- La evolución comparó el plan automático nuevo con la baseline y lo dejó no aceptado porque rindió peor. SPM conserva planes probados; no corrige las estadísticas, que deben gestionarse por separado.


## Parte G · Incidente 1 · INC-606 · Búsqueda por código postal

- La versión V2 tenía el tipo de dato correcto, pero `IX_T6_PED_CP` estaba `VALID` e `INVISIBLE`; por eso el plan hacía `TABLE ACCESS FULL`.
- Al volverlo visible, la V2 usó el índice y bajó a 101 lecturas por búsqueda. `t6 indices PEDIDO` permitió comprobar visibilidad y estado.

## Parte G · Incidente 2 · INC-611 · Listado por ciudad y comunidad

- Para Ciudad1001/COM16, las estadísticas independientes estimaban 3 clientes frente a 42 reales.
- Faltaba la extensión de columnas correlacionadas `(CIUDAD, COMUNIDAD)`. Al recrearla y recoger estadísticas, la estimación pasó a 50 frente a 42 reales.

## Parte G · Incidente 3 · INC-612 · Recuperación de contraseña

- La búsqueda con `UPPER(email)` hacía 1.426 lecturas porque faltaba el índice basado en función.
- Se recreó `IX_T6_CLI_EMAIL_UP` sobre `UPPER(email)`. El plan volvió a `INDEX RANGE SCAN` y bajó a 4 lecturas por búsqueda.
- Antes de borrar un índice, conviene ponerlo `INVISIBLE` y observar `DBA_INDEX_USAGE` durante semanas.

