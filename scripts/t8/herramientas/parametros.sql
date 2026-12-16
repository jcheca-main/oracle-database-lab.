-- t8 parametros · los parámetros de concurrencia y undo que pregunta la certificación, con su valor en la PDB
@@../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF FEEDBACK OFF
COLUMN name FORMAT A32
COLUMN value FORMAT A14
SELECT name, value, isdefault, ispdb_modifiable AS pdb, issys_modifiable AS sistema FROM v$parameter
WHERE  name IN ('undo_tablespace', 'undo_retention', 'temp_undo_enabled', 'ddl_lock_timeout', 'max_idle_blocker_time',
                'max_idle_time', 'txn_priority', 'priority_txns_high_wait_target', 'priority_txns_mode',
                'fast_start_mttr_target', 'transactions', 'processes', 'sessions')
ORDER  BY name;
