-- C03 · fase 3 · diagnosticar: no es una fila, es la TABLA hija. V$LOCK enseña el bloqueo TM que pide el DELETE.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
COLUMN objeto FORMAT A12
COLUMN tabla FORMAT A12
COLUMN restriccion FORMAT A14
COLUMN columnas FORMAT A12
COLUMN apunta_a FORMAT A12
-- 1) quién espera a quién y EN QUÉ OBJETO (ROW_WAIT_OBJ# apunta a la tabla hija MOVIMIENTO)
SELECT s.sid, s.action, s.event, s.blocking_session AS bloqueador, o.object_name AS objeto
FROM   v$session s LEFT JOIN dba_objects o ON o.object_id = s.row_wait_obj#
WHERE  s.module = 'L8-C03' ORDER BY s.sid;
-- 2) los bloqueos (TM de tabla y TX de transacción). La firma de la FK sin índice en 26ai: el DELETE espera
--    al TX del INSERT pidiendo modo S(4) (REQUEST), y su fila de espera está en MOVIMIENTO, una tabla en la que el
--    DELETE no toca ninguna fila. En versiones anteriores aparecía como enq: TM - contention (TM S(4) sobre la hija).
SELECT l.sid, s.action, l.type, DECODE(l.type, 'TM', o.object_name) AS objeto,
       DECODE(l.lmode, 0, '-', 2, 'RS(2)', 3, 'RX(3)', 4, 'S(4)', 5, 'SRX(5)', 6, 'X(6)') AS lmode,
       DECODE(l.request, 0, '-', 2, 'RS(2)', 3, 'RX(3)', 4, 'S(4)', 5, 'SRX(5)', 6, 'X(6)') AS request
FROM   v$lock l JOIN v$session s ON s.sid = l.sid LEFT JOIN dba_objects o ON o.object_id = l.id1
WHERE  s.module = 'L8-C03' AND l.type IN ('TM', 'TX') ORDER BY l.sid, l.type, objeto;
-- 3) la causa: claves ajenas cuyas columnas no son el principio de ningún índice
SELECT c.table_name AS tabla, c.constraint_name AS restriccion, cc.column_name AS columnas, c.r_constraint_name AS apunta_a
FROM   dba_constraints c JOIN dba_cons_columns cc ON cc.owner = c.owner AND cc.constraint_name = c.constraint_name
WHERE  c.owner = 'U8' AND c.constraint_type = 'R'
AND    NOT EXISTS (SELECT 1 FROM dba_ind_columns i WHERE i.table_owner = c.owner AND i.table_name = c.table_name
                   AND i.column_name = cc.column_name AND i.column_position = cc.position)
ORDER  BY 1, 2;
