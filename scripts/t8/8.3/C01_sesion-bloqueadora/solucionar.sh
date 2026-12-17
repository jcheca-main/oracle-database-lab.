#!/usr/bin/env bash
# C01 · fase 4 · solucionar: (1) lo urgente, terminar la sesión bloqueadora con KILL SESSION (su transacción se
#   deshace y las que esperan siguen); (2) la prevención de 26ai, MAX_IDLE_BLOCKER_TIME: Oracle termina sola la
#   sesión INACTIVA que bloquea a otra durante más de N minutos.
source "$(dirname "$0")/../../_comun.sh"
titulo "C01 · solucionar · terminar al bloqueador y prevenir que se repita"
sesion DBA "/ as sysdba" <<'SQL'
-- 1) el bloqueador: el SID y SERIAL# que BLOCKING_SESSION señala (siempre los dos: el SID se reutiliza)
COLUMN orden FORMAT A62
SELECT 'ALTER SYSTEM KILL SESSION ''' || sid || ',' || serial# || ''' IMMEDIATE;' AS orden
FROM   v$session WHERE sid IN (SELECT blocking_session FROM v$session WHERE module = 'L8-C01');
DECLARE v VARCHAR2(200);
BEGIN
  FOR s IN (SELECT sid, serial# FROM v$session WHERE sid IN (SELECT blocking_session FROM v$session WHERE module = 'L8-C01')) LOOP
    v := 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.serial# || ''' IMMEDIATE';
    EXECUTE IMMEDIATE v;
    DBMS_OUTPUT.PUT_LINE('ejecutado: ' || v);
  END LOOP;
END;
/
EXEC DBMS_SESSION.SLEEP(3)
SELECT action, status, event FROM v$session WHERE module = 'L8-C01' ORDER BY action;
-- 2) prevención (26ai): una sesión inactiva que bloquea más de 5 minutos se termina sola
ALTER SYSTEM SET max_idle_blocker_time = 5;
SELECT name, value FROM v$parameter WHERE name = 'max_idle_blocker_time';
SQL
paso "Las transferencias que esperaban ya han confirmado; la de Ana (-10) se ha deshecho: se lo dices a Ana"
