-- C07 · fase 5 · validar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF HEADING OFF FEEDBACK OFF
SELECT CASE WHEN COUNT(*) = 1200 THEN 'OK    ' ELSE 'FALLO ' END || 'destinatarios de la campaña: ' || COUNT(*) || ' (se esperan 1200: ESTANDAR)' FROM u8.l8_campana;
SELECT CASE WHEN COUNT(*) = 0 THEN 'OK    ' ELSE 'FALLO ' END || 'la vista ya no usa NOT IN' FROM dba_views WHERE owner = 'U8' AND view_name = 'L8_CAMPANA' AND UPPER(text_vc) LIKE '%NOT IN%';
