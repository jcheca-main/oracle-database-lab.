-- C08 · fase 1 · provocar: un procedimiento de transferencia que «se traga» los errores y confirma igualmente
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (6, 7);
COMMIT;
CREATE OR REPLACE PROCEDURE u8.l8_transferir_v1 (p_origen NUMBER, p_destino NUMBER, p_importe NUMBER) AS
BEGIN
  UPDATE u8.cuenta SET saldo = saldo + p_importe WHERE id_cuenta = p_destino;
  UPDATE u8.cuenta SET saldo = saldo - p_importe WHERE id_cuenta = p_origen;
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('aviso: ' || SQLERRM);   -- «que no se pare la aplicación»
  COMMIT;
END;
/
SHOW ERRORS
