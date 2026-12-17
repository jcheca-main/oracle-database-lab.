-- C07 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == Variante de examen (1Z0-071 / 1Z0-183): «¿Cuántas filas devuelve ... WHERE x NOT IN (SELECT y ...) si y tiene un NULL?»
PROMPT    Ninguna. Con IN, el NULL no molesta (x = NULL es UNKNOWN, pero basta un TRUE); con NOT IN lo anula todo.
PROMPT    «<>» tampoco devuelve las filas con NULL en x: hay que añadir OR x IS NULL si deben entrar.
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. Un resultado falso SIN error es peor que un error: revisa el significado, no solo el plan.
PROMPT    2. NOT EXISTS (o NOT IN sobre una columna NOT NULL) y una decisión explícita sobre los NULL.
PROMPT    3. Es el incidente INC-808 del banco de incidentes.
DROP VIEW u8.l8_campana;
DROP TABLE u8.l8_vetado PURGE;
