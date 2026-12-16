-- C15 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
SELECT COUNT(*) AS movimientos_77 FROM u8.movimiento WHERE id_cuenta = 77;
SELECT name, value FROM v$parameter WHERE name IN ('temp_undo_enabled', 'undo_tablespace', 'undo_retention') ORDER BY name;
PROMPT == Variante de examen: «Un usuario borró filas y confirmó hace 10 minutos. ¿Cómo las recupera sin restaurar?»
PROMPT    Con una consulta flashback (SELECT ... AS OF TIMESTAMP o AS OF SCN), que lee las versiones anteriores
PROMPT    del undo. Funciona mientras el undo exista: lo decide UNDO_RETENTION (y GUARANTEE, si se activa).
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Flashback Query, Flashback Version Query y FLASHBACK TABLE (necesita ROW MOVEMENT) usan el undo; si ya
PROMPT       no está, ORA-01555. FLASHBACK DATABASE no: usa los flashback logs (Tema 9).
PROMPT    2. TEMP_UNDO_ENABLED = TRUE: el undo de las tablas temporales va a TEMP y casi no genera redo
PROMPT       (V$TEMPUNDOSTAT); se fija antes de usar la tabla temporal en la sesión.
PROMPT    3. ALTER SYSTEM SET UNDO_TABLESPACE cambia el undo en caliente; el viejo queda PENDING OFFLINE hasta
PROMPT       que terminan sus transacciones y solo entonces se puede borrar. Solo un undo activo por instancia o PDB.
