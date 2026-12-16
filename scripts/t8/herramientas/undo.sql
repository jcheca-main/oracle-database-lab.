-- t8 undo · el undo de la PDB: configuración, ficheros, extensiones por estado y V$UNDOSTAT (última hora)
@@../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF FEEDBACK OFF
SELECT name, value FROM v$parameter WHERE name IN ('undo_tablespace', 'undo_retention', 'temp_undo_enabled') ORDER BY name;
SELECT d.tablespace_name, ROUND(d.bytes / 1048576) AS mb, d.autoextensible, ROUND(d.maxbytes / 1048576) AS max_mb, t.retention
FROM   dba_data_files d JOIN dba_tablespaces t ON t.tablespace_name = d.tablespace_name WHERE t.contents = 'UNDO';
SELECT tablespace_name, status, ROUND(SUM(bytes) / 1048576, 1) AS mb FROM dba_undo_extents GROUP BY tablespace_name, status ORDER BY 1, 2;
SELECT TO_CHAR(begin_time, 'HH24:MI') AS desde, TO_CHAR(end_time, 'HH24:MI') AS hasta, undoblks, txncount, maxquerylen,
       tuned_undoretention AS retencion_ajustada, ssolderrcnt AS ora_01555, nospaceerrcnt AS ora_30036
FROM   v$undostat WHERE begin_time > SYSDATE - 1/24 ORDER BY begin_time DESC;
