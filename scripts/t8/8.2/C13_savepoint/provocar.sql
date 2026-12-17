-- C13 · fase 1 · provocar: el pago con comisión de producción. Paga 100 € de la 501 a la 502 y cobra 2 € de
--   comisión a la 503. Si algo falla, deshace TODO (ROLLBACK): una comisión que no se puede cobrar tumba el pago.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (501, 502);
-- la cuenta de la comisión (503) está a cero
UPDATE u8.cuenta SET saldo = 0 WHERE id_cuenta = 503;
DELETE FROM u8.pago_pendiente WHERE estado = 'COMISION';
COMMIT;
CREATE OR REPLACE PROCEDURE u8.l8_pagar (p_origen NUMBER, p_destino NUMBER, p_importe NUMBER, p_comision NUMBER) AS
BEGIN
  UPDATE u8.cuenta SET saldo = saldo - p_importe WHERE id_cuenta = p_origen;     -- 1) el pago
  UPDATE u8.cuenta SET saldo = saldo + p_importe WHERE id_cuenta = p_destino;
  UPDATE u8.cuenta SET saldo = saldo - 2 WHERE id_cuenta = p_comision;           -- 2) la comisión
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('PAGO OK');
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;                                                                      -- deshace TODO, también el pago
  DBMS_OUTPUT.PUT_LINE('PAGO FALLIDO: ' || SQLERRM);
END;
/
SHOW ERRORS
