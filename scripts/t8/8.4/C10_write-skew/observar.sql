-- C10 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
SELECT medico, de_guardia FROM u8.guardia ORDER BY medico;
PROMPT == Variante de examen: «¿Qué anomalía permite el nivel SERIALIZABLE de Oracle?»
PROMPT    El write skew: dos transacciones leen el mismo conjunto, cambian filas DISTINTAS y rompen una regla
PROMPT    que abarca varias filas. ORA-08177 solo salta si cambian la MISMA fila (la aplicación debe reintentar).
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Oracle no tiene lecturas sucias en ningún nivel; READ COMMITTED (por defecto) y SERIALIZABLE.
PROMPT    2. Una regla de varias filas se protege bloqueando lo que lee (FOR UPDATE) o con una fila resumen.
PROMPT    3. Subir el aislamiento de todo no es la cura: cuesta reintentos (ORA-08177) y no tapa el write skew.
UPDATE u8.guardia SET de_guardia = 'S';
COMMIT;
