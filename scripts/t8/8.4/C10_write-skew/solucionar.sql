-- C10 · fase 4 · solucionar: bloquear las filas que la regla LEE antes de decidir. La segunda petición espera a la
--   primera, vuelve a contar (ya hay 1 de guardia) y no deja salir.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE OR REPLACE PROCEDURE u8.l8_salir_guardia (p_medico VARCHAR2) AS
  n NUMBER;
BEGIN
  FOR r IN (SELECT medico FROM u8.guardia FOR UPDATE) LOOP NULL; END LOOP;   -- bloquea TODAS las filas de la regla
  SELECT COUNT(*) INTO n FROM u8.guardia WHERE de_guardia = 'S';
  DBMS_SESSION.SLEEP(2);
  IF n >= 2 THEN UPDATE u8.guardia SET de_guardia = 'N' WHERE medico = p_medico; END IF;
  COMMIT;
END;
/
SHOW ERRORS
