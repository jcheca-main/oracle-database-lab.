#!/usr/bin/env bash
# C05 · fase 6 · observar: la retención ajustada, la variante de examen y vuelta al undo normal
source "$(dirname "$0")/../../_comun.sh"
titulo "C05 · observar"
sesion DBA "/ as sysdba" <<'SQL'
SELECT TO_CHAR(begin_time, 'HH24:MI') AS desde, undoblks, maxquerylen, tuned_undoretention AS retencion_ajustada, ssolderrcnt AS ora_01555
FROM v$undostat WHERE begin_time > SYSDATE - 1/24 ORDER BY begin_time DESC FETCH FIRST 2 ROWS ONLY;
SQL
cat <<'TXT'

== Variante de examen (1Z0-182 · Managing Undo): «Un informe de 40 min falla con ORA-01555; UNDO_RETENTION = 900
   y el fichero de undo es de tamaño fijo. ¿Qué haces?»
   Retención por encima de 2400 s Y espacio para cumplirla (autoextensión o un fichero mayor). Con un fichero fijo,
   la retención es un objetivo que Oracle NO garantiza salvo con ALTER TABLESPACE ... RETENTION GUARANTEE
   (que entonces puede provocar ORA-30036 a los que escriben: C06).

== Lo que debes retener
   1. ORA-01555 lo recibe el LECTOR: su foto consistente necesita un undo confirmado que ya se reutilizó.
   2. Confirmar más a menudo sobre la tabla que otro está leyendo lo EMPEORA (libera antes el undo).
   3. Evidencias: V$UNDOSTAT (SSOLDERRCNT, MAXQUERYLEN, TUNED_UNDORETENTION) y el alert log.
TXT
paso "En el aula se vuelve a UNDOTBS1 y se borra UNDO_L8 (C06 crea el suyo)"
undo_normal
