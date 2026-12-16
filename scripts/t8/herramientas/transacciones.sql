-- t8 transacciones · transacciones abiertas: desde cuándo, cuánto undo llevan y quién las tiene
@@../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF FEEDBACK OFF
SELECT s.sid, s.serial#, s.username, s.module, s.status, t.start_time, t.used_ublk, t.used_urec,
       ROUND(t.used_ublk * 8 / 1024, 1) AS undo_mb
FROM   v$transaction t JOIN v$session s ON s.taddr = t.addr ORDER BY t.start_time;
