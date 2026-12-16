-- C11 · fase 1 · provocar: el stock de entradas de un concierto en UNA fila (100 unidades), columna normal
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
BEGIN
  FOR c IN (SELECT 1 FROM dba_tab_cols WHERE owner = 'U8' AND table_name = 'L8_STOCK' AND column_name = 'UNIDADES' AND reservable_column = 'YES') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE u8.l8_stock MODIFY (unidades NOT RESERVABLE)';
  END LOOP;
END;
/
SET ECHO ON
UPDATE u8.l8_stock SET unidades = 100 WHERE id_producto = 1;
COMMIT;
SELECT column_name, reservable_column FROM dba_tab_cols WHERE owner = 'U8' AND table_name = 'L8_STOCK' AND column_name = 'UNIDADES';
