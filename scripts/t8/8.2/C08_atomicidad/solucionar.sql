-- C08 · fase 4 · solucionar: la unidad de negocio (la transferencia) es todo o nada. Ante cualquier error:
--   ROLLBACK de TODA la transacción y RAISE (que el que llama se entere). Se devuelven los saldos.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE OR REPLACE PROCEDURE u8.l8_transferir_v1 (p_origen NUMBER, p_destino NUMBER, p_importe NUMBER) AS
BEGIN
  UPDATE u8.cuenta SET saldo = saldo + p_importe WHERE id_cuenta = p_destino;
  UPDATE u8.cuenta SET saldo = saldo - p_importe WHERE id_cuenta = p_origen;
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;   -- deshace la transferencia ENTERA
  RAISE;      -- y avisa: un error nunca se silencia
END;
/
SHOW ERRORS
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (6, 7);
COMMIT;
