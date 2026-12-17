-- informe_cuadre.sql · Auditoría: dos sumas en la MISMA foto (READ ONLY = consistencia de transacción, sin bloqueos)
SET TRANSACTION READ ONLY;
VARIABLE t1 NUMBER
EXEC SELECT SUM(saldo) INTO :t1 FROM cuenta
EXEC DBMS_SESSION.SLEEP(3)
SELECT 'DIFERENCIA=' || (SUM(saldo) - :t1) AS cuadre FROM cuenta;
COMMIT;
