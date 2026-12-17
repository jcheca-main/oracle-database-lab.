-- C09 · fase 5 · validar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF HEADING OFF FEEDBACK OFF
SELECT CASE WHEN data_length = 12 THEN 'OK    ' ELSE 'FALLO ' END || 'PAGO_PENDIENTE.ESTADO es VARCHAR2(' || data_length || ') (se espera 12)'
FROM dba_tab_columns WHERE owner = 'U8' AND table_name = 'PAGO_PENDIENTE' AND column_name = 'ESTADO';
SELECT CASE WHEN COUNT(*) = 0 THEN 'OK    ' ELSE 'FALLO ' END || 'sesiones con PAGO_PENDIENTE bloqueada: ' || COUNT(*)
FROM v$locked_object lo JOIN dba_objects o ON o.object_id = lo.object_id WHERE o.owner = 'U8' AND o.object_name = 'PAGO_PENDIENTE';
