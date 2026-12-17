#!/usr/bin/env bash
# C02 · fase 1 · provocar: el procedimiento de transferencias bloquea primero la cuenta de ORIGEN y luego la de
#   DESTINO. Dos transferencias cruzadas a la vez (201 -> 202 y 202 -> 201) se bloquean en orden opuesto.
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_lote.sh"
titulo "C02 · provocar · el procedimiento de producción y el lote nocturno"
dba <<'SQL' > /dev/null
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (201, 202);
COMMIT;
CREATE TABLE IF NOT EXISTS u8.l8_lote (cuando TIMESTAMP, paso VARCHAR2(20), resultado VARCHAR2(60));
TRUNCATE TABLE u8.l8_lote;
SQL
sesion DBA "/ as sysdba" <<'SQL'
CREATE OR REPLACE PROCEDURE u8.l8_transferir (p_origen NUMBER, p_destino NUMBER, p_importe NUMBER) AS
BEGIN
  UPDATE u8.cuenta SET saldo = saldo - p_importe WHERE id_cuenta = p_origen;
  DBMS_SESSION.SLEEP(2);
  UPDATE u8.cuenta SET saldo = saldo + p_importe WHERE id_cuenta = p_destino;
END;
/
SQL
paso "El lote nocturno lanza dos transferencias cruzadas a la vez"
lote
paso "Siguiente fase: caso8 C02 entender"
