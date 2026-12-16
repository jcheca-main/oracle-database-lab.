#!/usr/bin/env bash
# C02 · fase 5 · validar: el mismo lote cruzado, otra vez; cada línea dice OK o FALLO
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_lote.sh"
titulo "C02 · validar · repetir el lote cruzado con el procedimiento corregido"
printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (201, 202);\nCOMMIT;\nTRUNCATE TABLE u8.l8_lote;\n" | dba > /dev/null
lote > /tmp/l8_c02_validar.txt 2>&1
grep -E 'ORA-|Elapsed' /tmp/l8_c02_validar.txt | head -3
e=$(grep -c 'ORA-00060' /tmp/l8_c02_validar.txt)
compara "ORA-00060 en el lote cruzado" "$e" 0
compara "transferencias del lote con resultado OK" "$(num "SELECT COUNT(*) FROM u8.l8_lote WHERE resultado = 'OK';")" 2
compara "saldo de la cuenta 201 (1000 - 10 + 20)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 201;")" 1010
compara "saldo de la cuenta 202 (1000 + 10 - 20)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 202;")" 990
compara "el procedimiento bloquea en orden (FOR UPDATE con ORDER BY)" "$(num "SELECT COUNT(*) FROM dba_source WHERE owner = 'U8' AND name = 'L8_TRANSFERIR' AND UPPER(text) LIKE '%ORDER BY%';")" 1
