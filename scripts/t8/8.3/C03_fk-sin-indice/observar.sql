-- C03 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == Qué ha cambiado: la FK ya tiene índice
SELECT index_name, column_name FROM dba_ind_columns WHERE table_owner = 'U8' AND table_name = 'MOVIMIENTO' ORDER BY 1;
PROMPT
PROMPT == Variante de examen: «Borrar en la tabla padre bloquea a toda la tabla hija. ¿Por qué?»
PROMPT    Sin índice en la columna de la FK, el DELETE (o el UPDATE de la clave) en la padre tiene que esperar
PROMPT    a toda transacción abierta en la hija: en 26ai, enq: TX con REQUEST = S(4) y la espera en la hija;
PROMPT    en versiones anteriores (y en muchas preguntas de examen), enq: TM - contention con un TM S(4).
PROMPT    También es una causa clásica de ORA-00060 entre procesos que tocan padre e hija.
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Si alguien espera en una tabla en la que no toca ninguna fila (o en un TM), busca una FK sin índice.
PROMPT    2. Indexa toda FK cuya tabla padre reciba DELETE o UPDATE de la clave.
PROMPT    3. CREATE INDEX ... ONLINE no bloquea el DML, pero espera a que terminen las transacciones abiertas.
PROMPT
PROMPT (En el aula el índice se borra al final para que INC-803 pueda provocarse; caso8 --preparar también lo quita)
DROP INDEX u8.ix_mov_cuenta;
