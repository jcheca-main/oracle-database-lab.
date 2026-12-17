#!/usr/bin/env bash
# C12 · fase 1 · provocar · REINICIA LA INSTANCIA (la CDB entera). Solo en el contenedor del aula.
#   S1 confirma la cuenta 1 = 1111 y deja SIN confirmar la cuenta 2 = 2222. Entonces la instancia cae de golpe.
source "$(dirname "$0")/../../_comun.sh"
titulo "C12 · provocar · un cambio confirmado, otro pendiente y SHUTDOWN ABORT"
matar L8-C12
printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (1, 2);\nCOMMIT;\n" | dba > /dev/null
sesion S1 "$U8" <<'SQL'
UPDATE cuenta SET saldo = 1111 WHERE id_cuenta = 1;
COMMIT;
SQL
app_bg L8-C12 "pendiente" "UPDATE cuenta SET saldo = 2222 WHERE id_cuenta = 2;"
espera 3
paso "La cuenta 2 = 2222 está en la caché (y su redo, quizá ya en disco), pero NO confirmada"
paso "SHUTDOWN ABORT: la instancia muere sin checkpoint, sin cerrar ficheros y sin deshacer nada"
docker exec -i "$CONT" sqlplus -s / as sysdba <<'SQL' | _marcar DBA
SET ECHO ON
SHUTDOWN ABORT
SQL
paso "Siguiente fase: caso8 C12 entender (la instancia está PARADA: es lo esperado)"
