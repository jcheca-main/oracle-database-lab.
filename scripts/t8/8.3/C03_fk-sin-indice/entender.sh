#!/usr/bin/env bash
# C03 · fase 2 · entender: lo que ve quien lleva el proceso de bajas
source "$(dirname "$0")/../../_comun.sh"
titulo "C03 · entender · la baja no termina, y la cuenta no tiene ningún movimiento"
sesion APP "$U8" <<'SQL'
SELECT COUNT(*) AS movimientos_10003 FROM movimiento WHERE id_cuenta = 10003;
SELECT action, status, event, seconds_in_wait AS seg FROM v$session WHERE module = 'L8-C03' ORDER BY action;
SQL
paso "El DELETE de una cuenta SIN hijos espera a un INSERT de OTRA cuenta (la 55): no comparten ninguna fila"
paso "Siguiente fase: caso8 C03 diagnosticar"
