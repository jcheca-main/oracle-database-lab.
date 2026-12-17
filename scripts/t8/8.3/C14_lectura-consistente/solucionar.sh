#!/usr/bin/env bash
# C14 · fase 4 · solucionar: el informe abre su transacción con SET TRANSACTION READ ONLY (no escribe y no bloquea a nadie)
source "$(dirname "$0")/../../_comun.sh"
titulo "C14 · solucionar · el informe de cuadre corregido (informe_cuadre.sql) empieza con SET TRANSACTION READ ONLY"
cat "$(dirname "$0")/informe_cuadre.sql"
paso "SERIALIZABLE también daría la misma foto, pero READ ONLY deja claro que el informe no escribe (ORA-01456 si lo intenta)"
paso "El COMMIT final cierra la transacción de solo lectura; la siguiente sentencia ya vería los datos nuevos"
