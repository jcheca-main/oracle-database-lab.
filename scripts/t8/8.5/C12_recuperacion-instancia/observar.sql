-- C12 · fase 6 · observar: cuánto tardaría la recuperación y qué parámetro la gobierna
@@../../_formato
SET ECHO OFF
COLUMN value FORMAT A10
SELECT name, value FROM v$parameter WHERE name IN ('fast_start_mttr_target', 'log_checkpoint_interval') ORDER BY name;
SELECT target_mttr, estimated_mttr, recovery_estimated_ios, actual_redo_blks FROM v$instance_recovery;
PROMPT == Variante de examen (1Z0-182): «Tras SHUTDOWN ABORT, ¿qué hace falta para abrir la base?»
PROMPT    Solo STARTUP: la recuperación de la instancia es automática (SMON). Usa los ficheros de redo EN LÍNEA
PROMPT    y el undo; no necesita copias de seguridad ni archivelogs. Pérdida de ficheros = recuperación del medio (Tema 9).
PROMPT    FAST_START_MTTR_TARGET (s) fija cuánto puede tardar: Oracle adelanta los checkpoints para cumplirlo.
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Lo confirmado sobrevive (durabilidad: redo + LGWR en el COMMIT); lo no confirmado desaparece (atomicidad: undo).
PROMPT    2. Orden: roll forward (rehacer TODO, también lo no confirmado) -> abrir -> roll back (deshacer lo pendiente).
PROMPT    3. La base se abre antes de terminar el roll back: lo deshacen SMON y las sesiones que tropiezan con esas filas.
ALTER SESSION SET CONTAINER = FREEPDB1;
UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (1, 2);
COMMIT;
