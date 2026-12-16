#!/usr/bin/env bash
# incidente.sh · banco de incidentes del Tema 8 (Laboratorio 8): la base se rompe con TU semilla y tú la arreglas
#
#   incidente8 --lista                los 8 incidentes y los casos que los preparan
#   incidente8 --mios                 los 2 incidentes que te tocan (uno de bloqueos y otro de undo o SQL; salen de tu E0NN)
#   incidente8 INC-8NN romper         deja la base con el problema (cuentas, importes y umbrales salen de tu semilla)
#   incidente8 INC-8NN pistas         el ticket, lo que ve el usuario y por dónde empezar (sin la solución)
#   incidente8 INC-8NN verificar      cada línea dice OK o FALLO; deja la evidencia con tu cabecera
#
# «incidente8» es el alias que crea instalar.sh; sin alias: bash scripts/t8/incidente.sh ...
# Requisitos: el banco U8 (caso8 --preparar) y ESTUDIANTE="E0NN" en config/.env (o la variable ESTUDIANTE).
# Se arreglan con el playbook PB-8 (playbooks/), la caja de herramientas (t8 ...) y lo aprendido en los casos.
set -uo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)"
cd "$KIT"
source "$KIT/_comun.sh"
mkdir -p salidas
REPO="$(cd "$KIT/../.." && pwd)"
TSV="incidentes/incidentes.tsv"

estudiante() {
  local e="${ESTUDIANTE:-}"
  [ -z "$e" ] && [ -f "$REPO/config/.env" ] && e=$( set -a; . "$REPO/config/.env" > /dev/null 2>&1; printf '%s' "${ESTUDIANTE:-}" )
  printf '%s' "$e"
}
EST="$(estudiante)"
semilla() { [[ "$EST" =~ ^E([0-9]{3})$ ]] && echo $((10#${BASH_REMATCH[1]})); }
mios() {   # uno del grupo A (bloqueos) y otro del grupo B (undo y SQL): el primero de cada grupo por md5(alumno+incidente)
  for g in A B; do
    awk -F'\t' -v g="$g" '!/^#/ && $2 == g {print $1}' "$TSV" | while read -r i; do
      printf '%s %s\n' "$(printf '%s%s' "$EST" "$i" | md5sum | cut -c1-8)" "$i"; done | sort | head -1 | awk '{print $2}'
  done
}
copiar() {
  docker exec -u 0 "$CONT" bash -c 'mkdir -p /tmp/t8 && chmod 777 /tmp/t8' && docker cp "$KIT/_formato.sql" "$CONT":/tmp/t8/_formato.sql >/dev/null \
    || { echo "No puedo copiar el kit al contenedor $CONT (¿está en marcha? docker ps)"; exit 2; }
}
cabecera() {
  local bd
  bd=$(printf '%s\n' "SET HEADING OFF FEEDBACK OFF PAGESIZE 0 LINESIZE 300" \
    "SELECT 'hora=' || TO_CHAR(SYS_EXTRACT_UTC(SYSTIMESTAMP), 'YYYY-MM-DD\"T\"HH24:MI:SS\"Z\"') || ' contenedor=' || i.host_name || ' dbid=' || d.dbid || ' arranque=' || TO_CHAR(i.startup_time, 'YYYY-MM-DD\"T\"HH24:MI:SS') || ' scn=' || d.current_scn FROM v\$instance i, v\$database d;" \
    | docker exec -i -e NLS_LANG "$CONT" sqlplus -s -L / as sysdba 2> /dev/null | awk '/^hora=/ && !v {print; v=1}')
  echo "== EVIDENCIA alumno=$EST ${bd%% *} origen=t8/$1"
  echo "== EVIDENCIA ${bd#* }"
}
registrar() {  # registrar «detalle»: deja constancia de quién rompió qué, con qué semilla
  printf "DELETE FROM u8.l8_inc_registro WHERE inc = '%s' AND alumno = '%s';\nINSERT INTO u8.l8_inc_registro (inc, alumno, semilla, detalle) VALUES ('%s', '%s', %s, '%s');\nCOMMIT;\n" \
    "$INC" "$EST" "$INC" "$EST" "$S" "$1" | dba > /dev/null
}
cabecera_verificar() {
  local r
  r=$(echo "SELECT TO_CHAR(roto, 'YYYY-MM-DD HH24:MI') || ' · ' || detalle FROM u8.l8_inc_registro WHERE inc = '$INC' AND alumno = '$EST' AND semilla = $S;" | dba | head -1)
  if [ -n "$r" ] && ! echo "$r" | grep -q 'ORA-'; then ok "Incidente $INC roto para $EST (semilla $S) el $r"
  else fallo "Incidente $INC: no consta que lo rompieras tú (incidente8 $INC romper) con tu código $EST"; fi
}

uso() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
case "${1:---lista}" in
  --lista)
    printf '%-8s %-6s %-6s %s\n' "Id" "Grupo" "Casos" "Ticket"
    awk -F'\t' '!/^#/ {printf "%-8s %-6s %-6s %s\n", $1, $2, $4, $3}' "$TSV"
    echo; echo "Grupo A: bloqueos y concurrencia · Grupo B: undo y SQL · Playbook: playbooks/PB-8_concurrencia-y-undo.md · Tus 2 incidentes: incidente8 --mios"; exit 0 ;;
  --mios)
    [ -n "$(semilla)" ] || { echo "Falta tu código: ESTUDIANTE=\"E0NN\" en config/.env (o ESTUDIANTE=E0NN incidente8 --mios)"; exit 2; }
    echo "Alumno $EST (semilla $(semilla)). Tus incidentes del Laboratorio 8:"
    for i in $(mios); do awk -F'\t' -v i="$i" '$1 == i {printf "   %s  %s   (prepara: %s · %s)\n", $1, $3, $4, $5}' "$TSV"; done
    exit 0 ;;
  INC-80[1-8]) ;;
  *) uso ;;
esac
INC="$1"; FASE="${2:-}"; N="${INC#INC-}"
S="$(semilla)"; [ -n "$S" ] || { echo "Falta tu código: ESTUDIANTE=\"E0NN\" en config/.env. Sin él, el incidente no se puede personalizar."; exit 2; }
docker ps --format '{{.Names}}' 2>/dev/null | grep -x "$CONT" > /dev/null || { echo "El contenedor $CONT no está en marcha: docker start $CONT"; exit 2; }
case "$FASE" in
  pistas) sed "s/{{S}}/$S/g" "incidentes/$INC.md" | python3 -c "
import sys,re
s=int('$S'); t=sys.stdin.read()
v={'CUENTA801':100+s%50,'CTA_A':2000+2*(s%100),'CTA_B':2001+2*(s%100),'CTA803':10100+s,'MIN804':20+s%20,'CTA806':400+s%100,'LEN807':12+s%5,'VET808':'PREMIUM' if s%2==0 else 'ESTANDAR'}
print(re.sub(r'\{\{(\w+)\}\}', lambda m: str(v.get(m.group(1), m.group(0))), t), end='')" ; exit 0 ;;
  romper|verificar) ;;
  *) echo "Uso: incidente8 $INC romper | pistas | verificar"; exit 2 ;;
esac
mios | grep -x "$INC" > /dev/null || echo "   (aviso: $INC no es uno de tus 2 incidentes; puedes practicarlo, pero no cuenta: incidente8 --mios)"
echo "SELECT COUNT(*) FROM u8.l8_stock;" | dba | grep -q 'ORA-' && { echo "Falta el banco U8 del Lab 8: caso8 --preparar"; exit 2; }
copiar
# ---- valores de TU semilla
CUENTA801=$((100 + S % 50)); CTA_A=$((2000 + 2 * (S % 100))); CTA_B=$((CTA_A + 1)); CTA803=$((10100 + S)); CAFE803=$((55 + S % 40))
MIN804=$((20 + S % 20)); CTA806=$((400 + S % 100)); PAGO807=$((1 + S % 6)); LEN807=$((12 + S % 5))
if [ $((S % 2)) -eq 0 ]; then VET808=PREMIUM; ESP808=1200; else VET808=ESTANDAR; ESP808=600; fi

lote802() {   # dos transferencias cruzadas a la vez sobre CTA_A y CTA_B; devuelve su salida
  printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (%s, %s);\nCOMMIT;\n" "$CTA_A" "$CTA_B" | dba > /dev/null
  sesion_bg L1 "$U8" <<<"EXEC DBMS_APPLICATION_INFO.SET_MODULE('INC-802', 'L1')
EXEC transferir_lote($CTA_A, $CTA_B, 10)"
  espera 0.5
  sesion_bg L2 "$U8" <<<"EXEC DBMS_APPLICATION_INFO.SET_MODULE('INC-802', 'L2')
EXEC transferir_lote($CTA_B, $CTA_A, 20)"
  wait
}
informe804() { informe_y_lotes 2>&1 | grep -aE 'INFORME (OK: |FALLIDO tras )[0-9]|ORA-01555' | head -2; }
ingresos806() {
  printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta = %s;\nCOMMIT;\n" "$CTA806" | dba > /dev/null
  for i in 1 2 3; do sesion_bg "I$i" "$U8" <<<"EXEC ingresar($CTA806, 100)" > /dev/null; espera 0.3; done; wait
  echo "Tres ingresos de 100 sobre 1000 en la cuenta $CTA806: saldo $(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = $CTA806;") (debe ser 1300)"
}

hacer() {
case "$N:$FASE" in
801:romper)
  matar INC-801
  printf "ALTER SYSTEM SET max_idle_blocker_time = 0;\nUPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta = %s;\nCOMMIT;\n" "$CUENTA801" | dba > /dev/null
  app_bg INC-801 "pantalla" "UPDATE cuenta SET saldo = saldo - 1 WHERE id_cuenta = $CUENTA801;"
  espera 2
  for i in 1 2 3; do app_bg INC-801 "transferencia" "UPDATE cuenta SET saldo = saldo + 5 WHERE id_cuenta = $CUENTA801;
COMMIT;"; done
  espera 2
  registrar "cuenta $CUENTA801"
  echo "Roto: las transferencias de la cuenta $CUENTA801 no terminan." ;;
801:verificar)
  cabecera_verificar
  compara "sesiones esperando un bloqueo de fila (enq: TX)" "$(num "SELECT COUNT(*) FROM v\$session WHERE username = 'U8' AND event LIKE 'enq: TX%';")" 0
  compara "las tres transferencias de la cuenta $CUENTA801 confirmadas (saldo 1000 + 15)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = $CUENTA801;")" 1015
  m=$(num "SELECT value FROM v\$parameter WHERE name = 'max_idle_blocker_time';")
  if [ "${m:-0}" -ge 1 ] 2>/dev/null && [ "$m" -le 30 ]; then ok "prevención: MAX_IDLE_BLOCKER_TIME = $m minutos"
  else fallo "falta la prevención: MAX_IDLE_BLOCKER_TIME entre 1 y 30 minutos (ahora ${m:-?})"; fi ;;
802:romper)
  dba <<'SQL' > /dev/null
CREATE OR REPLACE PROCEDURE u8.transferir_lote (p_origen NUMBER, p_destino NUMBER, p_importe NUMBER) AS
BEGIN
  UPDATE u8.cuenta SET saldo = saldo - p_importe WHERE id_cuenta = p_origen;
  DBMS_SESSION.SLEEP(2);   -- el resto del trabajo del lote
  UPDATE u8.cuenta SET saldo = saldo + p_importe WHERE id_cuenta = p_destino;
  COMMIT;
END;
/
SQL
  lote802 | grep -aE 'ORA-00060' | head -1
  registrar "cuentas $CTA_A y $CTA_B"
  echo "Roto: el lote nocturno (U8.TRANSFERIR_LOTE) ha fallado con las cuentas $CTA_A y $CTA_B. Mira el alert log." ;;
802:verificar)
  cabecera_verificar
  o=$(lote802 2>&1)
  compara "ORA-00060 al repetir las dos transferencias cruzadas" "$(echo "$o" | grep -c 'ORA-00060')" 0
  compara "otros errores en el lote" "$(echo "$o" | grep -c 'ORA-')" 0
  compara "saldo de la cuenta $CTA_A (1000 - 10 + 20)" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = $CTA_A;")" 1010 ;;
803:romper)
  matar INC-803
  printf "DROP INDEX u8.ix_mov_cuenta;\n" | dba > /dev/null 2>&1
  for i in $(echo "SELECT index_owner || '.' || index_name FROM dba_ind_columns WHERE table_owner = 'U8' AND table_name = 'MOVIMIENTO' AND column_name = 'ID_CUENTA' AND column_position = 1;" | dba); do
    echo "DROP INDEX $i;" | dba > /dev/null 2>&1; done
  printf "DELETE FROM u8.cuenta WHERE id_cuenta = %s;\nINSERT INTO u8.cuenta (id_cuenta, id_cliente, titular, saldo, estado) VALUES (%s, 1, 'Cuenta a cerrar', 0, 'BAJA');\nCOMMIT;\n" "$CTA803" "$CTA803" | dba > /dev/null
  app_bg INC-803 "cafeteria" "INSERT INTO movimiento (id_cuenta, importe, concepto) VALUES ($CAFE803, -3, 'Cafeteria');"
  espera 2
  app_bg INC-803 "bajas" "DELETE FROM cuenta WHERE id_cuenta = $CTA803;
COMMIT;"
  espera 2
  registrar "baja de la cuenta $CTA803"
  echo "Roto: la baja de la cuenta $CTA803 no termina." ;;
803:verificar)
  cabecera_verificar
  compara "índice que empieza por MOVIMIENTO.ID_CUENTA (la FK)" "$(num "SELECT LEAST(COUNT(*), 1) FROM dba_ind_columns WHERE table_owner = 'U8' AND table_name = 'MOVIMIENTO' AND column_name = 'ID_CUENTA' AND column_position = 1;")" 1
  compara "sesiones esperando (enq: TX o TM)" "$(num "SELECT COUNT(*) FROM v\$session WHERE username = 'U8' AND event LIKE 'enq: T%';")" 0
  compara "la cuenta $CTA803 está dada de baja (borrada)" "$(num "SELECT COUNT(*) FROM u8.cuenta WHERE id_cuenta = $CTA803;")" 0 ;;
804:romper)
  undo_pequeno > /dev/null
  echo "ALTER SYSTEM SET undo_retention = 300;" | dba > /dev/null
  registrar "informes de hasta $MIN804 min"
  echo "Roto: el undo de la PDB se ha «optimizado». Los informes de cierre duran hasta $MIN804 minutos." ;;
804:verificar)
  cabecera_verificar
  r=$(informe804); echo "   $r"
  if echo "$r" | grep -q 'INFORME OK'; then ok "el informe de cierre termina con los lotes en marcha"; else fallo "el informe sigue fallando con ORA-01555"; fi
  ret=$(num "SELECT value FROM v\$parameter WHERE name = 'undo_retention';")
  if [ "${ret:-0}" -ge $((MIN804 * 60)) ] 2>/dev/null; then ok "UNDO_RETENTION = $ret s, al menos los $MIN804 min de los informes"
  else fallo "UNDO_RETENTION = ${ret:-?} s: los informes duran hasta $MIN804 min ($((MIN804 * 60)) s)"; fi
  compara "el undo de la PDB puede crecer (AUTOEXTENSIBLE)" "$(num "SELECT LEAST(COUNT(*), 1) FROM dba_data_files WHERE tablespace_name = (SELECT UPPER(value) FROM v\$parameter WHERE name = 'undo_tablespace') AND autoextensible = 'YES';")" 1 ;;
805:romper)
  undo_pequeno > /dev/null
  registrar "undo de 10 MB fijo"
  echo "Roto: la carga masiva (UPDATE movimiento SET relleno = REVERSE(relleno), en una transacción) falla." ;;
805:verificar)
  cabecera_verificar
  o=$(sesion C "$U8" <<'SQL'
UPDATE movimiento SET relleno = REVERSE(relleno);
ROLLBACK;
SQL
)
  if echo "$o" | grep -q '200000 rows updated' && ! echo "$o" | grep -q 'ORA-30036'; then ok "la carga masiva cabe en el undo"; else fallo "la carga sigue fallando: $(echo "$o" | grep -m1 -o 'ORA-[0-9]*')"; fi
  compara "el undo de la PDB puede crecer (AUTOEXTENSIBLE)" "$(num "SELECT LEAST(COUNT(*), 1) FROM dba_data_files WHERE tablespace_name = (SELECT UPPER(value) FROM v\$parameter WHERE name = 'undo_tablespace') AND autoextensible = 'YES';")" 1 ;;
806:romper)
  dba <<'SQL' > /dev/null
CREATE OR REPLACE PROCEDURE u8.ingresar (p_cuenta NUMBER, p_importe NUMBER) AS
  v_saldo NUMBER;
BEGIN
  SELECT saldo INTO v_saldo FROM u8.cuenta WHERE id_cuenta = p_cuenta;
  DBMS_SESSION.SLEEP(1);                      -- validaciones de la aplicación (antifraude, límites...)
  UPDATE u8.cuenta SET saldo = v_saldo + p_importe WHERE id_cuenta = p_cuenta;
  COMMIT;
END;
/
SQL
  ingresos806
  registrar "cuenta $CTA806"
  echo "Roto: el procedimiento U8.INGRESAR está en producción y la cuenta $CTA806 no cuadra." ;;
806:verificar)
  cabecera_verificar
  r=$(ingresos806); echo "   $r"
  compara "saldo de la cuenta $CTA806 tras tres ingresos simultáneos de 100" "$(num "SELECT saldo FROM u8.cuenta WHERE id_cuenta = $CTA806;")" 1300 ;;
807:romper)
  matar INC-807
  echo "ALTER TABLE u8.pago_pendiente MODIFY (estado VARCHAR2(10));" | dba > /dev/null 2>&1
  app_bg INC-807 "cobro" "UPDATE pago_pendiente SET estado = 'COBRANDO' WHERE id_pago = $PAGO807;"
  docker exec -i "$CONT" bash -c 'cat > /tmp/t8/mantenimiento_807.sql' <<SQL
-- mantenimiento_807.sql · ventana del sábado: ampliar PAGO_PENDIENTE.ESTADO a $LEN807 caracteres (ejecutar como U8)
ALTER TABLE pago_pendiente MODIFY (estado VARCHAR2($LEN807));
SQL
  registrar "ESTADO a VARCHAR2($LEN807)"
  echo "Roto: el script de mantenimiento /tmp/t8/mantenimiento_807.sql (dentro del contenedor) falla. Debe ampliar ESTADO a VARCHAR2($LEN807)." ;;
807:verificar)
  cabecera_verificar
  compara "PAGO_PENDIENTE.ESTADO ampliada a VARCHAR2($LEN807)" "$(num "SELECT data_length FROM dba_tab_columns WHERE owner = 'U8' AND table_name = 'PAGO_PENDIENTE' AND column_name = 'ESTADO';")" "$LEN807"
  compara "sesiones con PAGO_PENDIENTE bloqueada" "$(num "SELECT COUNT(*) FROM v\$locked_object lo JOIN dba_objects o ON o.object_id = lo.object_id WHERE o.owner = 'U8' AND o.object_name = 'PAGO_PENDIENTE';")" 0 ;;
808:romper)
  dba <<SQL > /dev/null 2>&1
DROP TABLE IF EXISTS u8.segmento_vetado PURGE;
CREATE TABLE u8.segmento_vetado (segmento VARCHAR2(10));
INSERT INTO u8.segmento_vetado VALUES ('$VET808');
INSERT INTO u8.segmento_vetado VALUES (NULL);
COMMIT;
CREATE OR REPLACE VIEW u8.v_campana AS
  SELECT id_cliente, nombre FROM u8.cliente WHERE segmento NOT IN (SELECT segmento FROM u8.segmento_vetado);
SQL
  registrar "segmento vetado $VET808"
  echo "Roto: SELECT COUNT(*) FROM u8.v_campana devuelve $(num "SELECT COUNT(*) FROM u8.v_campana;")." ;;
808:verificar)
  cabecera_verificar
  compara "clientes de la campaña (con segmento y no vetado)" "$(num "SELECT COUNT(*) FROM u8.v_campana;")" "$ESP808"
  compara "la lista de vetados sigue teniendo su NULL (no se arregla borrando datos)" "$(num "SELECT COUNT(*) FROM u8.segmento_vetado WHERE segmento IS NULL;")" 1 ;;
esac
}
out="salidas/${INC}_${FASE}.txt"
{ echo "== $INC · $FASE · alumno $EST · semilla $S"; hacer; } 2>&1 | tee "$out"
if [ -f "$REPO/config/.env" ] && [ -d "$REPO/docs" ]; then
  ev="$REPO/docs/bitacora/lab8/evidencia/incidentes"; mkdir -p "$ev"
  dest="$ev/$(date -u +%Y%m%dT%H%M%SZ)_${INC}_${FASE}.txt"
  { cabecera "${INC}_${FASE}"; cat "$out"; } > "$dest"; echo "   evidencia: ${dest#$REPO/}"
fi
[ "$FASE" = verificar ] && grep -aq '^FALLO' "$out" && { echo "!! Aún hay comprobaciones en FALLO: sigue el playbook PB-8"; exit 3; }
[ "$FASE" = romper ] && echo "   Lee el ticket:  incidente8 $INC pistas"
exit 0
