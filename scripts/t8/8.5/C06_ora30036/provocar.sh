#!/usr/bin/env bash
# C06 · fase 1 · provocar: el mismo undo «optimizado» de C05: 10 MB sin autoextensión
source "$(dirname "$0")/../../_comun.sh"
titulo "C06 · provocar · un undo pequeño y fijo"
undo_pequeno
sesion DBA "/ as sysdba" <<'SQL'
SELECT tablespace_name, ROUND(bytes / 1048576) AS mb, autoextensible FROM dba_data_files WHERE tablespace_name = 'UNDO_L8';
SQL
paso "Siguiente fase: caso8 C06 entender"
