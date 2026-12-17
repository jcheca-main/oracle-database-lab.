-- C11 · fase 3 · diagnosticar: un «punto caliente» (hot row). No hay error ni interbloqueo: solo una cola en una fila.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
COLUMN evento FORMAT A36
-- el tiempo que la PDB lleva esperando por bloqueos de fila, desde el arranque (la clase Application)
SELECT event AS evento, total_waits AS esperas, ROUND(time_waited_micro / 1e6, 1) AS segundos
FROM   v$system_event WHERE event LIKE 'enq: TX - row lock%' ORDER BY time_waited_micro DESC;
-- 26ai: las dos herramientas para una fila muy disputada
SELECT name, value FROM v$parameter WHERE name IN ('txn_priority', 'priority_txns_high_wait_target', 'priority_txns_mode') ORDER BY name;
