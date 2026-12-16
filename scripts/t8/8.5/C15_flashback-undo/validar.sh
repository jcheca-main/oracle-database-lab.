#!/usr/bin/env bash
# C15 · fase 5 · validar
source "$(dirname "$0")/../../_comun.sh"
titulo "C15 · validar · los movimientos de la cuenta 77 y el undo de la PDB"
compara "movimientos de la cuenta 77 (los que había antes del DELETE)" \
  "$(num "SELECT COUNT(*) FROM u8.movimiento WHERE id_cuenta = 77;")" "$(num "SELECT movimientos FROM u8.l8_c15_marca;")"
compara "undo de la PDB en UNDOTBS1" "$(num "SELECT COUNT(*) FROM v\$parameter WHERE name = 'undo_tablespace' AND UPPER(value) = 'UNDOTBS1';")" 1
compara "tablespace de prueba UNDO_L8B borrado" "$(num "SELECT COUNT(*) FROM dba_tablespaces WHERE tablespace_name = 'UNDO_L8B';")" 0
