-- C08 · validar · comprobación estable sin depender de cursores en V$SQL
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF FEEDBACK OFF SERVEROUTPUT OFF

DELETE FROM plan_table WHERE statement_id = 'C08_VALIDAR';

EXPLAIN PLAN SET STATEMENT_ID = 'C08_VALIDAR' FOR
SELECT c.id_cliente, c.nombre, p.id_pedido, p.importe
  FROM t6.cliente c
  JOIN t6.pedido p ON p.id_cliente = c.id_cliente
 WHERE c.ciudad = 'Ciudad0042'
   AND c.comunidad = 'COM09';

SELECT CASE WHEN COUNT(*) = 1 THEN 'OK    ' ELSE 'FALLO ' END
       || 'Existe el grupo de columnas (CIUDAD, COMUNIDAD) en T6.CLIENTE' AS resultado
  FROM dba_stat_extensions
 WHERE owner = 'T6'
   AND table_name = 'CLIENTE'
   AND REPLACE(DBMS_LOB.SUBSTR(extension, 200, 1), '"') = '(CIUDAD,COMUNIDAD)'
UNION ALL
SELECT CASE WHEN MAX(p.cardinality) BETWEEN 28 AND 112 THEN 'OK    ' ELSE 'FALLO ' END
       || 'La estimación de clientes es ahora ' || MAX(p.cardinality)
       || ' (reales: ' || MAX(r.n) || ')'
  FROM plan_table p,
       (SELECT COUNT(*) n
          FROM t6.cliente
         WHERE ciudad = 'Ciudad0042'
           AND comunidad = 'COM09') r
 WHERE p.statement_id = 'C08_VALIDAR'
   AND p.object_name = 'CLIENTE'
   AND p.operation LIKE 'TABLE ACCESS%'
UNION ALL
SELECT CASE
         WHEN ROUND(s.num_rows / NULLIF(c1.num_distinct * c2.num_distinct, 0), 1) < 10
         THEN 'OK    '
         ELSE 'FALLO '
       END
       || 'Antes, la estimación independiente era '
       || ROUND(s.num_rows / NULLIF(c1.num_distinct * c2.num_distinct, 0), 1)
       || ' (aprox.; reales: 56)'
  FROM dba_tab_statistics s
  JOIN dba_tab_col_statistics c1
    ON c1.owner = s.owner AND c1.table_name = s.table_name AND c1.column_name = 'CIUDAD'
  JOIN dba_tab_col_statistics c2
    ON c2.owner = s.owner AND c2.table_name = s.table_name AND c2.column_name = 'COMUNIDAD'
 WHERE s.owner = 'T6'
   AND s.table_name = 'CLIENTE';

EXIT
