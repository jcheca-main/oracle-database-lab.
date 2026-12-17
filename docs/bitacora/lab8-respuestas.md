# Laboratorio 8 · Respuestas · E017

<!--
CÓMO SE RELLENA
- Copia este archivo como docs/bitacora/lab8-respuestas.md y pon tu código en el título.
- Responde con TUS números: cada respuesta cita el archivo de evidencia de donde sale (docs/bitacora/lab8/evidencia/...).
  Una cifra sin evidencia no puntúa. Las cifras del PPTX son de referencia: las tuyas serán parecidas, no iguales.
- 3 a 6 líneas por pregunta. No pegues salidas enteras: el archivo de evidencia ya las tiene.
- No borres los títulos: scripts/lab8/09-verificacion-final.sh comprueba que están todos.
-->

## Parte B · C01 · La sesión bloqueadora
1. En el árbol de `t8 bloqueos`, ¿quién bloqueaba, en qué estado (STATUS) y cuántos segundos llevaba así? ¿Cuántas sesiones esperaban y qué evento?
2. ¿Por qué no se arregla subiendo el aislamiento ni reiniciando la base? ¿Qué hace MAX_IDLE_BLOCKER_TIME y qué valor pusiste?

1. Árbol: bloqueador SID 23, pantalla-ana, INACTIVE durante 161 segundos. Tres sesiones esperaban: SIDs 58, 223 y 225; evento enq: TX - row lock contention. Evidencia: 20261216T183233Z_C01_diagnosticar.txt.
2. Causa y prevención: subir aislamiento no libera una transacción que mantiene una fila bloqueada; reiniciar la base es disruptivo y no corrige la causa. MAX_IDLE_BLOCKER_TIME termina automáticamente un bloqueador inactivo tras el umbral. El caso lo configuró a 5 minutos; 0 lo desactiva. Evidencia: 20261216T183405Z_C01_solucionar.txt.


## Parte B · C02 · El interbloqueo (ORA-00060)
1. Copia las dos filas del grafo (*deadlock graph*) y explica qué tenía y qué pedía cada sesión.
2. ¿Qué deshizo Oracle exactamente (la sentencia o la transacción)? ¿Por qué el orden fijo de bloqueo lo evita?

1. Grafo: una fila muestra la sesión 61 con X y a la 209 esperando X; la otra muestra la 209 con X y a la 61 esperando X. L1 recibió ORA-00060; L2 completó. Copia las dos filas exactas de tu traza. Evidencia: 20261217T150448Z_C02_diagnosticar.txt.
2. Qué se deshizo y prevención: Oracle revierte la sentencia víctima; en este lote, el manejador también ejecutó ROLLBACK, que deshizo la transacción. El arreglo bloquea ambas cuentas por ID ascendente con ORDER BY id_cuenta FOR UPDATE, evitando el ciclo. Evidencias: 20261217T150631Z_C02_solucionar.txt, 20261217T150640Z_C02_validar.txt.


## Parte B · C03 · La clave ajena sin índice
1. ¿Qué evento y qué petición (REQUEST) tenía el DELETE en 26ai, y sobre qué tabla apuntaba ROW_WAIT_OBJ#?
2. Tiempo del DELETE antes y después del índice. ¿Por qué creaste el índice ONLINE?

1. Espera: enq: TX - row lock contention, REQUEST S(4), y ROW_WAIT_OBJ# apuntaba a MOVIMIENTO. La FK era FK_MOV_CUENTA(ID_CUENTA), sin índice. Evidencia: 20261217T151855Z_C03_diagnosticar.txt.
2. Tiempo e índice: antes, la sesión llevaba 302 segundos esperando cuando se tomó la muestra; preséntalo como tiempo de espera observado, no como duración total confirmada del DELETE. Con el índice, el DELETE tardó 0.00 s; crear el índice ONLINE tardó 1.63 s y permite DML mientras se construye. Evidencias: 20261217T151458Z_C03_entender.txt, 20261217T151902Z_C03_solucionar.txt, 20261217T151911Z_C03_validar.txt.


## Parte B · C04 · La actualización perdida
1. Saldo esperado y saldo obtenido. Dibuja (en texto) la secuencia de lecturas y escrituras que pierde el ingreso.
2. Compara SELECT ... FOR UPDATE, UPDATE atómico y control optimista con versión: qué ganas y qué pierdes con cada uno.

1. Saldo y secuencia: se esperaban 1300 tras tres ingresos de 100; se obtuvieron 1100. Las sesiones leyeron el saldo anterior, calcularon el nuevo valor fuera de la base y escribieron el mismo saldo absoluto; las escrituras posteriores pisaron dos ingresos. Evidencia: 20261217T153122Z_C04_entender.txt.
2. Alternativas: compara SELECT FOR UPDATE (bloqueo pesimista, serializa), UPDATE saldo = saldo + :importe (actualización atómica, no lee un valor obsoleto) y versión optimista (detecta cambios y exige reintento; evita esperas, pero puede fallar ante conflicto). La solución probada fue FOR UPDATE; saldo final 1300, 0 errores, unos 4 segundos. Evidencia: 20261217T153138Z_C04_validar.txt.


## Parte B · C09 · ORA-00054 y la cola de pagos
1. ¿Qué sesión, MODULE/ACTION y modo (LOCKED_MODE) tenía la tabla cuando falló el ALTER TABLE? ¿Cuánto valía DDL_LOCK_TIMEOUT?
2. ¿Qué filas cogió el segundo cobrador con SKIP LOCKED y cuántos segundos esperó el ALTER TABLE con DDL_LOCK_TIMEOUT = 60? ¿Qué diferencia hay entre NOWAIT, WAIT n y SKIP LOCKED?

1. Bloqueo del DDL: sesión 18, módulo L8-C09, acción cobros, INACTIVE 11 segundos; tabla PAGO_PENDIENTE en RX(3). DDL_LOCK_TIMEOUT valía 0. Evidencia: 20261217T153237Z_C09_diagnosticar.txt.
2. SKIP LOCKED y espera: W2 obtuvo pagos 3–6, importes 30, 40, 50 y 60. Con timeout 60, el ALTER TABLE esperó 5.17 segundos. NOWAIT falla al instante si está bloqueado; WAIT n espera hasta n segundos; SKIP LOCKED omite las filas ocupadas. Evidencias: 20261217T153251Z_C09_solucionar.txt, 20261217T153255Z_C09_validar.txt.


## Parte B · C13 · SAVEPOINT y LOCK TABLE
1. Saldos de 501, 502 y 503 antes y después del arreglo. ¿Qué deshace ROLLBACK TO SAVEPOINT, qué deja y por qué la transacción sigue abierta?
2. ¿Por qué S2, que ya esperaba la fila 502, siguió esperando tras el ROLLBACK TO, y S3 sí la obtuvo? ¿Qué modo TM tenía la tabla y por qué SHARE NOWAIT dio ORA-00054 y ROW SHARE no?

1. Saldos y ROLLBACK TO: antes y tras el fallo, 501/502/503 = 1000/1000/0; con el arreglo = 900/1100/0. Se registra una comisión pendiente de 2 €. ROLLBACK TO revierte solo lo posterior al savepoint; la transacción sigue abierta hasta COMMIT o ROLLBACK. Evidencias: 20261216T181404Z_C13_entender.txt, 20261216T182417Z_C13_validar.txt.
2. Esperas y bloqueos: S2 ya estaba esperando la fila 502 y siguió en espera hasta que terminó la transacción; la sesión nueva S3 pudo obtenerla. El bloqueo TM de CUENTA era RX(3). SHARE NOWAIT dio ORA-00054; ROW SHARE sí convivió. Evidencia: 20261216T181545Z_C13_diagnosticar.txt.


## Parte B · C14 · Lectura consistente del cuadre
1. DIFERENCIA con READ COMMITTED, con SERIALIZABLE y con READ ONLY. ¿Por qué cambia, si cada consulta es consistente por sí sola?
2. ¿Qué error dio el UPDATE dentro de READ ONLY? ¿Qué precio tiene alargar una transacción de solo lectura (piensa en el undo y en ORA-01555)?

1. Diferencias: READ COMMITTED: DIFERENCIA=500; SERIALIZABLE: 0; READ ONLY: 0. En READ COMMITTED cada sentencia obtiene su propia vista; los otros dos mantienen una vista consistente a nivel de transacción. Evidencias: 20261217T153447Z_C14_entender.txt, 20261217T153455Z_C14_diagnosticar.txt.
2. Solo lectura y undo: el UPDATE en READ ONLY dio ORA-01456. Una transacción larga necesita versiones antiguas de bloques; si el undo requerido se reutiliza, puede aparecer ORA-01555. Evidencia: 20261217T153455Z_C14_diagnosticar.txt.


## Parte C · C05 · ORA-01555
1. Tamaño del undo, AUTOEXTENSIBLE, UNDO_RETENTION y a qué segundo falló el informe. ¿Qué dicen MAXQUERYLEN y SSOLDERRCNT de V$UNDOSTAT?
2. ¿Quién sufre el error y quién lo provoca? ¿Por qué RETENTION GUARANTEE no es gratis?

## Parte C · C06 · ORA-30036
1. Bloques y MB de undo que necesitaba la carga (USED_UBLK) y tamaño del undo cuando falló.
2. ¿Qué pasaría con la atomicidad si partieras la carga en lotes con COMMIT? ¿Cuándo lo aceptarías?

## Parte C · C12 · Recuperación de la instancia
1. ¿Qué valores tenían las cuentas 1 y 2 tras la caída y por qué una sobrevive y la otra no? Copia las líneas del alert log que lo prueban.
2. ¿Qué parte hace el roll forward (redo) y qué parte el rollback (undo)? ¿Por qué no hubo que restaurar nada?

## Parte C · C15 · Flashback, undo temporal y cambio de undo
1. SCN anotado, filas de la cuenta 77 antes del borrado, después y recuperadas con AS OF SCN. ¿Hasta cuándo habrías podido recuperarlas?
2. Redo generado por la carga en la tabla temporal con TEMP_UNDO_ENABLED = FALSE y = TRUE. Al cambiar UNDO_TABLESPACE, ¿qué estado tenían los segmentos del undo antiguo y del nuevo?

## Parte D · Incidente 1 · INC-803
- **Síntoma (con números):** baja de cuenta 10117 bloqueada; sesión de cafetería 56,30713 inactiva; baja en espera por enq: TX - row lock contention.
- **Pasos del PB-8 seguidos (herramientas y vistas):** t8 bloqueos para identificar quién espera y quién bloquea; t8 locks MOVIMIENTO para ver los bloqueos; t8 fk U8 para localizar la clave ajena sin índice.
- **Causa raíz:** FK FK_MOV_CUENTA, columna MOVIMIENTO.ID_CUENTA, sin índice. La transacción de cafetería mantenía bloqueos sobre MOVIMIENTO.
- **Arreglo aplicado (órdenes exactas) y por qué ese:** las órdenes que ejecutaste fueron t8 matar 56 y caso8 C03 solucionar. Esta última creó IX_MOV_CUENTA con CREATE INDEX ... ONLINE. Explica que terminar la sesión liberó la espera y el índice corrigió la causa.
- **Verificación (archivo de evidencia con todo OK):** docs/bitacora/lab8/evidencia/incidentes/20261217T160342Z_INC-803_verificar.txt — las cuatro comprobaciones dieron OK.
- **Prevención (qué evitaría que se repita) y qué precio aceptas:** incluir un índice en la columna de la FK. El índice consume espacio y añade trabajo a las operaciones de escritura; terminar una sesión bloqueadora también deshace su transacción pendiente. El modo ONLINE permite DML mientras se crea, pero puede esperar a que acaben transacciones que ya estaban abiertas.

## Parte D · Incidente 2 · INC-804
- **Síntoma (con números):** el informe de cierre podía durar hasta 37 minutos y fallaba con ORA-01555; los lotes de movimientos terminaban.
- **Pasos del PB-8 seguidos (herramientas y vistas):** t8 undo para revisar tablespace, tamaño, autoextensión y retención; t8 parametros para consultar parámetros; V$UNDOSTAT para contrastar duración de consultas y errores.
- **Causa raíz:** la PDB usaba UNDO_L8, de 10 MB, sin autoextensión y con UNDO_RETENTION=300 segundos. El informe duraba mucho más y el espacio insuficiente permitía reutilizar el undo que necesitaba.
- **Arreglo aplicado (órdenes exactas) y por qué ese:** la copia ajustada del solucionador de C05 redimensionó UNDO_L8 a 200 MB, activó la autoextensión con máximo de 2 GB y fijó UNDO_RETENTION=2400 segundos. Explica por qué esos valores cubren los 37 minutos del informe.
- **Verificación (archivo de evidencia con todo OK):** docs/bitacora/lab8/evidencia/incidentes/20261217T160921Z_INC-804_verificar.txt — las cuatro comprobaciones dieron OK, incluido el informe de 200 000 filas con los lotes en marcha.
- **Prevención (qué evitaría que se repita) y qué precio aceptas:** dimensionar el undo según la duración de las consultas y la carga de escritura. Más espacio de disco y posible crecimiento del tablespace; mantener undo durante más tiempo puede aumentar su consumo.

## Parte E · Reflexión
1. De los once casos ★, ¿cuál se parece más a algo que hayas visto en una aplicación real o en tus prácticas? ¿Qué harías distinto ahora?
2. Un caso sin ★ (C07, C08, C10 o C11) que hayas hecho y qué aprendiste de él (opcional, cuenta para la certificación).
