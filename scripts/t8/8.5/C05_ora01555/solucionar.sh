#!/usr/bin/env bash
# C05 · fase 4 · solucionar: espacio para que el undo confirmado sobreviva lo que dura el informe más largo
#   (autoextensión) y una retención mayor que esa duración. Con autoextensión, Oracle ajusta la retención
#   (TUNED_UNDORETENTION) a la consulta más larga. Lo que NO se hace: bajar la retención ni confirmar más a menudo.
source "$(dirname "$0")/../../_comun.sh"
titulo "C05 · solucionar · espacio y retención para el undo"
sesion DBA "/ as sysdba" <<'SQL'
DECLARE v VARCHAR2(400);
BEGIN
  FOR f IN (SELECT file_name FROM dba_data_files WHERE tablespace_name = 'UNDO_L8') LOOP
    v := 'ALTER DATABASE DATAFILE ''' || f.file_name || ''' RESIZE 200M';
    EXECUTE IMMEDIATE v; DBMS_OUTPUT.PUT_LINE(v);
    v := 'ALTER DATABASE DATAFILE ''' || f.file_name || ''' AUTOEXTEND ON NEXT 50M MAXSIZE 2G';
    EXECUTE IMMEDIATE v; DBMS_OUTPUT.PUT_LINE(v);
  END LOOP;
END;
/
ALTER SYSTEM SET undo_retention = 1800;
SELECT tablespace_name, ROUND(bytes / 1048576) AS mb, autoextensible FROM dba_data_files WHERE tablespace_name = 'UNDO_L8';
SELECT name, value FROM v$parameter WHERE name = 'undo_retention';
SQL
