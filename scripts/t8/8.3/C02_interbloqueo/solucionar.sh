#!/usr/bin/env bash
# C02 · fase 4 · solucionar: bloquear SIEMPRE en el mismo orden (de menor a mayor id_cuenta) antes de modificar.
#   Así dos transferencias cruzadas solo se esperan una a otra unos segundos: nunca forman un ciclo.
source "$(dirname "$0")/../../_comun.sh"
titulo "C02 · solucionar · el mismo orden de bloqueo para todos"
sesion DBA "/ as sysdba" <<'SQL'
CREATE OR REPLACE PROCEDURE u8.l8_transferir (p_origen NUMBER, p_destino NUMBER, p_importe NUMBER) AS
  CURSOR c IS SELECT id_cuenta FROM u8.cuenta
              WHERE id_cuenta IN (p_origen, p_destino) ORDER BY id_cuenta FOR UPDATE;   -- orden fijo: menor id primero
BEGIN
  FOR r IN c LOOP NULL; END LOOP;                                                -- las dos filas, en orden
  UPDATE u8.cuenta SET saldo = saldo - p_importe WHERE id_cuenta = p_origen;
  DBMS_SESSION.SLEEP(2);
  UPDATE u8.cuenta SET saldo = saldo + p_importe WHERE id_cuenta = p_destino;
END;
/
SHOW ERRORS
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (201, 202);
COMMIT;
SQL
paso "Las transferencias que falló el lote se repiten en validar"
