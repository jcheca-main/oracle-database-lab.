#!/usr/bin/env bash
# C12 · fase 4 · solucionar: STARTUP. No hay que hacer nada más: SMON hace la recuperación de la instancia sola
#   (roll forward con el redo de los ficheros de redo en línea + roll back con el undo de lo no confirmado).
source "$(dirname "$0")/../../_comun.sh"
titulo "C12 · solucionar · arrancar la instancia y abrir las PDB"
docker exec -i -e NLS_LANG "$CONT" sqlplus -s / as sysdba <<'SQL' | _marcar DBA
SET ECHO ON
STARTUP
ALTER PLUGGABLE DATABASE ALL OPEN;
SET LINESIZE 130
COLUMN message_text FORMAT A100 WORD_WRAPPED
SELECT TO_CHAR(originating_timestamp, 'HH24:MI:SS') AS hora, message_text FROM v$diag_alert_ext
WHERE  originating_timestamp > SYSTIMESTAMP - INTERVAL '5' MINUTE AND con_id IN (0, 1)
AND   (message_text LIKE 'Beginning crash recovery%' OR message_text LIKE 'Completed crash recovery%'
       OR message_text LIKE 'Started redo application%' OR message_text LIKE 'Completed redo application%'
       OR message_text LIKE '%Crash Recovery%')
ORDER  BY originating_timestamp;
SQL
