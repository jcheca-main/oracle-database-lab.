#!/usr/bin/env bash
# instalar.sh · deja listo el kit del Tema 8 (Laboratorio 8) y comprueba el entorno, paso a paso
#   bash scripts/t8/instalar.sh          (desde la raíz de tu repositorio oracle-database-lab)
# Qué hace: (1) comprueba Docker, el contenedor, la instancia y FREEPDB1; (2) comprueba tu código de alumno
#           (ESTUDIANTE en config/.env); (3) crea los alias caso8, t8 e incidente8 en ~/.bashrc;
#           (4) añade scripts/t8/salidas/ al .gitignore del repositorio. Se puede repetir sin miedo.
set -uo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$KIT/../.." && pwd)"
CONT="${CONT_NAME:-oralab-26ai}"
export NLS_LANG=AMERICAN_AMERICA.AL32UTF8
ok()   { printf '  [OK]    %s\n' "$1"; }
mal()  { printf '  [FALLO] %s\n          -> %s\n' "$1" "$2"; FALLOS=$((FALLOS + 1)); }
aviso(){ printf '  [AVISO] %s\n' "$1"; }
FALLOS=0
q() { docker exec -i -e NLS_LANG "$CONT" sqlplus -s -L / as sysdba 2>&1 | tr -d '\r' | grep -av '^\s*$'; }

echo "== 1 · Docker y el contenedor $CONT =="
if ! command -v docker > /dev/null; then mal "no encuentro docker" "abre Docker Desktop (integración con WSL activada) y repite"; echo; exit 2; fi
docker info > /dev/null 2>&1 && ok "Docker responde" || { mal "Docker no responde" "abre Docker Desktop y espera a que diga «Engine running»"; exit 2; }
if docker ps --format '{{.Names}}' | grep -x "$CONT" > /dev/null; then ok "contenedor $CONT en marcha"
else mal "el contenedor $CONT no está en marcha" "docker start $CONT   (y espera un minuto)"; exit 2; fi

echo "== 2 · La base de datos =="
st=$(printf "SET HEADING OFF FEEDBACK OFF\nSELECT 'estado=' || status FROM v\$instance;\nSELECT 'pdb=' || open_mode FROM v\$pdbs WHERE name = 'FREEPDB1';\nSELECT 'log=' || log_mode FROM v\$database;\nSELECT 'version=' || version_full FROM v\$instance;\nALTER SESSION SET CONTAINER = FREEPDB1;\nSELECT 'banco=' || COUNT(*) FROM dba_tables WHERE owner = 'U8' AND table_name = 'L8_STOCK';\nSELECT 'undo=' || value FROM v\$parameter WHERE name = 'undo_tablespace';\nEXIT\n" | q)
v() { echo "$st" | sed -n "s/^$1=//p" | head -1 | tr -d ' '; }
[ "$(v estado)" = OPEN ] && ok "instancia abierta (Oracle $(v version))" || mal "la instancia no está abierta ($(v estado))" "docker exec -it $CONT sqlplus / as sysdba  y  STARTUP"
[ "$(v pdb)" = "READWRITE" ] && ok "FREEPDB1 en READ WRITE" || mal "FREEPDB1 no está en READ WRITE ($(v pdb))" "ALTER PLUGGABLE DATABASE FREEPDB1 OPEN; (y SAVE STATE)"
ok "modo $(v log) (el Lab 8 funciona en ARCHIVELOG y en NOARCHIVELOG)"
[ "$(v banco)" = 1 ] && ok "el banco U8 ya existe (caso8 --preparar lo devuelve a su punto de partida)" \
  || aviso "el banco U8 aún no existe: lo crea  caso8 --preparar  (unos 20 s)"
[ "$(v undo)" = UNDOTBS1 ] && ok "undo de la PDB en UNDOTBS1" || aviso "el undo de la PDB es $(v undo): caso8 --preparar lo devuelve a UNDOTBS1"
fra=$(printf "SET HEADING OFF FEEDBACK OFF\nSELECT ROUND(NVL(SUM(percent_space_used),0)) FROM v\$recovery_area_usage;\nEXIT\n" | q | tr -d ' ' | grep -E '^[0-9]+$' | head -1)
if [ "${fra:-0}" -lt 60 ]; then ok "zona de recuperación (FRA) al ${fra:-0} %"
else mal "la FRA está al ${fra} %: puede llenarse y congelar la base" "bash $KIT/t8.sh fra --liberar"; fi

echo "== 3 · Tu código de alumno =="
if [ -f "$REPO/config/.env" ] && [ -d "$REPO/docs" ]; then
  est=$( set -a; . "$REPO/config/.env" > /dev/null 2>&1; printf '%s' "${ESTUDIANTE:-}" )
  if [[ "$est" =~ ^E[0-9]{3}$ ]]; then ok "ESTUDIANTE=$est: tus salidas irán a docs/bitacora/lab8/evidencia/ con tu cabecera"
  else mal "config/.env no tiene ESTUDIANTE=\"E0NN\"" "ponlo con tu código de la lista de clase y repite"; fi
  mkdir -p "$REPO/docs/bitacora/lab8/evidencia"
else
  aviso "el kit no está en scripts/t8 de tu repositorio: funciona, pero NO genera evidencias del Lab 8"
fi

echo "== 4 · Alias en ~/.bashrc =="
chmod +x "$KIT"/*.sh 2> /dev/null
sed -i '/^# >>> kit t8 >>>/,/^# <<< kit t8 <<</d' ~/.bashrc 2> /dev/null
cat >> ~/.bashrc <<BASH
# >>> kit t8 >>>   (Laboratorio 8 · Tema 8; lo escribe scripts/t8/instalar.sh)
alias caso8='bash "$KIT/caso.sh"'
alias t8='bash "$KIT/t8.sh"'
alias incidente8='bash "$KIT/incidente.sh"'
# <<< kit t8 <<<
BASH
ok "alias caso8, t8 e incidente8 → $KIT"

echo "== 5 · Git =="
if [ -d "$REPO/.git" ]; then
  grep -qx 'scripts/t8/salidas/' "$REPO/.gitignore" 2> /dev/null || echo 'scripts/t8/salidas/' >> "$REPO/.gitignore"
  ok ".gitignore ignora scripts/t8/salidas/ (las salidas sueltas; la evidencia va en docs/bitacora/lab8)"
else aviso "no es un repositorio Git: me salto el .gitignore"; fi

echo
if [ "$FALLOS" -eq 0 ]; then
  echo "LISTO. Ahora, en esta misma terminal:"
  echo "   source ~/.bashrc"
  echo "   caso8 --preparar       (crea el banco U8; unos 20 s)"
  echo "   caso8 --lista          (los 15 casos; ★ = evaluables)"
else
  echo "HAY $FALLOS FALLO(S). Corrígelos y vuelve a ejecutar: bash $KIT/instalar.sh"
fi
exit "$FALLOS"
