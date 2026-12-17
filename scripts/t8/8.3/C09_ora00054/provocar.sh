#!/usr/bin/env bash
# C09 · fase 1 · provocar: el proceso de cobros tiene reservados los pagos 1 y 2 (SELECT ... FOR UPDATE, sin terminar)
source "$(dirname "$0")/../../_comun.sh"
titulo "C09 · provocar · el proceso de cobros reserva los pagos 1 y 2"
matar L8-C09
echo "ALTER TABLE u8.pago_pendiente MODIFY (estado VARCHAR2(10));" | dba > /dev/null 2>&1
app_bg L8-C09 "cobros" "SELECT id_pago FROM pago_pendiente WHERE id_pago IN (1, 2) FOR UPDATE;"
espera 3
paso "Siguiente fase: caso8 C09 entender"
