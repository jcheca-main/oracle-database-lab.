#!/usr/bin/env bash
# C04 · fase 1 · provocar: el procedimiento de ingresos LEE el saldo, hace sus comprobaciones (1 s) y ESCRIBE el
#   saldo calculado (un valor absoluto). Nadie bloquea la fila entre la lectura y la escritura.
source "$(dirname "$0")/../../_comun.sh"
titulo "C04 · provocar · el procedimiento de ingresos en producción"
sesion DBA "/ as sysdba" <<'SQL'
CREATE OR REPLACE PROCEDURE u8.l8_ingresar (p_cuenta NUMBER, p_importe NUMBER) AS
  v_saldo NUMBER;
BEGIN
  SELECT saldo INTO v_saldo FROM u8.cuenta WHERE id_cuenta = p_cuenta; -- 1) leer
  DBMS_SESSION.SLEEP(1); -- 2) antifraude
  UPDATE u8.cuenta SET saldo = v_saldo + p_importe WHERE id_cuenta = p_cuenta; -- 3) escribir
  COMMIT;
END;
/
SHOW ERRORS
SQL
paso "Siguiente fase: caso8 C04 entender"
