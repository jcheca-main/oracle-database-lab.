-- C02 · fase 3 · diagnosticar: el alert log, la traza del interbloqueo (Deadlock graph) y el código
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
COLUMN cuando FORMAT A19
COLUMN message_text FORMAT A95
SET LINESIZE 140
COLUMN payload FORMAT A118
COLUMN text FORMAT A92
-- 1) el alert log: ORA-00060 y el fichero de traza que lo detalla (últimos 30 minutos)
SELECT TO_CHAR(originating_timestamp, 'YYYY-MM-DD HH24:MI:SS') AS cuando, message_text
FROM   v$diag_alert_ext
WHERE  message_text LIKE '%ORA-00060%' AND originating_timestamp > SYSTIMESTAMP - INTERVAL '30' MINUTE
ORDER  BY originating_timestamp DESC FETCH FIRST 2 ROWS ONLY;
-- 2) la traza, sin salir de SQL (V$DIAG_TRACE_FILE_CONTENTS): el grafo del interbloqueo (Deadlock graph)
--    cada fila TX: el recurso, quién lo TIENE (holds X) y quién lo ESPERA (waits X); las dos sesiones forman un ciclo
WITH f AS (SELECT REGEXP_SUBSTR(MAX(message_text) KEEP (DENSE_RANK LAST ORDER BY originating_timestamp), '[^/]+\.trc') AS fichero
           FROM v$diag_alert_ext WHERE message_text LIKE '%ORA-00060%' AND message_text LIKE '%.trc%'),
     g AS (SELECT MIN(line_number) AS l0 FROM v$diag_trace_file_contents, f
           WHERE trace_filename = f.fichero AND payload LIKE 'Deadlock graph%')
SELECT RTRIM(c.payload, CHR(10)) AS payload
FROM   v$diag_trace_file_contents c, f, g
WHERE  c.trace_filename = f.fichero AND c.line_number BETWEEN g.l0 AND g.l0 + 6
ORDER  BY c.line_number;
-- 3) la causa en el código: cada transferencia bloquea las cuentas en el orden en que las recibe
SELECT line, RTRIM(text, CHR(10)) AS text FROM dba_source WHERE owner = 'U8' AND name = 'L8_TRANSFERIR' AND text LIKE '%UPDATE%' ORDER BY line;
