-- C10 · fase 1 · provocar: la regla «siempre al menos un médico de guardia» la comprueba la aplicación:
--   cuenta cuántos hay de guardia y, si son 2 o más, deja salir al que lo pide
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
UPDATE u8.guardia SET de_guardia = 'S';
COMMIT;
CREATE OR REPLACE PROCEDURE u8.l8_salir_guardia (p_medico VARCHAR2) AS
  n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM u8.guardia WHERE de_guardia = 'S';
  DBMS_SESSION.SLEEP(2);                                           -- el médico confirma en la pantalla
  IF n >= 2 THEN UPDATE u8.guardia SET de_guardia = 'N' WHERE medico = p_medico; END IF;
  COMMIT;
END;
/
SHOW ERRORS
