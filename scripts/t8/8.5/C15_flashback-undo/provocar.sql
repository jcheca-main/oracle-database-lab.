-- C15 · fase 1 · provocar: a las 9:00 un operador borra por error los movimientos de la cuenta 77 y confirma.
--   Antes se anota el SCN (el «reloj» de la base) y cuántos había, para poder comprobar la recuperación.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
BEGIN EXECUTE IMMEDIATE 'DROP TABLE u8.l8_c15_marca PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE u8.l8_tmp PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
CREATE TABLE u8.l8_c15_marca (scn NUMBER, movimientos NUMBER, anotado DATE DEFAULT SYSDATE);
INSERT INTO u8.l8_c15_marca (scn, movimientos)
  SELECT current_scn, (SELECT COUNT(*) FROM u8.movimiento WHERE id_cuenta = 77) FROM v$database;
COMMIT;
-- tabla temporal global para la parte de undo temporal (C15 diagnosticar)
CREATE GLOBAL TEMPORARY TABLE u8.l8_tmp (id NUMBER, dato VARCHAR2(100)) ON COMMIT PRESERVE ROWS;
EXEC DBMS_SESSION.SLEEP(2)
-- el error del operador
DELETE FROM u8.movimiento WHERE id_cuenta = 77;
COMMIT;
SELECT scn, movimientos FROM u8.l8_c15_marca;
