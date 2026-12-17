#!/usr/bin/env bash
# C01 · fase 2 · entender: lo que ve el usuario. Una cuarta transferencia no espera indefinidamente:
#   la aplicación usa SELECT ... FOR UPDATE WAIT 5 y recibe ORA-00054 al cabo de 5 s (con ORA-40097, que da el XID del bloqueador).
source "$(dirname "$0")/../../_comun.sh"
titulo "C01 · entender · la aplicación intenta reservar la cuenta 1 con un límite de 5 s"
sesion APP "$U8" <<'SQL'
SET TIMING ON
SELECT id_cuenta, saldo FROM cuenta WHERE id_cuenta = 1 FOR UPDATE WAIT 5;
SET TIMING OFF
-- lo que el usuario sí puede ver (leer no espera): el saldo confirmado
SELECT id_cuenta, titular, saldo FROM cuenta WHERE id_cuenta = 1;
ROLLBACK;
SQL
paso "La lectura no espera (MVCC) y devuelve el saldo confirmado; la escritura espera o, con WAIT n, falla con ORA-00054 + ORA-40097 (26ai; antes, ORA-30006)"
paso "Siguiente fase: caso8 C01 diagnosticar   (o la caja de herramientas: t8 bloqueos)"
