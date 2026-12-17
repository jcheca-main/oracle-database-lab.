#!/usr/bin/env bash
# C06 · fase 4 · solucionar: dimensionar el undo para la transacción más grande (aquí, unos 45 MB) con margen.
#   Partir la carga con COMMIT por lotes también evita ORA-30036, pero provoca ORA-01555 a quien lea a la vez (C05).
source "$(dirname "$0")/../../_comun.sh"
titulo "C06 · solucionar · espacio para el undo"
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
SELECT tablespace_name, ROUND(bytes / 1048576) AS mb, autoextensible FROM dba_data_files WHERE tablespace_name = 'UNDO_L8';
SQL
