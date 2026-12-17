#!/usr/bin/env bash
# scripts/lab8/09-verificacion-final.sh — comprobación automática del estado final del Lab 8 (Tema 8, Concurrencia y undo)
# Uso: bash scripts/lab8/09-verificacion-final.sh      (desde la raíz del repositorio, al terminar la Parte E)
# Es la misma comprobación que hace el docente. Sale con el número de fallos.
set -uo pipefail
CONT="${CONT_NAME:-oralab-26ai}"
EVID="docs/bitacora/lab8/evidencia"
KIT="scripts/t8"
FASES="provocar entender diagnosticar solucionar validar observar"
fallos=0
ok()    { printf '  [OK]    %s\n' "$1"; }
fallo() { printf '  [FALLO] %s  -> repasa %s\n' "$1" "$2"; fallos=$((fallos + 1)); }
comprobar() { if [ "$2" = "$3" ]; then ok "$1 ($2)"; else fallo "$1: hay '$2', se esperaba '$3'" "$4"; fi; }
ultimo() { ls -1 "$1"/*_"$2".txt 2> /dev/null | sort | tail -1; }   # la evidencia más reciente de un paso
[ -d "$KIT" ] && [ -f config/.env ] || { echo "Ejecútalo desde la raíz de tu repositorio (con scripts/t8 y config/.env)"; exit 2; }
# los casos ★ (evaluables) salen de scripts/t8/casos.tsv: la misma lista que usa caso8
ESTRELLA=$(awk -F'\t' '$3 == "★" {print $1}' "$KIT/casos.tsv" | sort | tr '\n' ' ')
NEST=$(echo $ESTRELLA | wc -w)
ESTUDIANTE=$(set -a; . config/.env > /dev/null 2>&1; printf '%s' "${ESTUDIANTE:-}")
echo "######## Verificación final del Laboratorio 8 · alumno ${ESTUDIANTE:-?} · $(date '+%Y-%m-%d %H:%M')"
VALORES=$(docker exec -i -e NLS_LANG=AMERICAN_AMERICA.AL32UTF8 "$CONT" sqlplus -s -L / as sysdba 2> /dev/null <<'SQL'
SET HEADING OFF FEEDBACK OFF PAGESIZE 0 LINESIZE 300
SELECT 'cdb=' || open_mode FROM v$database;
SELECT 'pdb=' || open_mode FROM v$pdbs WHERE name = 'FREEPDB1';
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT 'banco=' || COUNT(*) FROM dba_tables WHERE owner = 'U8' AND table_name IN ('L8_STOCK', 'L8_INC_REGISTRO');
SELECT 'esperas=' || COUNT(*) FROM v$session WHERE username = 'U8' AND event LIKE 'enq:%';
SELECT 'invalidos=' || COUNT(*) FROM dba_objects WHERE owner = 'U8' AND status = 'INVALID';
SELECT 'undo_auto=' || COUNT(*) FROM dba_data_files WHERE autoextensible = 'YES'
   AND tablespace_name = (SELECT UPPER(value) FROM v$parameter WHERE name = 'undo_tablespace');
EXIT
SQL
)
val() { echo "$VALORES" | sed -n "s/^$1=//p" | awk 'NR==1' | tr -d '[:space:]'; }

echo "== Parte A · Punto de partida =="
[[ "$ESTUDIANTE" =~ ^E[0-9]{3}$ ]] && ok "ESTUDIANTE=$ESTUDIANTE en config/.env" || fallo "config/.env no tiene ESTUDIANTE=\"E0NN\"" "Parte A.2"
comprobar "CDB abierta" "$(val cdb)" "READWRITE" "Parte A (docker start $CONT)"
comprobar "FREEPDB1 abierta" "$(val pdb)" "READWRITE" "Parte A"
for f in caso.sh t8.sh incidente.sh instalar.sh casos.tsv playbooks/PB-8_concurrencia-y-undo.md; do
  [ -f "$KIT/$f" ] && ok "kit: $KIT/$f" || fallo "falta $KIT/$f" "Parte A.1 (descomprimir el kit en scripts/)"
done
comprobar "banco U8 del Lab 8 (L8_STOCK y L8_INC_REGISTRO)" "$(val banco)" 2 "Parte A.4 (caso8 --preparar)"
if git rev-parse -q --verify refs/tags/lab7-final > /dev/null; then ok "etiqueta lab7-final (punto de partida del Lab 8)"
else fallo "no existe la etiqueta lab7-final" "Parte A.3 (git tag lab7-final en main antes de crear la rama)"; fi

echo "== Partes B y C · Los $NEST casos ★ (seis fases cada uno y validar sin FALLO) =="
for c in $ESTRELLA; do
  falta=""
  for p in $FASES; do [ -n "$(ultimo "$EVID/casos" "${c}_$p")" ] || falta="$falta $p"; done
  v=$(ultimo "$EVID/casos" "${c}_validar")
  if [ -n "$falta" ]; then fallo "$c: faltan evidencias de$falta" "caso8 $c <fase>"
  elif grep -aq '^FALLO' "$v" || ! grep -aq '^OK' "$v"; then fallo "$c: la última validación tiene FALLO ($(basename "$v"))" "caso8 $c solucionar y caso8 $c validar"
  else ok "$c: seis fases y validación correcta ($(grep -ac '^OK' "$v") OK)"; fi
done

echo "== Parte D · Tus dos incidentes =="
MIOS=$(ESTUDIANTE="$ESTUDIANTE" bash "$KIT/incidente.sh" --mios 2> /dev/null | grep -ao 'INC-8[0-9][0-9]' | sort -u)
[ -n "$MIOS" ] || fallo "no puedo calcular tus incidentes" "ESTUDIANTE en config/.env"
for i in $MIOS; do
  r=$(ultimo "$EVID/incidentes" "${i}_romper"); v=$(ultimo "$EVID/incidentes" "${i}_verificar")
  if [ -z "$r" ]; then fallo "$i: no hay evidencia de romper" "incidente8 $i romper"
  elif [ -z "$v" ]; then fallo "$i: no hay evidencia de verificar" "incidente8 $i verificar"
  elif [ "$v" \< "$r" ]; then fallo "$i: la última verificación es anterior a la última rotura" "incidente8 $i verificar"
  elif grep -aq '^FALLO' "$v" || ! grep -aq "^OK    Incidente $i roto para $ESTUDIANTE" "$v"; then fallo "$i: la última verificación no está toda en OK" "PB-8 y incidente8 $i pistas"
  else ok "$i: roto y arreglado ($(grep -ac '^OK' "$v") OK, $(basename "$v"))"; fi
done
comprobar "sesiones de U8 esperando un bloqueo ahora mismo" "$(val esperas)" 0 "t8 bloqueos"
comprobar "objetos inválidos en U8" "$(val invalidos)" 0 "caso8 --preparar o recompila tu arreglo"

echo "== Parte E · Respuestas, Git y uso de IA =="
R=docs/bitacora/lab8-respuestas.md
if [ -f "$R" ]; then
  ok "respuestas en $R"
  for t in $ESTRELLA "Incidente 1" "Incidente 2" "Reflexión"; do
    grep -aq "^## .*$t" "$R" || fallo "falta el apartado «$t» en $R" "docs/plantillas/lab8-respuestas.md"
  done
  for i in $MIOS; do grep -aq "$i" "$R" || fallo "$R no menciona tu incidente $i" "Parte D"; done
  grep -aq 'INC-8NN' "$R" && fallo "$R aún tiene «INC-8NN» sin sustituir" "Parte D"
else fallo "faltan las respuestas ($R)" "Parte E (copia docs/plantillas/lab8-respuestas.md)"; fi
if git ls-files --error-unmatch config/.env > /dev/null 2>&1; then fallo "config/.env está en Git" ".gitignore"; else ok "config/.env fuera de Git"; fi
if git ls-files | grep '^scripts/t8/salidas/' > /dev/null; then fallo "hay salidas sueltas de scripts/t8/salidas en Git" "git rm -r --cached scripts/t8/salidas"; else ok "scripts/t8/salidas fuera de Git"; fi
if git ls-files | grep -E '^backups/|\.(ora|dbf|ctl|arc|bkp|trc|prf)$' > /dev/null; then fallo "hay archivos de la base o trazas en Git" ".gitignore"; else ok "ningún archivo de la base ni traza en Git"; fi
if command -v python3 > /dev/null; then
  python3 scripts/ops/autoria.py --lab 8 --repo . --alumno "$ESTUDIANTE" --desde lab7-final
  fallos=$((fallos + $?))
else fallo "falta python3 para comprobar docs/bitacora/lab8-ia.md y las cabeceras" "sudo apt install -y python3"; fi
echo
if [ "$fallos" -eq 0 ]; then echo "RESULTADO: TODO OK. Lab 8 listo para entregar."; else echo "RESULTADO: $fallos FALLO(S). Corrige antes de abrir el PR."; fi
exit "$fallos"
