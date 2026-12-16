# PB-8 · Concurrencia y undo: qué hacer ante cada síntoma

Un solo playbook para los incidentes del Laboratorio 8. Empieza siempre por el **síntoma** (columna 1), no por la
solución que crees conocer. Cada paso tiene una orden de la caja de herramientas `t8` y lo que debes mirar en su salida.
Apunta en `lab8-respuestas.md` qué viste en cada paso: es tu evidencia.

## Paso 0 · Clasifica el síntoma

| Síntoma | Pista | Ve a |
|---|---|---|
| «No termina», reloj de arena, ningún error | alguien espera un bloqueo | **A** |
| ORA-00060 (deadlock detected) | dos sesiones se esperan entre sí | **B** |
| ORA-00054 (resource busy) | un DDL o un NOWAIT no puede tomar el bloqueo | **C** |
| El resultado es incorrecto, sin error | anomalía o lógica de tres valores | **D** |
| ORA-01555 (snapshot too old) | el lector necesita undo que ya se reutilizó | **E** |
| ORA-30036 (unable to extend segment in undo) | el escritor no cabe en el undo | **F** |

## A · Alguien espera (enq: TX / enq: TM)

1. `t8 bloqueos`: el árbol. La **raíz** es quien bloquea; debajo, quien espera. Mira de la raíz: STATUS, SEG_ESTADO
   (segundos en ese estado), MODULO y ACCION. Mira de quien espera: EVENTO y OBJETO.
2. ¿La raíz está **INACTIVE** desde hace rato? Es una transacción abandonada (pantalla abierta, script sin COMMIT).
   ¿Está **ACTIVE**? Está trabajando: espera o habla con su dueño antes de cortar nada.
3. `t8 locks TABLA`: modo que tiene (LMODE) y que pide (REQUEST). TX X(6) = fila; TM RX(3) = DML en la tabla.
   Una petición **S(4)** sobre una tabla hija indica una **clave ajena sin índice**: `t8 fk ESQUEMA`.
4. Resolver el síntoma: `t8 matar SID` **solo** si has justificado que la transacción se puede deshacer.
5. Resolver la causa, para que no vuelva:
   - transacciones abandonadas → `ALTER SYSTEM SET max_idle_blocker_time = N` (minutos; 26ai, 8.4.3);
   - FK sin índice → `CREATE INDEX ... ONLINE` (espera a las transacciones abiertas sobre la tabla).

## B · ORA-00060

1. `t8 alert 30 ORA-00060`: cuándo pasó y en qué traza.
2. `t8 interbloqueo`: el grafo (*deadlock graph*). Dos filas TX, cada sesión tiene una (holds X) y pide la otra (waits X).
3. Lee el código (`DBA_SOURCE`): ¿en qué orden toma las filas cada ejecución? Oracle ya deshizo **una sentencia** de
   una sesión; la transacción sigue abierta y la aplicación decide.
4. Causa: el orden. Arreglo: tomar las filas siempre en el **mismo orden** (por ejemplo, `SELECT ... ORDER BY id FOR UPDATE`
   antes de modificar). Reintentar a ciegas no es un arreglo.

## C · ORA-00054

1. Lee el error entero: en 26ai, ORA-00054 llega con ORA-40097 y dice el tipo de bloqueo (TM, DML).
2. `t8 locks TABLA`: ¿quién la tiene y desde cuándo?
3. Un DDL no espera por defecto. `ALTER SESSION SET ddl_lock_timeout = 30` lo hace esperar hasta 30 s.
4. Si quien la tiene es una transacción abandonada, esperar no basta: vuelve a **A**.

## D · Resultado incorrecto sin error

1. Lee el código o la vista. Busca **leer y luego escribir** con un hueco en medio (actualización perdida, 8.3.3) o
   **NOT IN** con una lista que puede tener NULL (lógica de tres valores, 8.1.1).
2. Actualización perdida: `SELECT ... FOR UPDATE` (pesimista), `UPDATE ... SET saldo = saldo + :x` (atómico) o
   columna de versión (optimista). SERIALIZABLE convierte el error silencioso en ORA-08177: la aplicación debe reintentar.
3. NOT IN con NULL: `NOT EXISTS`. No borres datos ajenos para que una consulta funcione.

## E · ORA-01555

1. `t8 undo`: tablespace de undo de la PDB, tamaño, AUTOEXTENSIBLE, retención; V$UNDOSTAT con MAXQUERYLEN y ORA_01555.
2. `t8 parametros`: UNDO_RETENTION frente a la duración de la consulta más larga.
3. Arreglo: retención ≥ consulta más larga **y** un undo que pueda crecer. Con un undo fijo, la retención es solo un
   objetivo (NOGUARANTEE). RETENTION GUARANTEE protege al lector a costa de que fallen los escritores.

## F · ORA-30036

1. `t8 alert 30 ORA-30036`: qué tablespace nombra.
2. `t8 transacciones` mientras corre: USED_UBLK y USED_UREC dicen cuánto undo usa la transacción.
3. `t8 undo`: tamaño y AUTOEXTENSIBLE.
4. Arreglo: dar espacio al undo (AUTOEXTEND o más tamaño). Partir la carga en lotes con COMMIT cambia su
   **atomicidad**: si falla a la mitad, una parte queda confirmada. Decide y justifícalo.

## Siempre, al final

- `incidente8 INC-8NN verificar` hasta que todo diga OK.
- En `lab8-respuestas.md`: síntoma, causa con evidencia, arreglo, prevención y **qué ganas y qué pierdes**.
