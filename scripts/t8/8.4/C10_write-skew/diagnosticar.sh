#!/usr/bin/env bash
# C10 · fase 3 · diagnosticar: ¿lo arregla SERIALIZABLE? No: el aislamiento de Oracle es de instantánea
#   (snapshot isolation) y solo detecta que dos transacciones cambian LA MISMA fila (ORA-08177).
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_guardia.sh"
titulo "C10 · diagnosticar · 1) el mismo caso con SERIALIZABLE"
salir_a_la_vez "SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;" > /dev/null
sesion DBA "/ as sysdba" <<'SQL'
SELECT medico, de_guardia FROM u8.guardia ORDER BY medico;
SQL
titulo "C10 · diagnosticar · 2) lo que SERIALIZABLE sí detecta: la MISMA fila cambiada por otro después de empezar"
printf "UPDATE u8.guardia SET de_guardia = 'S';\nCOMMIT;\n" | dba > /dev/null
sesion_bg S1 "$U8" <<'SQL'
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT de_guardia FROM guardia WHERE medico = 'ALBA';
EXEC DBMS_SESSION.SLEEP(3)
UPDATE guardia SET de_guardia = 'N' WHERE medico = 'ALBA';
ROLLBACK;
SQL
espera 1
sesion S2 "$U8" <<'SQL'
UPDATE guardia SET de_guardia = 'S' WHERE medico = 'ALBA';
COMMIT;
SQL
wait
