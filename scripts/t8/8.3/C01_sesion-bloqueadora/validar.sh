#!/usr/bin/env bash
# C01 · fase 5 · validar: cada línea dice OK o FALLO
source "$(dirname "$0")/../../_comun.sh"
titulo "C01 · validar"
n=$(num "SELECT COUNT(*) FROM v\$session WHERE module = 'L8-C01' AND event LIKE 'enq: TX%';")
compara "sesiones de C01 esperando un bloqueo de fila" "$n" 0
b=$(num "SELECT COUNT(*) FROM v\$session WHERE module = 'L8-C01' AND action = 'pantalla-ana';")
compara "sesión bloqueadora de Ana terminada" "$b" 0
s=$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 1;")
compara "saldo de la cuenta 1 (1000 + 3 transferencias de 5; el -10 de Ana se deshizo)" "$s" 1015
m=$(num "SELECT value FROM v\$parameter WHERE name = 'max_idle_blocker_time';")
if [ "${m:-0}" -ge 1 ] 2>/dev/null && [ "$m" -le 30 ]; then ok "MAX_IDLE_BLOCKER_TIME = $m minutos (prevención activa)"
else fallo "MAX_IDLE_BLOCKER_TIME = ${m:-?}: se espera entre 1 y 30 minutos"; fi
