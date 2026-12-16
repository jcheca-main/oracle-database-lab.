#!/usr/bin/env bash
# C05 · fase 1 · provocar: «optimizan» el undo de la PDB. Pasa a ser un tablespace de 10 MB sin autoextensión.
source "$(dirname "$0")/../../_comun.sh"
titulo "C05 · provocar · un undo pequeño y fijo"
undo_pequeno
sesion DBA "/ as sysdba" <<'SQL'
SELECT name, value FROM v$parameter WHERE name IN ('undo_tablespace', 'undo_retention', 'undo_management') ORDER BY name;
SELECT tablespace_name, ROUND(bytes / 1048576) AS mb, autoextensible FROM dba_data_files WHERE tablespace_name = 'UNDO_L8';
SQL
paso "Siguiente fase: caso8 C05 entender (tarda unos 30 s)"
