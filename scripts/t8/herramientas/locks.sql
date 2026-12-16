-- t8 locks [TABLA] · bloqueos TX y TM de las sesiones de usuario (todas, o las que tocan TABLA)
@@../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF FEEDBACK OFF VERIFY OFF
COLUMN objeto FORMAT A16
SELECT l.sid, s.username, s.module, l.type, DECODE(l.type, 'TM', o.object_name) AS objeto,
       DECODE(l.lmode, 0, '-', 2, 'RS(2)', 3, 'RX(3)', 4, 'S(4)', 5, 'SRX(5)', 6, 'X(6)') AS lmode,
       DECODE(l.request, 0, '-', 2, 'RS(2)', 3, 'RX(3)', 4, 'S(4)', 5, 'SRX(5)', 6, 'X(6)') AS request,
       l.block, l.ctime AS seg
FROM   v$lock l JOIN v$session s ON s.sid = l.sid LEFT JOIN dba_objects o ON o.object_id = l.id1 AND l.type = 'TM'
WHERE  l.type IN ('TX', 'TM') AND s.username IS NOT NULL AND s.username <> 'SYS'
AND   ('&1' = '-' OR l.sid IN (SELECT l2.sid FROM v$lock l2 JOIN dba_objects o2 ON o2.object_id = l2.id1
                                WHERE l2.type = 'TM' AND o2.object_name = UPPER('&1')))
ORDER  BY l.sid, l.type DESC, objeto;
