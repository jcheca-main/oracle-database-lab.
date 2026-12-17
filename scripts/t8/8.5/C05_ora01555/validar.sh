#!/usr/bin/env bash
# C05 · fase 5 · validar: el mismo informe con los mismos lotes (unos 30 s)
source "$(dirname "$0")/../../_comun.sh"
titulo "C05 · validar · el informe y los lotes, otra vez"
informe_y_lotes > /tmp/l8_c05.txt 2>&1
grep -aE 'INFORME|ORA-01555' /tmp/l8_c05.txt | head -3
if grep -aq 'INFORME OK' /tmp/l8_c05.txt && ! grep -aq 'ORA-01555' /tmp/l8_c05.txt; then ok "el informe termina sin ORA-01555"
else fallo "el informe sigue fallando"; fi
r=$(num "SELECT value FROM v\$parameter WHERE name = 'undo_retention';")
if [ "${r:-0}" -ge 900 ] 2>/dev/null; then ok "UNDO_RETENTION = $r s (más que el informe más largo)"; else fallo "UNDO_RETENTION = ${r:-?} s"; fi
compara "el undo de la PDB puede crecer (AUTOEXTENSIBLE)" "$(num "SELECT COUNT(*) FROM dba_data_files WHERE tablespace_name = (SELECT UPPER(value) FROM v\$parameter WHERE name = 'undo_tablespace') AND autoextensible = 'YES';")" 1
