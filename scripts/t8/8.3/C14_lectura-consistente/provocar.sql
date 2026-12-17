-- C14 · fase 1 · provocar: el informe de cuadre de Auditoría suma los saldos al empezar y al terminar y exige que
--   coincidan. Se ejecuta con el aislamiento por defecto (READ COMMITTED) mientras el banco sigue operando.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta = 1;
COMMIT;
SELECT COUNT(*) AS cuentas, SUM(saldo) AS total FROM u8.cuenta;
