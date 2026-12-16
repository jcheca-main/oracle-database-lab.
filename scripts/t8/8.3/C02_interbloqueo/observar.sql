-- C02 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == Qué ha cambiado
COLUMN paso FORMAT A12
COLUMN resultado FORMAT A20
SELECT TO_CHAR(cuando, 'HH24:MI:SS') AS hora, paso, resultado FROM u8.l8_lote ORDER BY cuando;
PROMPT
PROMPT == Variante de examen (1Z0-182): «Dos sesiones se bloquean mutuamente. ¿Qué hace Oracle?»
PROMPT    Detecta el ciclo en unos segundos, elige UNA víctima y deshace solo SU SENTENCIA (ORA-00060).
PROMPT    La transacción de la víctima sigue abierta con lo anterior: la aplicación debe hacer ROLLBACK (o COMMIT).
PROMPT    Lo registra en el alert log con el fichero de traza (Deadlock graph). No es un fallo de Oracle: es del diseño.
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Interbloqueo = ciclo de esperas. Oracle no lo evita: lo rompe.
PROMPT    2. La cura es de diseño: todos los procesos bloquean los recursos en el MISMO orden.
PROMPT    3. Otras causas típicas: FK sin índice (C03) y bitmaps en tablas con DML concurrente.
