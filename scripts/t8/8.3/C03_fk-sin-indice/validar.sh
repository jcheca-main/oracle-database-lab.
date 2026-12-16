#!/usr/bin/env bash
# C03 · fase 5 · validar: repetir la situación (INSERT sin confirmar en la hija + DELETE en la padre) con el índice
source "$(dirname "$0")/../../_comun.sh"
titulo "C03 · validar · la misma situación con la FK indexada"
compara "índice que empieza por MOVIMIENTO.ID_CUENTA" "$(num "SELECT COUNT(*) FROM dba_ind_columns WHERE table_owner = 'U8' AND table_name = 'MOVIMIENTO' AND column_name = 'ID_CUENTA' AND column_position = 1;")" 1
matar L8-C03V
printf "DELETE FROM u8.cuenta WHERE id_cuenta = 10003;\nINSERT INTO u8.cuenta (id_cuenta, id_cliente, titular, saldo, estado) VALUES (10003, 1, 'Cuenta a cerrar', 0, 'BAJA');\nCOMMIT;\n" | dba > /dev/null
app_bg L8-C03V "cafeteria" "INSERT INTO movimiento (id_cuenta, importe, concepto) VALUES (55, -3, 'Cafeteria');"
espera 2
sesion APP "$U8" <<'SQL' > /tmp/l8_c03.txt
SET TIMING ON
DELETE FROM cuenta WHERE id_cuenta = 10003;
SET TIMING OFF
ROLLBACK;
SQL
grep -E 'Elapsed|ORA-' /tmp/l8_c03.txt
cs=$(grep -m1 'Elapsed' /tmp/l8_c03.txt | awk -F: '{print int($NF)}')
if [ -n "$cs" ] && [ "$cs" -lt 1 ]; then ok "el DELETE de la cuenta sin hijos termina al instante con un INSERT abierto en la hija"
else fallo "el DELETE ha tardado (${cs:-?} s): sigue esperando a la tabla hija"; fi
compara "sesiones esperando un bloqueo TM o TX" "$(num "SELECT COUNT(*) FROM v\$session WHERE username = 'U8' AND event LIKE 'enq: T%';")" 0
matar L8-C03V
