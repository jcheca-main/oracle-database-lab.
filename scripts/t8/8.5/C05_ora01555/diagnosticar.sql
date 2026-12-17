-- C05 · fase 3 · diagnosticar: V$UNDOSTAT, el tamaño del undo y el alert log
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
COLUMN message_text FORMAT A100
COLUMN file_name FORMAT A50
-- 1) la configuración: qué undo usa la PDB, con qué retención y de qué tamaño
SELECT name, value FROM v$parameter WHERE name IN ('undo_tablespace', 'undo_retention') ORDER BY name;
SELECT tablespace_name, ROUND(bytes / 1048576) AS mb, autoextensible, ROUND(maxbytes / 1048576) AS max_mb
FROM   dba_data_files WHERE tablespace_name = (SELECT UPPER(value) FROM v$parameter WHERE name = 'undo_tablespace');
-- 2) V$UNDOSTAT (franjas de 10 min): bloques de undo, consulta más larga (s), retención ajustada y errores
SELECT TO_CHAR(begin_time, 'HH24:MI') AS desde, TO_CHAR(end_time, 'HH24:MI') AS hasta, undoblks, maxquerylen,
       tuned_undoretention AS retencion_ajustada, ssolderrcnt AS ora_01555, nospaceerrcnt AS sin_espacio
FROM   v$undostat WHERE begin_time > SYSDATE - 1/24 ORDER BY begin_time DESC FETCH FIRST 3 ROWS ONLY;
-- 3) el undo, por estado: ACTIVE (transacciones vivas), UNEXPIRED (dentro de la retención), EXPIRED (reutilizable)
SELECT status, ROUND(SUM(bytes) / 1048576, 1) AS mb FROM dba_undo_extents
WHERE  tablespace_name = (SELECT UPPER(value) FROM v$parameter WHERE name = 'undo_tablespace') GROUP BY status ORDER BY 1;
-- 4) el alert log
SELECT TO_CHAR(originating_timestamp, 'HH24:MI:SS') AS hora, message_text FROM v$diag_alert_ext
WHERE  message_text LIKE '%ORA-01555%' AND originating_timestamp > SYSTIMESTAMP - INTERVAL '15' MINUTE
ORDER  BY originating_timestamp DESC FETCH FIRST 2 ROWS ONLY;
