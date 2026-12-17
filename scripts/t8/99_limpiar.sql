-- 99_limpiar.sql · kit t8 (Laboratorio 8) · borra el banco U8 al terminar el laboratorio
-- Efectos: termina las sesiones de U8, vuelve a UNDOTBS1 y borra U8, TBS_U8 y los undo pequeños de los casos.
@@_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
BEGIN
  FOR s IN (SELECT sid, serial# FROM v$session WHERE username = 'U8') LOOP
    BEGIN EXECUTE IMMEDIATE 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.serial# || ''' IMMEDIATE';
    EXCEPTION WHEN OTHERS THEN NULL; END;
  END LOOP;
END;
/
EXEC DBMS_SESSION.SLEEP(2)
ALTER SYSTEM SET max_idle_blocker_time = 0;
ALTER SYSTEM SET undo_retention = 900;
ALTER SYSTEM SET undo_tablespace = UNDOTBS1;
EXEC DBMS_SESSION.SLEEP(2)
BEGIN
  -- una tabla con columnas RESERVABLE (C11) tiene su diario SYS_RESERVJRNL_nnn: DROP USER falla con ORA-55727 si no se borra antes
  FOR t IN (SELECT DISTINCT table_name FROM dba_tab_cols WHERE owner = 'U8' AND reservable_column = 'YES') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE u8."' || t.table_name || '" PURGE';
  END LOOP;
  FOR u IN (SELECT username FROM dba_users WHERE username = 'U8') LOOP
    EXECUTE IMMEDIATE 'DROP USER u8 CASCADE';
  END LOOP;
  FOR t IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name IN ('TBS_U8', 'UNDO_U8', 'UNDO_L8')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLESPACE ' || t.tablespace_name || ' INCLUDING CONTENTS AND DATAFILES';
  END LOOP;
END;
/
SET ECHO ON
SELECT COUNT(*) AS queda_u8 FROM dba_users WHERE username = 'U8';
