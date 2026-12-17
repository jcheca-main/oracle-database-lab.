#!/usr/bin/env bash
# C13 · fase 2 · entender: el cliente paga 100 € y el pago no llega
source "$(dirname "$0")/../../_comun.sh"
titulo "C13 · entender · el pago de 100 € de la 501 a la 502 con 2 € de comisión a la 503"
sesion APP "$U8" <<'SQL'
SET SERVEROUTPUT ON
EXEC l8_pagar(501, 502, 100, 503)
SELECT id_cuenta, saldo FROM cuenta WHERE id_cuenta IN (501, 502, 503) ORDER BY id_cuenta;
SQL
paso "La comisión no se pudo cobrar (CHECK saldo >= 0) y el ROLLBACK se llevó también el pago: 501 y 502 siguen en 1000"
