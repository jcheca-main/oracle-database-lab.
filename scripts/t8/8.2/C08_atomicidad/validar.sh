#!/usr/bin/env bash
# C08 · fase 5 · validar
source "$(dirname "$0")/../../_comun.sh"
titulo "C08 · validar · una transferencia imposible y una posible"
printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (6, 7);\nCOMMIT;\n" | dba > /dev/null
sesion APP "$U8" <<'SQL' > /tmp/l8_c08.txt
EXEC l8_transferir_v1(6, 7, 1500)
SQL
grep -m1 'ORA-02290' /tmp/l8_c08.txt
if grep -q 'ORA-02290' /tmp/l8_c08.txt; then ok "la transferencia imposible devuelve el error al que llama (ORA-02290)"
else fallo "la transferencia imposible no devuelve ningún error: el procedimiento sigue tragándoselo"; fi
compara "suma de las cuentas 6 y 7 tras el fallo" "$(num "SELECT SUM(saldo) FROM u8.cuenta WHERE id_cuenta IN (6, 7);")" 2000
sesion APP "$U8" <<<"EXEC l8_transferir_v1(6, 7, 300)" > /dev/null
compara "saldo de la cuenta 6 tras transferir 300" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 6;")" 700
compara "saldo de la cuenta 7 tras transferir 300" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 7;")" 1300
