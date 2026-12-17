-- C15 · fase 4 · solucionar: recuperar SOLO las filas borradas con una consulta flashback (sin restaurar copias)
--   y dejar el undo como estaba (UNDOTBS1) borrando el tablespace de prueba.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
COLUMN scn NEW_VALUE scn_antes
SELECT scn FROM u8.l8_c15_marca;
INSERT INTO u8.movimiento (id_cuenta, importe, concepto, fecha, relleno)
  SELECT id_cuenta, importe, concepto, fecha, relleno
  FROM   u8.movimiento AS OF SCN &scn_antes
  WHERE  id_cuenta = 77;
COMMIT;
SELECT COUNT(*) AS movimientos_77 FROM u8.movimiento WHERE id_cuenta = 77;
ALTER SYSTEM SET undo_tablespace = UNDOTBS1;
DECLARE n PLS_INTEGER := 0;
BEGIN
  LOOP
    BEGIN
      FOR t IN (SELECT 1 FROM dba_tablespaces WHERE tablespace_name = 'UNDO_L8B') LOOP
        EXECUTE IMMEDIATE 'DROP TABLESPACE undo_l8b INCLUDING CONTENTS AND DATAFILES'; END LOOP;
      EXIT;
    EXCEPTION WHEN OTHERS THEN n := n + 1; EXIT WHEN n > 20; DBMS_SESSION.SLEEP(3); END;
  END LOOP;
END;
/
SELECT name, value FROM v$parameter WHERE name = 'undo_tablespace';
