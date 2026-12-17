-- t8 alert [MINUTOS] [PATRÓN] · el alert log desde SQL (V$DIAG_ALERT_EXT); por defecto, los ORA- de los últimos 60 min
@@../_formato
SET ECHO OFF FEEDBACK OFF VERIFY OFF
SET LINESIZE 140
COLUMN hora FORMAT A8
COLUMN message_text FORMAT A120 WORD_WRAPPED
SELECT TO_CHAR(originating_timestamp, 'HH24:MI:SS') AS hora, message_text
FROM   v$diag_alert_ext
WHERE  originating_timestamp > SYSTIMESTAMP - NUMTODSINTERVAL(&1, 'MINUTE')
AND    message_text LIKE '%' || '&2' || '%'
ORDER  BY originating_timestamp;
