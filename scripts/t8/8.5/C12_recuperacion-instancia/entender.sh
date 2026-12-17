#!/usr/bin/env bash
# C12 · fase 2 · entender: lo que ve la aplicación y lo que ve el DBA con la instancia caída
source "$(dirname "$0")/../../_comun.sh"
titulo "C12 · entender · la aplicación y el DBA, con la instancia caída"
paso "La aplicación intenta conectarse por el listener (servicio freepdb1):"
docker exec -i -e NLS_LANG "$CONT" sqlplus -s -L "$U8" <<<"SELECT 1 FROM dual;" 2>&1 | grep -aE 'ORA-|TNS' | head -3 | _marcar APP
paso "El DBA, dentro del contenedor (el contenedor funciona; la instancia, no):"
docker exec -i -e NLS_LANG "$CONT" sqlplus -s / as sysdba <<<"SELECT status FROM v\$instance;" 2>&1 | grep -aE 'ORA-|OPEN|STARTED|MOUNTED' | head -2 | _marcar DBA
