#!/usr/bin/env bash
# C13 · fase 5 · validar: el mismo pago con la comisión imposible, con el procedimiento corregido
source "$(dirname "$0")/../../_comun.sh"
titulo "C13 · validar · el pago de 100 € con la comisión a la 503 (a cero)"
printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (501, 502);\nUPDATE u8.cuenta SET saldo = 0 WHERE id_cuenta = 503;\nDELETE FROM u8.pago_pendiente WHERE estado = 'COMISION';\nCOMMIT;\n" | dba > /dev/null
sesion APP "$U8" <<'SQL'
SET SERVEROUTPUT ON
EXEC l8_pagar(501, 502, 100, 503)
SQL
compara "saldo de la 501 (1000 - 100)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 501;")" 900
compara "saldo de la 502 (1000 + 100)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 502;")" 1100
compara "saldo de la 503 (la comisión no se cobra)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 503;")" 0
compara "comisiones pendientes registradas" "$(num "SELECT COUNT(*) FROM u8.pago_pendiente WHERE estado = 'COMISION';")" 1
compara "L8_PAGAR usa SAVEPOINT" "$(num "SELECT COUNT(*) FROM dba_source WHERE owner = 'U8' AND name = 'L8_PAGAR' AND UPPER(text) LIKE '%SAVEPOINT%';")" 2
