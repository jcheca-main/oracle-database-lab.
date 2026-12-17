-- C07 · fase 3 · diagnosticar: lógica de tres valores. x NOT IN ('PREMIUM', NULL) = x <> 'PREMIUM' AND x <> NULL,
--   y «x <> NULL» es UNKNOWN para todo x: ninguna fila cumple el filtro. Sin error.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT segmento, NVL2(segmento, 'valor', 'NULL') AS que_es FROM u8.l8_vetado;
SELECT CASE WHEN 'ESTANDAR' NOT IN ('PREMIUM', NULL) THEN 'TRUE' ELSE 'NO ES TRUE (UNKNOWN)' END AS estandar_not_in
FROM dual;
SELECT COUNT(*) AS todas, COUNT(segmento) AS con_segmento FROM u8.l8_vetado;
SELECT text FROM dba_views WHERE owner = 'U8' AND view_name = 'L8_CAMPANA';
