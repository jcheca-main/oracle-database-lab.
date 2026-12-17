#!/usr/bin/env bash
# C10 · fase 2 · entender: Alba y Bruno piden salir de la guardia a la vez
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_guardia.sh"
titulo "C10 · entender · los dos médicos piden salir a la vez"
salir_a_la_vez "" > /dev/null
sesion DBA "/ as sysdba" <<'SQL'
SELECT medico, de_guardia FROM u8.guardia ORDER BY medico;
SQL
paso "Cada uno vio 2 de guardia, cambió SU fila y confirmó: ninguno de guardia y ningún error (write skew)"
