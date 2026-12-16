#!/usr/bin/env bash
# C12 · fase 3 · diagnosticar: sin instancia no hay vistas V$. Se lee el alert log como fichero de texto.
source "$(dirname "$0")/../../_comun.sh"
titulo "C12 · diagnosticar · las últimas líneas del alert log"
docker exec "$CONT" bash -c 'f=$(ls /opt/oracle/diag/rdbms/free/*/trace/alert_*.log | head -1); grep -aE "Shutting down|ABORT|terminating the instance|Instance terminated|Shutting down instance" "$f" | tail -4' | _marcar DBA
docker exec "$CONT" bash -c 'grep -l "pmon" /proc/[0-9]*/comm 2>/dev/null | wc -l' | sed 's/^/procesos PMON de la instancia en marcha: /' | _marcar DBA
