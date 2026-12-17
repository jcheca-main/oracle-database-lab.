#!/usr/bin/env bash
# C08 · fase 3 · diagnosticar: atomicidad de SENTENCIA (Oracle deshace solo la sentencia que falla) y el COMMIT
#   implícito del DDL
source "$(dirname "$0")/../../_comun.sh"
titulo "C08 · diagnosticar · qué deshace Oracle cuando una sentencia falla"
printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (6, 7);\nCOMMIT;\n" | dba > /dev/null
sesion APP "$U8" <<'SQL'
UPDATE cuenta SET saldo = saldo + 1500 WHERE id_cuenta = 7;
UPDATE cuenta SET saldo = saldo - 1500 WHERE id_cuenta = 6;
-- la segunda falla (CHECK saldo >= 0) y se deshace SOLA; la primera SIGUE hecha y la transacción, abierta
SELECT id_cuenta, saldo FROM cuenta WHERE id_cuenta IN (6, 7) ORDER BY 1;
ROLLBACK;
-- la trampa del DDL: un CREATE (o ALTER, DROP, TRUNCATE) confirma ANTES lo que hubiera pendiente
UPDATE cuenta SET saldo = saldo + 1 WHERE id_cuenta = 6;
CREATE TABLE l8_tmp (x NUMBER);
ROLLBACK;
SELECT saldo AS saldo_6_tras_rollback FROM cuenta WHERE id_cuenta = 6;
DROP TABLE l8_tmp PURGE;
SQL
sesion DBA "/ as sysdba" <<'SQL'
COLUMN text FORMAT A70
SELECT line, RTRIM(text, CHR(10)) AS text FROM dba_source WHERE owner = 'U8' AND name = 'L8_TRANSFERIR_V1' AND line >= 6 ORDER BY line;
SQL
