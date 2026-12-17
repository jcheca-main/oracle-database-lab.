#!/usr/bin/env bash
# C03 · fase 1 · provocar: MOVIMIENTO.ID_CUENTA es clave ajena SIN índice. La cafetería apunta un movimiento de la
#   cuenta 55 (sin confirmar todavía) y, a la vez, el proceso de bajas borra la cuenta 10003, que no tiene ningún
#   movimiento. El borrado se queda esperando.
source "$(dirname "$0")/../../_comun.sh"
titulo "C03 · provocar · un INSERT en la tabla hija y un DELETE en la tabla padre"
matar L8-C03
dba <<'SQL' > /dev/null 2>&1
DROP INDEX u8.ix_mov_cuenta;
DELETE FROM u8.cuenta WHERE id_cuenta = 10003;
INSERT INTO u8.cuenta (id_cuenta, id_cliente, titular, saldo, estado) VALUES (10003, 1, 'Cuenta a cerrar', 0, 'BAJA');
COMMIT;
SQL
paso "S1 (cafetería): INSERT de un movimiento de la cuenta 55, aún sin COMMIT"
app_bg L8-C03 "cafeteria" "INSERT INTO movimiento (id_cuenta, importe, concepto) VALUES (55, -3, 'Cafeteria');"
espera 2
paso "S2 (proceso de bajas): DELETE de la cuenta 10003 (0 movimientos)"
app_bg L8-C03 "bajas" "DELETE FROM cuenta WHERE id_cuenta = 10003;
COMMIT;"
espera 3
paso "Estado: $(num "SELECT COUNT(*) FROM v\$session WHERE module = 'L8-C03' AND event LIKE 'enq: T%';") sesión(es) esperando"
paso "Siguiente fase: caso8 C03 entender"
