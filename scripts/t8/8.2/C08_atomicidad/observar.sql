-- C08 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == Variante de examen (1Z0-182): «Una transacción hace INSERT, UPDATE (falla) y ROLLBACK. ¿Qué queda?»
PROMPT    Nada. Pero si en lugar de ROLLBACK hace COMMIT, queda el INSERT: el fallo deshizo solo SU sentencia.
PROMPT    «UPDATE ...; CREATE TABLE ...; ROLLBACK;» deja el UPDATE confirmado: el DDL confirmó antes.
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Atomicidad de sentencia: una sentencia que falla se deshace sola; la transacción sigue viva.
PROMPT    2. La atomicidad de la unidad de negocio es responsabilidad del código: ROLLBACK y RAISE.
PROMPT    3. WHEN OTHERS THEN NULL (o COMMIT) es el error más caro de PL/SQL.
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (6, 7);
COMMIT;
