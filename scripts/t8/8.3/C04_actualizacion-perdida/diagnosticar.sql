-- C04 · fase 3 · diagnosticar: no hay nada que ver en las esperas ni en el alert log. La causa está en el CÓDIGO.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET LINESIZE 130
COLUMN text FORMAT A100
COLUMN cambiado FORMAT A23
-- 1) ninguna espera por bloqueo ni ningún error registrado: las vistas de diagnóstico no lo ven
SELECT COUNT(*) AS esperando_tx FROM v$session WHERE username = 'U8' AND event LIKE 'enq: TX%';
SELECT COUNT(*) AS errores_alert_10min FROM v$diag_alert_ext
WHERE  originating_timestamp > SYSTIMESTAMP - INTERVAL '10' MINUTE AND message_text LIKE '%ORA-%';
-- 2) el patrón: leer (SELECT sin FOR UPDATE), calcular fuera y escribir un valor ABSOLUTO
SELECT line, RTRIM(text, CHR(10)) AS text FROM dba_source WHERE owner = 'U8' AND name = 'L8_INGRESAR' ORDER BY line;
-- 3) ORA_ROWSCN: el último cambio confirmado de la fila (el ingreso que «ganó»)
SELECT id_cuenta, saldo, ORA_ROWSCN, SCN_TO_TIMESTAMP(ORA_ROWSCN) AS cambiado FROM u8.cuenta WHERE id_cuenta = 400;
