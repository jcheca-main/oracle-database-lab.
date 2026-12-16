-- C01 · fase 3 · diagnosticar: el diagnóstico en cinco pasos de 8.3.2 (quién espera, a quién, qué recurso, qué fila, desde cuándo)
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
COLUMN module FORMAT A7
COLUMN action FORMAT A15
COLUMN machine FORMAT A12
COLUMN prev_sql FORMAT A44
-- Paso 1 · quién espera y a quién (BLOCKING_SESSION)
SELECT sid, action, status, event, blocking_session AS bloqueador, seconds_in_wait AS seg
FROM   v$session WHERE module = 'L8-C01' AND blocking_session IS NOT NULL ORDER BY sid;
-- Paso 2 · quién es el bloqueador: INACTIVE desde hace LAST_CALL_ET segundos y su última sentencia
SELECT s.sid, s.serial#, s.username, s.action, s.status, s.last_call_et AS seg_inactiva, s.machine,
       SUBSTR(q.sql_text, 1, 44) AS prev_sql
FROM   v$session s LEFT JOIN v$sql q ON q.sql_id = s.prev_sql_id AND q.child_number = 0
WHERE  s.sid IN (SELECT blocking_session FROM v$session WHERE module = 'L8-C01');
-- Paso 3 · qué recurso: el TX del bloqueador en X(6) con BLOCK = 1; los que esperan lo PIDEN (REQUEST)
SELECT l.sid, l.type, l.id1, l.id2,
       DECODE(l.lmode, 0, '-', 2, 'RS(2)', 3, 'RX(3)', 4, 'S(4)', 5, 'SRX(5)', 6, 'X(6)') AS lmode,
       DECODE(l.request, 0, '-', 3, 'RX(3)', 4, 'S(4)', 6, 'X(6)', l.request) AS request, l.block
FROM   v$lock l JOIN v$session s ON s.sid = l.sid
WHERE  s.module = 'L8-C01' AND l.type = 'TX' ORDER BY l.block DESC, l.sid;
-- Paso 4 · qué fila: ROW_WAIT_* de V$SESSION construyen el ROWID de la fila que se espera
SELECT DISTINCT o.object_name, c.id_cuenta, c.titular
FROM   v$session s JOIN dba_objects o ON o.object_id = s.row_wait_obj#
JOIN   u8.cuenta c ON c.ROWID = DBMS_ROWID.ROWID_CREATE(1, o.data_object_id, s.row_wait_file#, s.row_wait_block#, s.row_wait_row#)
WHERE  s.module = 'L8-C01' AND s.blocking_session IS NOT NULL;
-- Paso 5 · desde cuándo: la transacción del bloqueador (inicio y registros de undo)
SELECT s.sid, t.start_time, t.used_urec, t.status
FROM   v$transaction t JOIN v$session s ON s.taddr = t.addr
WHERE  s.sid IN (SELECT blocking_session FROM v$session WHERE module = 'L8-C01');
