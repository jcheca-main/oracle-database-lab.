# _comun.sh · funciones del kit t8 (Laboratorio 8 · Tema 8) para los pasos .sh
#   (se carga con: source "$(dirname "$0")/../../_comun.sh")
# Cada línea de salida lleva el segundo en que se produjo (desde el inicio del paso) y la sesión que la produjo
# (S1, S2, DBA, APP...). Así la salida se lee como una línea de tiempo: qué pasa a la vez en cada sesión.
CONT="${CONT_NAME:-oralab-26ai}"
PWD_DEMO='Demo_U8#2026x'          # la misma que DEFINE PWD_DEMO en _formato.sql (cuenta U8, solo para el aula)
U8="u8/\"${PWD_DEMO}\"@//localhost:1521/freepdb1"
export NLS_LANG=AMERICAN_AMERICA.AL32UTF8
T0=$(date +%s%N)
N_SES=0

_t()     { awk -v a="$T0" -v b="$(date +%s%N)" 'BEGIN { printf "%5.1f", (b - a) / 1e9 }'; }
titulo() { printf '\n==================== %s ====================\n' "$*"; }
paso()   { printf '%s       -- %s\n' "$(_t)" "$*"; }
espera() { sleep "$1"; }

_marcar() {
  local etq="$1" l
  grep -avE --line-buffered '^(SQL\*Plus: Release|Version [0-9]|Copyright \(c\)|Connected to:|Oracle AI Database|Last Successful login time|[A-Z0-9_]*> ?Disconnected from|Disconnected from|SQL> EXIT$|SQL> SET ECHO OFF FEEDBACK OFF$)' \
  | while IFS= read -r l; do
      [ -z "${l// /}" ] && continue
      printf '%s  %-3s | %s\n' "$(_t)" "$etq" "$l"
    done
}
# sesion ETQ "conexión" <<'SQL' ... SQL       (en primer plano)
# sesion_bg ETQ "conexión" <<'SQL' ... SQL    (en segundo plano: luego, «wait»)
#   La conexión es "/ as sysdba" (el DBA, ya dentro de FREEPDB1) o "$U8" (una sesión de la aplicación).
_prep() {
  N_SES=$((N_SES + 1)); local f="/tmp/t8/_ses_$$_${N_SES}.sql"
  { docker exec "$CONT" sed 's/^SET SQLPROMPT .*/SET SQLPROMPT "SQL> "/' /tmp/t8/_formato.sql
    [ "$2" = "/ as sysdba" ] && printf 'SET ECHO OFF FEEDBACK OFF\nALTER SESSION SET CONTAINER = FREEPDB1;\nSET ECHO ON FEEDBACK ON\n'
    cat; echo "EXIT"; } | docker exec -i "$CONT" bash -c "cat > $f"
  echo "$f"
}
sesion()    { local f; f=$(_prep "$1" "$2"); docker exec -e NLS_LANG "$CONT" sqlplus -L "$2" @"$f" 2>&1 | _marcar "$1"; }
sesion_bg() { local f; f=$(_prep "$1" "$2"); { docker exec -e NLS_LANG "$CONT" sqlplus -L "$2" @"$f" 2>&1 | _marcar "$1"; } & }

# dba <<'SQL' ... SQL   · bloque corto como SYSDBA en FREEPDB1, sin eco ni cabeceras (para preparar o medir)
dba() { { echo "SET HEADING OFF FEEDBACK OFF PAGESIZE 0 LINESIZE 200 VERIFY OFF"; echo "ALTER SESSION SET CONTAINER = FREEPDB1;"; cat; echo "EXIT"; } \
        | docker exec -i -e NLS_LANG "$CONT" sqlplus -s -L / as sysdba 2>&1 | tr -d '\r' | grep -av '^\s*$' | grep -av '^Session altered'; }
# num "SELECT ..."  · un número (o ERR si la consulta falla)
num() { local o; o=$(echo "$1" | dba); if echo "$o" | grep -q 'ORA-'; then echo ERR; else echo "$o" | tr -d ' \t' | grep -E '^-?[0-9]+$' | head -1; fi; }

# app_bg MÓDULO ACCIÓN "SQL"  · una sesión de la aplicación que ejecuta el SQL y se queda viva (sin confirmar)
#   en segundo plano, como el usuario que deja la pantalla abierta. Se reconoce por MODULE en V$SESSION.
app_bg() {
  local f="/tmp/t8/_app_$1_$RANDOM.sql"
  printf "SET ECHO OFF FEEDBACK OFF\nEXEC DBMS_APPLICATION_INFO.SET_MODULE('%s', '%s')\n%s\nHOST sleep 3600\nEXIT\n" "$1" "$2" "$3" \
    | docker exec -i "$CONT" bash -c "cat > $f"
  docker exec -d "$CONT" bash -c "sqlplus -s -L $U8 @$f > /dev/null 2>&1"
}
# matar MÓDULO  · termina (KILL SESSION IMMEDIATE) todas las sesiones de ese módulo
matar() {
  dba <<SQL > /dev/null 2>&1
BEGIN FOR s IN (SELECT sid, serial# FROM v\$session WHERE module = '$1') LOOP
  BEGIN EXECUTE IMMEDIATE 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.serial# || ''' IMMEDIATE';
  EXCEPTION WHEN OTHERS THEN NULL; END;
END LOOP; END;
/
SQL
  sleep 2
}
ok()    { echo "OK    $*"; }
fallo() { echo "FALLO $*"; }
compara() { if [ "$2" = "$3" ]; then ok "$1 ($2)"; else fallo "$1: hay '$2', se esperaba '$3'"; fi; }

# undo_pequeno · un tablespace de undo de 10 MB SIN autoextensión como undo de la PDB (casos C05 y C06)
undo_pequeno() {
  dba <<'SQL'
ALTER SYSTEM SET undo_tablespace = UNDOTBS1;
ALTER SYSTEM SET undo_retention = 900;
BEGIN FOR t IN (SELECT 1 FROM dba_tablespaces WHERE tablespace_name = 'UNDO_L8') LOOP
  EXECUTE IMMEDIATE 'DROP TABLESPACE undo_l8 INCLUDING CONTENTS AND DATAFILES'; END LOOP;
EXCEPTION WHEN OTHERS THEN NULL; END;
/
CREATE UNDO TABLESPACE undo_l8 DATAFILE 'undo_l8_01.dbf' SIZE 10M AUTOEXTEND OFF;
ALTER SYSTEM SET undo_tablespace = undo_l8;
SQL
}
# undo_normal · vuelve a UNDOTBS1 y borra UNDO_L8 (reintenta: sus segmentos tardan unos segundos en quedar libres)
undo_normal() {
  dba <<'SQL'
ALTER SYSTEM SET undo_tablespace = UNDOTBS1;
ALTER SYSTEM SET undo_retention = 900;
DECLARE n PLS_INTEGER := 0;
BEGIN
  LOOP
    BEGIN
      FOR t IN (SELECT 1 FROM dba_tablespaces WHERE tablespace_name = 'UNDO_L8') LOOP
        EXECUTE IMMEDIATE 'DROP TABLESPACE undo_l8 INCLUDING CONTENTS AND DATAFILES'; END LOOP;
      EXIT;
    EXCEPTION WHEN OTHERS THEN n := n + 1; EXIT WHEN n > 20; DBMS_SESSION.SLEEP(3); END;
  END LOOP;
END;
/
SELECT 'undo_tablespace = ' || value FROM v$parameter WHERE name = 'undo_tablespace';
SQL
}
# informe_y_lotes · el informe lento (R: abre el cursor, lee una fila, espera 20 s y sigue) y, a la vez, la
#   actualización por lotes de 1000 filas con COMMIT en cada lote (W). Lo usan C05 entender y validar.
informe_y_lotes() {
  sesion_bg R "$U8" <<'SQL'
SET TIMING ON
DECLARE CURSOR c IS SELECT id_mov, importe FROM movimiento; v NUMBER; w NUMBER; n NUMBER := 0;
BEGIN
  DBMS_APPLICATION_INFO.SET_MODULE('L8-C05', 'informe cierre');
  OPEN c; FETCH c INTO v, w; n := 1; DBMS_SESSION.SLEEP(20);
  LOOP FETCH c INTO v, w; EXIT WHEN c%NOTFOUND; n := n + 1; END LOOP; CLOSE c;
  DBMS_OUTPUT.PUT_LINE('INFORME OK: ' || n || ' filas leídas');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('INFORME FALLIDO tras ' || n || ' filas'); RAISE;
END;
/
SQL
  espera 2
  sesion W "$U8" <<'SQL'
SET TIMING ON
BEGIN
  DBMS_APPLICATION_INFO.SET_MODULE('L8-C05', 'lotes');
  FOR i IN 0 .. 199 LOOP
    UPDATE movimiento SET relleno = REVERSE(relleno) WHERE id_mov BETWEEN i * 1000 + 1 AND (i + 1) * 1000;
    COMMIT;
  END LOOP;
END;
/
SQL
  wait
}
