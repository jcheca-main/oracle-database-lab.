#!/usr/bin/env bash
# C04 · fase 2 · entender: tres clientes ingresan 100 a la vez en la cuenta 400 (saldo inicial 1000)
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_ingresos.sh"
titulo "C04 · entender · tres ingresos de 100 a la vez"
ingresos
sesion APP "$U8" <<'SQL'
SELECT id_cuenta, saldo, 1300 AS saldo_esperado FROM cuenta WHERE id_cuenta = 400;
SQL
paso "Ningún error, ninguna espera... y faltan ingresos: es una ACTUALIZACIÓN PERDIDA (lost update)"
