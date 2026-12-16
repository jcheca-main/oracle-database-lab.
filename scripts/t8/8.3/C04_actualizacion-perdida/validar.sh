#!/usr/bin/env bash
# C04 · fase 5 · validar: los mismos tres ingresos a la vez
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_ingresos.sh"
titulo "C04 · validar · tres ingresos de 100 a la vez, con el procedimiento corregido"
T1=$(date +%s)
ingresos > /tmp/l8_c04.txt 2>&1
T2=$(date +%s)
grep -m2 'ORA-' /tmp/l8_c04.txt
compara "saldo de la cuenta 400 tras tres ingresos de 100" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = 400;")" 1300
compara "errores en los ingresos" "$(grep -c 'ORA-' /tmp/l8_c04.txt)" 0
c=$(num "SELECT COUNT(*) FROM dba_source WHERE owner = 'U8' AND name = 'L8_INGRESAR' AND (UPPER(text) LIKE '%FOR UPDATE%' OR REPLACE(UPPER(text), ' ') LIKE '%SALDO=SALDO+%');")
if [ "${c:-0}" -ge 1 ]; then ok "L8_INGRESAR protege la lectura (FOR UPDATE) o suma en la base (saldo = saldo + x)"
else fallo "L8_INGRESAR sigue leyendo sin bloquear y escribiendo un valor calculado fuera"; fi
echo "   (los tres ingresos han tardado $((T2 - T1)) s: se serializan, unos 3 s; es el precio de la corrección)"
