#!/usr/bin/env bash
# C01 · fase 1 · provocar: Ana deja abierta la pantalla de su transferencia (UPDATE sin COMMIT) y se va.
#   Después llegan tres sesiones de la aplicación que quieren tocar la misma cuenta y se quedan esperando.
source "$(dirname "$0")/../../_comun.sh"
titulo "C01 · provocar · una sesión abandonada con una fila bloqueada y tres que esperan"
matar L8-C01
printf "ALTER SYSTEM SET max_idle_blocker_time = 0;\nUPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta = 1;\nCOMMIT;\n" | dba > /dev/null
paso "S1 (pantalla de Ana): UPDATE de la cuenta 1 sin COMMIT; el usuario se va a comer"
app_bg L8-C01 "pantalla-ana" "UPDATE cuenta SET saldo = saldo - 10 WHERE id_cuenta = 1;"
espera 3
for i in 1 2 3; do
  paso "S$((i + 1)) (transferencia $i): UPDATE de la misma cuenta 1, con COMMIT"
  app_bg L8-C01 "transferencia-$i" "UPDATE cuenta SET saldo = saldo + 5 WHERE id_cuenta = 1;
COMMIT;"
  espera 1
done
espera 2
paso "Estado: $(num "SELECT COUNT(*) FROM v\$session WHERE module = 'L8-C01' AND event LIKE 'enq: TX%';") sesiones esperando un bloqueo de fila (enq: TX)"
paso "Siguiente fase: caso8 C01 entender"
