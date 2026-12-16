#!/usr/bin/env bash
# C14 · fase 5 · validar: el informe con READ ONLY y el ingreso de 500 € a la vez
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_cuadre.sh"
titulo "C14 · validar · el informe READ ONLY con el ingreso de 500 € a la vez"
primera=$(grep -m1 "^SET TRANSACTION" "$(dirname "$0")/informe_cuadre.sql")
compara "el informe empieza con SET TRANSACTION READ ONLY" "$primera" "SET TRANSACTION READ ONLY;"
cuadre "$primera" > /tmp/l8_c14.txt 2>&1
grep -a "DIFERENCIA=\|ORA-" /tmp/l8_c14.txt
d=$(grep -ao 'DIFERENCIA=-\?[0-9]*' /tmp/l8_c14.txt | tail -1 | cut -d= -f2)
compara "diferencia entre las dos sumas del informe" "${d:-?}" 0
compara "el ingreso de 500 € quedó confirmado (saldo de la cuenta 1)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 1;")" 1500
compara "sesiones esperando un bloqueo" "$(num "SELECT COUNT(*) FROM v\$session WHERE username = 'U8' AND event LIKE 'enq:%';")" 0
