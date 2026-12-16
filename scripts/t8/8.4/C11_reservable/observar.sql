-- C11 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == Las otras dos herramientas de 26ai contra la contención (PPTX de la Unidad 8, anexo D.4, diap. 105)
PROMPT    TXN_PRIORITY (LOW, MEDIUM, HIGH; sesión) + PRIORITY_TXNS_HIGH_WAIT_TARGET (s): si una LOW bloquea a una HIGH
PROMPT       más de ese tiempo, Oracle deshace la LOW (ORA-63300/63302). PRIORITY_TXNS_MODE = ROLLBACK o TRACK.
PROMPT    MAX_IDLE_BLOCKER_TIME (minutos): termina la sesión INACTIVA que bloquea a otra (C01).
PROMPT
PROMPT == Variante de examen: «¿Qué condición debe cumplir el UPDATE para aprovechar una columna RESERVABLE?»
PROMPT    Ser incremental (col = col + x o col - x) sobre una tabla con clave primaria. Un SET col = 50 falla
PROMPT    con ORA-55746 (por eso el kit repone el stock con DELETE + INSERT).
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Una fila muy disputada (stock, plazas, saldo de una cuenta central) es una cola, no un error.
PROMPT    2. RESERVABLE quita la cola sin perder la regla: la CHECK cuenta las reservas pendientes.
PROMPT    3. Toda técnica tiene un precio: RESERVABLE pide UPDATE incrementales; las prioridades deshacen trabajo de otros.
