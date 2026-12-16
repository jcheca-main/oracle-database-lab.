#!/usr/bin/env bash
# C04 · fase 4 · solucionar: cura pesimista. La lectura bloquea la fila (SELECT ... FOR UPDATE) hasta el COMMIT:
#   el segundo ingreso espera al primero y lee el saldo ya actualizado. (La alternativa sin lectura previa es
#   UPDATE ... SET saldo = saldo + p_importe; la optimista, una columna VERSION: PPTX de la Unidad 8, anexo D.2, diap. 103.)
source "$(dirname "$0")/../../_comun.sh"
titulo "C04 · solucionar · leer bloqueando lo que se va a escribir"
sesion DBA "/ as sysdba" <<'SQL'
CREATE OR REPLACE PROCEDURE u8.l8_ingresar (p_cuenta NUMBER, p_importe NUMBER) AS
  v_saldo NUMBER;
BEGIN
  SELECT saldo INTO v_saldo FROM u8.cuenta WHERE id_cuenta = p_cuenta FOR UPDATE; -- 1) leer y bloquear
  DBMS_SESSION.SLEEP(1);                                                          -- 2) comprobaciones
  UPDATE u8.cuenta SET saldo = v_saldo + p_importe WHERE id_cuenta = p_cuenta;     -- 3) escribir
  COMMIT;                                                                          -- libera la fila
END;
/
SHOW ERRORS
SQL
