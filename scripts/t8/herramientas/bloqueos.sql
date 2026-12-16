-- t8 bloqueos · el árbol de bloqueos de la PDB: quién espera, a quién, en qué objeto y fila, y la orden para terminar al bloqueador
@@../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF FEEDBACK OFF
COLUMN arbol FORMAT A22
COLUMN usuario FORMAT A8
COLUMN modulo FORMAT A10
COLUMN accion FORMAT A15
COLUMN evento FORMAT A30
COLUMN objeto FORMAT A12
PROMPT == Árbol de bloqueos (raíz = bloqueador; debajo, quien le espera)
SELECT LPAD(' ', 2 * (LEVEL - 1)) || s.sid || ',' || s.serial# AS arbol, s.username AS usuario, s.module AS modulo,
       s.action AS accion, s.status, s.last_call_et AS seg_estado, s.event AS evento, o.object_name AS objeto
FROM   v$session s LEFT JOIN dba_objects o ON o.object_id = s.row_wait_obj# AND s.blocking_session IS NOT NULL
WHERE  s.sid IN (SELECT blocking_session FROM v$session WHERE blocking_session IS NOT NULL)
   OR  s.blocking_session IS NOT NULL
START  WITH s.blocking_session IS NULL
CONNECT BY PRIOR s.sid = s.blocking_session
ORDER  SIBLINGS BY s.sid;
PROMPT
PROMPT == Bloqueadores raíz y la orden para terminarlos (compruébalo antes: su transacción se DESHARÁ)
COLUMN orden FORMAT A58
WITH w AS (SELECT /*+ MATERIALIZE */ sid, serial#, blocking_session FROM v$session)
SELECT 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.serial# || ''' IMMEDIATE;' AS orden,
       (SELECT COUNT(*) FROM w x WHERE x.blocking_session = s.sid) AS le_esperan
FROM   w s
WHERE  s.blocking_session IS NULL AND EXISTS (SELECT 1 FROM w x WHERE x.blocking_session = s.sid);
