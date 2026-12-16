#!/usr/bin/env bash
# t8.sh · la caja de herramientas de concurrencia y undo del Tema 8 (la que usan los casos, el playbook y los incidentes)
#
#   t8 bloqueos                 el árbol de bloqueos: quién espera, a quién, en qué objeto, y la orden KILL     (PB-8, paso 1-4)
#   t8 locks [TABLA]            bloqueos TX y TM de las sesiones de usuario (modos LMODE/REQUEST)
#   t8 transacciones            transacciones abiertas: desde cuándo y cuánto undo llevan                       (paso 5)
#   t8 matar SID                termina la sesión SID (busca su SERIAL#); su transacción se deshace
#   t8 interbloqueo             el último ORA-00060 y su Deadlock graph, leído de la traza
#   t8 alert [min] [texto]      el alert log desde SQL (por defecto: los ORA- de los últimos 60 min)
#   t8 undo                     undo de la PDB: parámetros, ficheros, extensiones por estado, V$UNDOSTAT
#   t8 fk [ESQUEMA]             claves ajenas sin índice (por defecto U8) y el CREATE INDEX que falta
#   t8 parametros               los parámetros de concurrencia, undo y recuperación
#   t8 fra [--liberar]          ocupación de la FRA (archivelogs del Lab 5)
#
# «t8» es el alias que crea instalar.sh; sin alias: bash scripts/t8/t8.sh ...
set -uo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)"
cd "$KIT"
CONT="${CONT_NAME:-oralab-26ai}"
export NLS_LANG=AMERICAN_AMERICA.AL32UTF8
docker ps --format '{{.Names}}' 2>/dev/null | grep -x "$CONT" > /dev/null || { echo "El contenedor $CONT no está en marcha: docker start $CONT"; exit 2; }
copiar() {
  docker exec -u 0 "$CONT" bash -c 'mkdir -p /tmp/t8 && chmod 777 /tmp/t8' && docker cp "$KIT/_formato.sql" "$CONT":/tmp/t8/_formato.sql >/dev/null \
    && docker cp "$KIT/herramientas" "$CONT":/tmp/t8/ >/dev/null && docker exec -u 0 "$CONT" chmod -R a+rwX /tmp/t8/herramientas
}
herr() { local f="$1"; shift; copiar
  docker exec -e NLS_LANG -w /tmp/t8/herramientas "$CONT" sqlplus -s -L / as sysdba @"$f" "$@" < /dev/null 2>&1 \
    | grep -avE '^(SQL\*Plus|Version|Copyright|Connected|Session altered|Disconnected)' | cat -s; }
dba() { { echo "SET HEADING OFF FEEDBACK OFF PAGESIZE 0 LINESIZE 200"; echo "ALTER SESSION SET CONTAINER = FREEPDB1;"; cat; echo "EXIT"; } \
        | docker exec -i -e NLS_LANG "$CONT" sqlplus -s -L / as sysdba 2>&1 | tr -d '\r' | grep -av '^\s*$' | grep -av '^Session altered'; }
orden="${1:-}"; shift || true
case "$orden" in
  bloqueos)      herr bloqueos.sql ;;
  locks)         herr locks.sql "${1:--}" ;;
  transacciones) herr transacciones.sql ;;
  interbloqueo)  herr interbloqueo.sql ;;
  alert)         herr alert.sql "${1:-60}" "${2:-ORA-}" ;;
  undo)          herr undo.sql ;;
  fk)            herr fk.sql "${1:-U8}" ;;
  parametros)    herr parametros.sql ;;
  matar)
    [[ "${1:-}" =~ ^[0-9]+$ ]] || { echo "Uso: t8 matar SID   (el SID sale de: t8 bloqueos)"; exit 2; }
    dba <<SQL
SET SERVEROUTPUT ON
DECLARE n PLS_INTEGER := 0;
BEGIN
  FOR s IN (SELECT sid, serial#, username, module, action FROM v\$session WHERE sid = $1 AND type = 'USER') LOOP
    EXECUTE IMMEDIATE 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.serial# || ''' IMMEDIATE';
    DBMS_OUTPUT.PUT_LINE('Terminada la sesión ' || s.sid || ',' || s.serial# || ' (' || s.username || ' · ' || s.module || ' · ' || s.action || '). Su transacción se deshace.');
    n := n + 1;
  END LOOP;
  IF n = 0 THEN DBMS_OUTPUT.PUT_LINE('No hay ninguna sesión de usuario con SID $1'); END IF;
END;
/
SQL
    ;;
  fra)
    printf "SET HEADING ON LINESIZE 120\nSELECT ROUND(space_limit/1048576) AS limite_mb, ROUND(space_used/1048576) AS usado_mb, ROUND(100*space_used/NULLIF(space_limit,0),1) AS pct FROM v\$recovery_file_dest;\n" | dba
    if [ "${1:-}" = "--liberar" ]; then
      echo "Borrando archivelogs de más de 1 hora (solo en el contenedor del aula: en producción se respaldan antes con RMAN)."
      printf "CROSSCHECK ARCHIVELOG ALL;\nDELETE NOPROMPT ARCHIVELOG ALL COMPLETED BEFORE 'SYSDATE-1/24';\nEXIT\n" \
        | docker exec -i "$CONT" rman target / 2>&1 | grep -aE 'deleted|Deleted|RMAN-|ORA-' | tail -5
      printf "SELECT 'FRA usada: ' || ROUND(100*space_used/NULLIF(space_limit,0),1) || ' %%' FROM v\$recovery_file_dest;\n" | dba
    fi ;;
  *) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
