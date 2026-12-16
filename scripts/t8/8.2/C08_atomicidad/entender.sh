#!/usr/bin/env bash
# C08 · fase 2 · entender: una transferencia de 1500 desde una cuenta con 1000
source "$(dirname "$0")/../../_comun.sh"
titulo "C08 · entender · transferir 1500 de la cuenta 6 (saldo 1000) a la 7"
sesion APP "$U8" <<'SQL'
EXEC l8_transferir_v1(6, 7, 1500)
SELECT id_cuenta, saldo FROM cuenta WHERE id_cuenta IN (6, 7) ORDER BY 1;
SELECT SUM(saldo) AS suma_6_y_7 FROM cuenta WHERE id_cuenta IN (6, 7);
SQL
paso "La suma era 2000 y ahora es 3500: el banco acaba de crear 1500 euros"
