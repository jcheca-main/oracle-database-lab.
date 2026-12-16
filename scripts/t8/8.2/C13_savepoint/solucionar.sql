-- C13 · fase 4 · solucionar: un SAVEPOINT antes de la comisión. Si la comisión falla, se deshace SOLO la comisión
--   (ROLLBACK TO), se deja pendiente y el pago se confirma.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE OR REPLACE PROCEDURE u8.l8_pagar (p_origen NUMBER, p_destino NUMBER, p_importe NUMBER, p_comision NUMBER) AS
BEGIN
  UPDATE u8.cuenta SET saldo = saldo - p_importe WHERE id_cuenta = p_origen;     -- 1) el pago
  UPDATE u8.cuenta SET saldo = saldo + p_importe WHERE id_cuenta = p_destino;
  SAVEPOINT antes_comision;
  BEGIN
    UPDATE u8.cuenta SET saldo = saldo - 2 WHERE id_cuenta = p_comision;         -- 2) la comisión
  EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO SAVEPOINT antes_comision;                                        -- deshace solo la comisión
    INSERT INTO u8.pago_pendiente (id_pago, id_cuenta, importe, estado)
      SELECT NVL(MAX(id_pago), 0) + 1, p_comision, 2, 'COMISION' FROM u8.pago_pendiente;
    DBMS_OUTPUT.PUT_LINE('comisión pendiente: ' || SQLERRM);
  END;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('PAGO OK');
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('PAGO FALLIDO: ' || SQLERRM);
  RAISE;
END;
/
SHOW ERRORS
