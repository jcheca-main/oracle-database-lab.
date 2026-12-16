-- C06 · fase 3 · diagnosticar: el escritor se ha quedado sin sitio para undo NUEVO
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
-- 1) el tablespace de undo de la PDB: tamaño fijo
SELECT tablespace_name, ROUND(bytes / 1048576) AS mb, autoextensible FROM dba_data_files
WHERE  tablespace_name = (SELECT UPPER(value) FROM v$parameter WHERE name = 'undo_tablespace');
-- 2) en qué estado está ese espacio (UNEXPIRED: undo confirmado que la retención aún quiere conservar)
SELECT status, ROUND(SUM(bytes) / 1048576, 1) AS mb FROM dba_undo_extents
WHERE  tablespace_name = (SELECT UPPER(value) FROM v$parameter WHERE name = 'undo_tablespace') GROUP BY status ORDER BY 1;
-- 3) V$UNDOSTAT lo cuenta en NOSPACEERRCNT (y no en SSOLDERRCNT, que es el ORA-01555 del lector)
SELECT TO_CHAR(begin_time, 'HH24:MI') AS desde, undoblks, ssolderrcnt AS ora_01555, nospaceerrcnt AS sin_espacio
FROM   v$undostat WHERE begin_time > SYSDATE - 1/24 ORDER BY begin_time DESC FETCH FIRST 2 ROWS ONLY;
-- 4) ¿la retención está garantizada? (con GUARANTEE el undo UNEXPIRED nunca se reutiliza: más ORA-30036)
SELECT tablespace_name, retention FROM dba_tablespaces WHERE contents = 'UNDO' ORDER BY 1;
