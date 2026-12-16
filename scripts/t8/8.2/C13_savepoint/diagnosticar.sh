#!/usr/bin/env bash
# C13 · fase 3 · diagnosticar: qué deshace ROLLBACK TO SAVEPOINT, qué bloqueos suelta y qué modos de LOCK TABLE conviven
source "$(dirname "$0")/../../_comun.sh"
printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta IN (501, 502);\nCOMMIT;\n" | dba > /dev/null
titulo "C13 · diagnosticar · 1) ROLLBACK TO SAVEPOINT deshace solo lo posterior y la transacción SIGUE abierta"
sesion S1 "$U8" <<'SQL'
UPDATE cuenta SET saldo = saldo - 100 WHERE id_cuenta = 501;
SAVEPOINT antes_destino;
UPDATE cuenta SET saldo = saldo + 100 WHERE id_cuenta = 502;
ROLLBACK TO SAVEPOINT antes_destino;
SELECT id_cuenta, saldo FROM cuenta WHERE id_cuenta IN (501, 502) ORDER BY id_cuenta;
COLUMN transaccion_abierta FORMAT A20
SELECT NVL(DBMS_TRANSACTION.LOCAL_TRANSACTION_ID, '(ninguna)') AS transaccion_abierta FROM dual;
ROLLBACK;
SQL
titulo "C13 · diagnosticar · 2) ROLLBACK TO suelta el bloqueo de la 502, pero quien YA esperaba sigue esperando"
sesion_bg S1 "$U8" <<'SQL'
UPDATE cuenta SET saldo = saldo - 100 WHERE id_cuenta = 501;
SAVEPOINT antes_destino;
UPDATE cuenta SET saldo = saldo + 100 WHERE id_cuenta = 502;
EXEC DBMS_SESSION.SLEEP(3)
ROLLBACK TO SAVEPOINT antes_destino;
EXEC DBMS_SESSION.SLEEP(7)
ROLLBACK;
SQL
espera 1
sesion_bg S2 "$U8" <<'SQL'
UPDATE cuenta SET saldo = saldo + 1 WHERE id_cuenta = 502;
ROLLBACK;
SQL
espera 4.5
sesion DBA "/ as sysdba" <<'SQL'
-- tras el ROLLBACK TO de S1 (segundo 4): ¿quién sigue esperando y a quién?
SELECT sid, event, blocking_session AS bloqueador FROM v$session
WHERE  username = 'U8' AND event LIKE 'enq: TX%';
SQL
sesion S3 "$U8" <<'SQL'
-- una sesión NUEVA sí puede tomar la fila 502 al instante
SELECT id_cuenta FROM cuenta WHERE id_cuenta = 502 FOR UPDATE NOWAIT;
ROLLBACK;
SQL
wait
titulo "C13 · diagnosticar · 3) LOCK TABLE: el UPDATE tiene la tabla en modo RX(3); SHARE choca, ROW SHARE convive"
sesion_bg S1 "$U8" <<'SQL'
UPDATE cuenta SET saldo = saldo - 1 WHERE id_cuenta = 501;
EXEC DBMS_SESSION.SLEEP(4)
ROLLBACK;
SQL
espera 1
sesion DBA "/ as sysdba" <<'SQL'
COLUMN tabla FORMAT A8
COLUMN lmode FORMAT A6
SELECT l.sid, o.object_name AS tabla,
       DECODE(l.lmode, 2, 'RS(2)', 3, 'RX(3)', 4, 'S(4)', 5, 'SRX(5)', 6, 'X(6)', l.lmode) AS lmode
FROM   v$lock l JOIN dba_objects o ON o.object_id = l.id1
WHERE  l.type = 'TM' AND o.owner = 'U8' AND o.object_name = 'CUENTA';
SQL
sesion S3 "$U8" <<'SQL'
LOCK TABLE cuenta IN SHARE MODE NOWAIT;
LOCK TABLE cuenta IN ROW SHARE MODE NOWAIT;
ROLLBACK;
SQL
wait
