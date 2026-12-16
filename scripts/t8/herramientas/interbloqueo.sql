-- t8 interbloqueo · el último ORA-00060 del alert log y su Deadlock graph, leído de la traza con V$DIAG_TRACE_FILE_CONTENTS
@@../_formato
SET ECHO OFF FEEDBACK OFF
SET LINESIZE 140
COLUMN payload FORMAT A118
COLUMN traza FORMAT A30
COLUMN message_text FORMAT A120 WORD_WRAPPED
SELECT TO_CHAR(MAX(originating_timestamp), 'YYYY-MM-DD HH24:MI:SS') AS ultimo_ora_00060,
       REGEXP_SUBSTR(MAX(message_text) KEEP (DENSE_RANK LAST ORDER BY originating_timestamp), '[^/]+\.trc') AS traza
FROM   v$diag_alert_ext WHERE message_text LIKE '%ORA-00060%' AND message_text LIKE '%.trc%';
WITH f AS (SELECT REGEXP_SUBSTR(MAX(message_text) KEEP (DENSE_RANK LAST ORDER BY originating_timestamp), '[^/]+\.trc') AS fichero
           FROM v$diag_alert_ext WHERE message_text LIKE '%ORA-00060%' AND message_text LIKE '%.trc%'),
     g AS (SELECT MIN(line_number) AS l0 FROM v$diag_trace_file_contents, f WHERE trace_filename = f.fichero AND payload LIKE 'Deadlock graph%')
SELECT RTRIM(c.payload, CHR(10)) AS payload FROM v$diag_trace_file_contents c, f, g
WHERE  c.trace_filename = f.fichero AND c.line_number BETWEEN g.l0 AND g.l0 + 6 ORDER BY c.line_number;
