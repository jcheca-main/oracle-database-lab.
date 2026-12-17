#!/usr/bin/env bash
# C15 · fase 3 · diagnosticar: las tres caras del undo que pregunta el 1Z0-182 (Managing Undo)
source "$(dirname "$0")/../../_comun.sh"
titulo "C15 · diagnosticar · 1) consulta flashback: la tabla tal como era en el SCN anotado (AS OF SCN), leída del undo"
sesion DBA "/ as sysdba" <<'SQL'
COLUMN scn NEW_VALUE scn_antes
SELECT scn, movimientos FROM u8.l8_c15_marca;
SELECT COUNT(*) AS ahora FROM u8.movimiento WHERE id_cuenta = 77;
SELECT COUNT(*) AS antes_del_delete FROM u8.movimiento AS OF SCN &scn_antes WHERE id_cuenta = 77;
SELECT name, value FROM v$parameter WHERE name IN ('undo_retention', 'undo_tablespace') ORDER BY name;
SQL
titulo "C15 · diagnosticar · 2) undo temporal: con TEMP_UNDO_ENABLED el undo de una tabla temporal va a TEMP y no genera redo"
for modo in FALSE TRUE; do
sesion DBA "/ as sysdba" <<SQL
ALTER SESSION SET temp_undo_enabled = $modo;
COLUMN redo_antes NEW_VALUE r0
SELECT m.value AS redo_antes FROM v\$mystat m JOIN v\$statname n ON n.statistic# = m.statistic# WHERE n.name = 'redo size';
INSERT INTO u8.l8_tmp SELECT level, RPAD('x', 100, 'x') FROM dual CONNECT BY level <= 20000;
SELECT '$modo' AS temp_undo, m.value - &r0 AS redo_del_insert FROM v\$mystat m JOIN v\$statname n ON n.statistic# = m.statistic# WHERE n.name = 'redo size';
COMMIT;
SQL
done
titulo "C15 · diagnosticar · 3) cambiar el tablespace de undo en caliente: el viejo queda PENDING OFFLINE hasta que acaban sus transacciones"
sesion DBA "/ as sysdba" <<'SQL'
CREATE UNDO TABLESPACE undo_l8b DATAFILE 'undo_l8b_01.dbf' SIZE 20M AUTOEXTEND ON NEXT 10M MAXSIZE 200M;
ALTER SYSTEM SET undo_tablespace = UNDO_L8B;
SELECT name, value FROM v$parameter WHERE name = 'undo_tablespace';
SELECT tablespace_name, status, COUNT(*) AS segmentos FROM dba_rollback_segs
WHERE  tablespace_name IN ('UNDOTBS1', 'UNDO_L8B') GROUP BY tablespace_name, status ORDER BY 1, 2;
ALTER SYSTEM SET undo_tablespace = UNDOTBS1;
SQL
