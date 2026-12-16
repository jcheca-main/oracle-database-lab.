#!/usr/bin/env bash
# C11 · fase 5 · validar: las mismas tres taquillas y, después, una venta que dejaría el stock en negativo
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_ventas.sh"
titulo "C11 · validar · tres taquillas a la vez con la columna RESERVABLE"
ventas > /tmp/l8_c11.txt 2>&1
grep -aE 'Elapsed|ORA-' /tmp/l8_c11.txt
lento=$(grep -a 'Elapsed' /tmp/l8_c11.txt | awk -F: '$NF+0 >= 1' | wc -l)
compara "taquillas que han esperado 1 s o más en su UPDATE" "$lento" 0
compara "esperas por bloqueo de fila durante la venta" "$(grep -ac 'enq: TX' /tmp/l8_c11.txt)" 0
compara "unidades tras vender 3 x 10" "$(num "SELECT unidades FROM u8.l8_stock WHERE id_producto = 1;")" 70
sesion APP "$U8" <<'SQL' > /tmp/l8_c11b.txt
UPDATE l8_stock SET unidades = unidades - 80 WHERE id_producto = 1;
ROLLBACK;
SQL
if grep -q 'ORA-02290' /tmp/l8_c11b.txt; then ok "vender 80 con 70 disponibles falla al instante (ORA-02290): nunca se vende de más"
else fallo "vender 80 con 70 disponibles no ha fallado"; fi
