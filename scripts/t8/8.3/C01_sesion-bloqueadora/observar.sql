-- C01 · fase 6 · observar: qué ha cambiado, la variante de examen y lo que debes retener
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == Qué ha cambiado
SELECT id_cuenta, titular, saldo FROM u8.cuenta WHERE id_cuenta = 1;
SELECT COUNT(*) AS sesiones_c01 FROM v$session WHERE module = 'L8-C01';
PROMPT
PROMPT == Variante de examen (1Z0-182): «Un usuario dice que su sesión no avanza. ¿Qué vista consultas primero?»
PROMPT    V$SESSION: EVENT = enq: TX - row lock contention y BLOCKING_SESSION = el SID del bloqueador.
PROMPT    KILL SESSION necesita SID y SERIAL#; IMMEDIATE no espera a que el proceso termine su llamada.
PROMPT    Matar al bloqueador DESHACE su transacción: el trabajo de Ana se pierde y hay que avisarla.
PROMPT    Leer nunca espera (lectura consistente con undo): en entender, el SELECT normal vio el saldo confirmado sin esperar.
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Cinco pasos: quién espera, a quién, qué recurso (TX), qué fila (ROW_WAIT_*) y desde cuándo.
PROMPT    2. KILL arregla el síntoma; la causa es una transacción abierta mientras el usuario piensa.
PROMPT    3. MAX_IDLE_BLOCKER_TIME (minutos, 26ai) termina al bloqueador INACTIVO; 0 = desactivado.
PROMPT
PROMPT (En el aula: MAX_IDLE_BLOCKER_TIME vuelve a 0 para que los demás casos puedan provocar sus bloqueos,
PROMPT  y se cierran las sesiones de C01 que quedaban abiertas)
ALTER SYSTEM SET max_idle_blocker_time = 0;
BEGIN FOR s IN (SELECT sid, serial# FROM v$session WHERE module = 'L8-C01') LOOP
  EXECUTE IMMEDIATE 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.serial# || ''' IMMEDIATE'; END LOOP; END;
/
