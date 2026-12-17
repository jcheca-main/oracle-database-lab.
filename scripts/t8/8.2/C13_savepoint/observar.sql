-- C13 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
SELECT id_cuenta, saldo FROM u8.cuenta WHERE id_cuenta IN (501, 502, 503) ORDER BY id_cuenta;
SELECT id_pago, id_cuenta, importe, estado FROM u8.pago_pendiente WHERE estado = 'COMISION';
PROMPT == Variante de examen: «Tras UPDATE A; SAVEPOINT s; UPDATE B; ROLLBACK TO s; COMMIT; ¿qué queda?»
PROMPT    Solo A. ROLLBACK TO deshace lo posterior al savepoint y la transacción sigue abierta hasta el COMMIT.
PROMPT    ROLLBACK (sin TO) deshace TODO y borra todos los savepoints; un DDL hace COMMIT y también los borra.
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. ROLLBACK TO SAVEPOINT suelta los bloqueos tomados después del savepoint, pero quien ya esperaba esas
PROMPT       filas sigue esperando a que la transacción termine; una sesión nueva sí puede tomarlas.
PROMPT    2. Modos de LOCK TABLE: RS(2) ROW SHARE, RX(3) ROW EXCLUSIVE (lo que pone un DML), S(4) SHARE,
PROMPT       SRX(5) SHARE ROW EXCLUSIVE y X(6) EXCLUSIVE. RX convive con RS y RX; choca con S, SRX y X.
PROMPT    3. Un error dentro de un procedimiento no deshace nada por sí solo: lo decide el manejador (aquí, ROLLBACK TO).
