-- C09 · fase 3 · diagnosticar: quién tiene la tabla (V$LOCKED_OBJECT) y con qué modo
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT o.object_name, lo.session_id AS sid, s.module, s.action, s.status, s.last_call_et AS seg_inactiva,
       DECODE(lo.locked_mode, 2, 'RS(2)', 3, 'RX(3)', 4, 'S(4)', 5, 'SRX(5)', 6, 'X(6)', lo.locked_mode) AS modo
FROM   v$locked_object lo JOIN dba_objects o ON o.object_id = lo.object_id JOIN v$session s ON s.sid = lo.session_id
WHERE  o.owner = 'U8' ORDER BY o.object_name;
SELECT name, value FROM v$parameter WHERE name = 'ddl_lock_timeout';
