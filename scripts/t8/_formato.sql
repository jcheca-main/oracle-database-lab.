-- =====================================================================================================
-- _formato.sql · formato común del kit t8 (Laboratorio 8 · Tema 8)
-- Objetivo: que cada fila quepa en UNA línea y que se vea qué comando produce qué.
-- =====================================================================================================
SET ECHO OFF FEEDBACK OFF
SET TIME OFF TIMING OFF
SET SQLPROMPT "_USER'@'_CONNECT_IDENTIFIER> "
-- EXIT no confirma lo pendiente: en las demos, lo que no tiene COMMIT explícito se deshace al salir
-- (por defecto SQL*Plus hace COMMIT al salir; un script de producción tampoco debería fiarse de eso)
SET EXITCOMMIT OFF
SET LINESIZE 130 PAGESIZE 200 TRIMOUT ON TRIMSPOOL ON TAB OFF
SET VERIFY OFF HEADING ON SQLBLANKLINES ON
SET SERVEROUTPUT ON SIZE UNLIMITED FORMAT WORD_WRAPPED
SET LONG 4000 LONGCHUNKSIZE 4000
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI:SS';
ALTER SESSION SET NLS_TIMESTAMP_FORMAT = 'YYYY-MM-DD HH24:MI:SS.FF3';
-- Contraseña de la cuenta U8 del banco: solo para el contenedor del aula
DEFINE PWD_DEMO = "Demo_U8#2026x"
-- Columnas propias de la Unidad 8
COLUMN username        FORMAT A10
COLUMN name            FORMAT A28
COLUMN value           FORMAT A20
COLUMN status          FORMAT A9
COLUMN event           FORMAT A32
COLUMN wait_class      FORMAT A12
COLUMN titular         FORMAT A16
COLUMN table_name      FORMAT A16
COLUMN tablespace_name FORMAT A12
COLUMN object_name     FORMAT A12
COLUMN owner           FORMAT A6
COLUMN type            FORMAT A4
COLUMN sql_text        FORMAT A60
COLUMN sql_id          FORMAT A13
COLUMN state           FORMAT A10
COLUMN lmode           FORMAT A8
COLUMN request         FORMAT A8
COLUMN blocking_session_status FORMAT A10 HEADING BLK_STATUS
COLUMN module          FORMAT A8
COLUMN index_name      FORMAT A16
COLUMN column_name     FORMAT A16
COLUMN action          FORMAT A16
SET FEEDBACK ON
SET ECHO ON
