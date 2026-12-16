#!/usr/bin/env bash
# C14 · fase 3 · diagnosticar: lectura consistente por SENTENCIA (READ COMMITTED) frente a por TRANSACCIÓN
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_cuadre.sh"
titulo "C14 · diagnosticar · 1) de dónde sale la foto: el undo de la PDB (tablespace y retención)"
sesion DBA "/ as sysdba" <<'SQL'
SELECT name, value FROM v$parameter WHERE name IN ('undo_retention', 'undo_tablespace') ORDER BY name;
SQL
titulo "C14 · diagnosticar · 2) el mismo informe con SERIALIZABLE: toda la transacción ve la foto del primer SELECT"
cuadre "SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;"
titulo "C14 · diagnosticar · 3) READ ONLY: la misma foto y, además, prohíbe escribir (ORA-01456)"
sesion R "$U8" <<'SQL'
SET TRANSACTION READ ONLY;
UPDATE cuenta SET saldo = saldo WHERE id_cuenta = 1;
COMMIT;
SQL
