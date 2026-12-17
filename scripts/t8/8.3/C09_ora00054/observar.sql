-- C09 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == Variante de examen (1Z0-182): «Un ALTER TABLE falla con ORA-00054. ¿Qué parámetro lo hace esperar?»
PROMPT    DDL_LOCK_TIMEOUT (segundos; 0 por defecto = no espera). Se pone en la sesión del script de mantenimiento.
PROMPT    NOWAIT y WAIT n son de SELECT ... FOR UPDATE; en 26ai, ORA-00054 llega con ORA-40097 y el XID del bloqueador.
PROMPT    SKIP LOCKED: varios trabajadores sacan filas de la misma cola sin esperarse.
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. ORA-00054 = el recurso está ocupado y tú pediste no esperar (o no esperar más de N).
PROMPT    2. V$LOCKED_OBJECT dice quién tiene la tabla; V$SESSION, desde cuándo.
PROMPT    3. Es el incidente INC-807 del banco de incidentes.
ALTER TABLE u8.pago_pendiente MODIFY (estado VARCHAR2(10));
