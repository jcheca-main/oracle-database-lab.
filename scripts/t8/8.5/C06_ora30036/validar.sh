#!/usr/bin/env bash
# C06 · fase 5 · validar: la misma carga, midiendo cuánto undo necesita
source "$(dirname "$0")/../../_comun.sh"
titulo "C06 · validar · la carga masiva otra vez"
sesion APP "$U8" <<'SQL' > /tmp/l8_c06.txt
SET TIMING ON
UPDATE movimiento SET relleno = REVERSE(relleno);
SELECT t.used_ublk, ROUND(t.used_ublk * 8 / 1024, 1) AS undo_mb FROM v$transaction t JOIN v$session s ON s.taddr = t.addr
WHERE s.sid = SYS_CONTEXT('USERENV', 'SID');
ROLLBACK;
SQL
grep -aE 'rows updated|ORA-30036|^ *[0-9.]+ +[A-Z]+ +\| +[0-9]+ +[0-9.]+$' /tmp/l8_c06.txt
if grep -aq '200000 rows updated' /tmp/l8_c06.txt && ! grep -aq 'ORA-30036' /tmp/l8_c06.txt; then ok "la carga de 200000 filas cabe en el undo"
else fallo "la carga sigue sin caber en el undo"; fi
mb=$(grep -aE '\| +[0-9]+ +[0-9.]+$' /tmp/l8_c06.txt | tail -1 | awk '{print $NF}')
echo "   undo usado por la carga: ${mb:-?} MB"
compara "el undo de la PDB puede crecer (AUTOEXTENSIBLE)" "$(num "SELECT COUNT(*) FROM dba_data_files WHERE tablespace_name = (SELECT UPPER(value) FROM v\$parameter WHERE name = 'undo_tablespace') AND autoextensible = 'YES';")" 1
