#!/usr/bin/env bash
# C10 · fase 5 · validar
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_guardia.sh"
titulo "C10 · validar · los dos médicos piden salir a la vez, con el procedimiento corregido"
salir_a_la_vez "" > /tmp/l8_c10.txt 2>&1
grep -m2 'ORA-' /tmp/l8_c10.txt
compara "médicos de guardia tras las dos peticiones" "$(num "SELECT COUNT(*) FROM u8.guardia WHERE de_guardia = 'S';")" 1
