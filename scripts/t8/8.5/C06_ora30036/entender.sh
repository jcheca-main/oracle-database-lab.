#!/usr/bin/env bash
# C06 · fase 2 · entender: la carga masiva reescribe las 200 000 filas de MOVIMIENTO en UNA transacción
source "$(dirname "$0")/../../_comun.sh"
titulo "C06 · entender · la carga masiva, en una sola transacción"
sesion APP "$U8" <<'SQL'
EXEC DBMS_APPLICATION_INFO.SET_MODULE('L8-C06', 'carga masiva')
SET TIMING ON
UPDATE movimiento SET relleno = REVERSE(relleno);
SET TIMING OFF
ROLLBACK;
SQL
paso "La sentencia falla y se deshace entera (atomicidad de sentencia): no queda nada a medias"
