-- t8 fk [ESQUEMA] · claves ajenas cuyas columnas no son el principio de ningún índice (riesgo de esperas e interbloqueos)
@@../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF FEEDBACK OFF VERIFY OFF
COLUMN tabla FORMAT A16
COLUMN restriccion FORMAT A16
COLUMN columna FORMAT A14
COLUMN propuesta FORMAT A80
SET LINESIZE 150
SELECT c.table_name AS tabla, c.constraint_name AS restriccion, cc.column_name AS columna,
       'CREATE INDEX ' || LOWER(c.owner) || '.ix_' || LOWER(SUBSTR(c.table_name, 1, 10)) || '_' || LOWER(SUBSTR(cc.column_name, 1, 10))
       || ' ON ' || LOWER(c.owner || '.' || c.table_name) || ' (' || LOWER(cc.column_name) || ') ONLINE;' AS propuesta
FROM   dba_constraints c JOIN dba_cons_columns cc ON cc.owner = c.owner AND cc.constraint_name = c.constraint_name
WHERE  c.owner = UPPER('&1') AND c.constraint_type = 'R'
AND    NOT EXISTS (SELECT 1 FROM dba_ind_columns i WHERE i.table_owner = c.owner AND i.table_name = c.table_name
                   AND i.column_name = cc.column_name AND i.column_position = cc.position)
ORDER  BY 1, 2;
