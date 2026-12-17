-- C14 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
SELECT id_cuenta, saldo FROM u8.cuenta WHERE id_cuenta = 1;
PROMPT == Variante de examen: «¿Qué nivel garantiza que dos consultas de la misma transacción vean los mismos datos?»
PROMPT    SERIALIZABLE o SET TRANSACTION READ ONLY. READ COMMITTED (por defecto) solo garantiza la consistencia
PROMPT    de cada sentencia: entre dos SELECT puede cambiar el resultado (lectura no repetible o fantasma).
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Oracle nunca da lecturas sucias y los lectores no bloquean a los escritores (ni al revés): usa el undo.
PROMPT    2. READ ONLY ve la foto del inicio de la transacción y da ORA-01456 si intenta escribir; si la foto es
PROMPT       antigua y el undo ya no está, ORA-01555 (como en C05).
PROMPT    3. SET TRANSACTION debe ser la PRIMERA sentencia de la transacción; COMMIT o ROLLBACK la terminan.
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta = 1;
COMMIT;
