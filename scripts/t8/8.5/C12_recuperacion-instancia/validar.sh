#!/usr/bin/env bash
# C12 · fase 5 · validar
source "$(dirname "$0")/../../_comun.sh"
titulo "C12 · validar · ¿qué sobrevivió?"
compara "FREEPDB1 abierta" "$(echo "SELECT open_mode FROM v\$pdbs WHERE name = 'FREEPDB1';" | dba | tr -d ' ')" "READWRITE"
compara "cuenta 1 (confirmada antes de la caída)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 1;")" 1111
compara "cuenta 2 (NO confirmada: se deshizo)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 2;")" 1000
c=$(docker exec -i "$CONT" sqlplus -s / as sysdba <<'SQL' | tr -d ' \t\r' | grep -E '^[0-9]+$' | head -1
SET HEADING OFF FEEDBACK OFF
SELECT COUNT(*) FROM v$diag_alert_ext WHERE message_text LIKE 'Completed crash recovery%' AND originating_timestamp > SYSTIMESTAMP - INTERVAL '30' MINUTE;
SQL
)
if [ "${c:-0}" -ge 1 ]; then ok "el alert log registra la recuperación de la instancia (Completed crash recovery)"
else fallo "no hay «Completed crash recovery» en el alert log de los últimos 30 minutos"; fi
