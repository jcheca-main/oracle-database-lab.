-- =====================================================================================================
-- 00_preparar.sql · kit t8 (Laboratorio 8) · crea o devuelve a su punto de partida el banco U8 (entorno Fintech)
-- Qué hace: termina las sesiones que hayan quedado de casos o incidentes, vuelve al undo normal (UNDOTBS1),
--   borra y recrea el tablespace TBS_U8 y el usuario U8 con las tablas de la Unidad 8 (CLIENTE, CUENTA,
--   MOVIMIENTO con la FK SIN índice a propósito, PAGO_PENDIENTE y GUARDIA) y el registro de incidentes del Lab 8.
-- Es el mismo banco de las demostraciones de la Unidad 8 (scripts-tema8): las diapositivas y anexos del PPTX de la Unidad 8 valen tal cual.
-- Efectos: no toca TIENDASUR ni ningún esquema de los labs anteriores. Dura unos 20 s. Repetible.
-- Errores esperados: ninguno
-- =====================================================================================================
@@_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF FEEDBACK OFF
-- sesiones que dejaron los casos o los incidentes (pantallas abiertas en segundo plano)
BEGIN
  FOR s IN (SELECT sid, serial# FROM v$session WHERE username = 'U8') LOOP
    BEGIN EXECUTE IMMEDIATE 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.serial# || ''' IMMEDIATE';
    EXCEPTION WHEN OTHERS THEN NULL; END;
  END LOOP;
END;
/
EXEC DBMS_SESSION.SLEEP(2)
-- parámetros que cambian los casos C01, C05, C06 y los incidentes: a su valor de partida
ALTER SYSTEM SET max_idle_blocker_time = 0;
ALTER SYSTEM SET undo_retention = 900;
ALTER SYSTEM SET undo_tablespace = UNDOTBS1;
EXEC DBMS_SESSION.SLEEP(2)
BEGIN
  FOR t IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name IN ('UNDO_U8', 'UNDO_L8', 'UNDO_L8B')) LOOP
    BEGIN EXECUTE IMMEDIATE 'DROP TABLESPACE ' || t.tablespace_name || ' INCLUDING CONTENTS AND DATAFILES';
    EXCEPTION WHEN OTHERS THEN NULL; END;
  END LOOP;
END;
/
BEGIN
  -- una tabla con columnas RESERVABLE (C11) tiene su diario SYS_RESERVJRNL_nnn: DROP USER falla con ORA-55727 si no se borra antes
  FOR t IN (SELECT DISTINCT table_name FROM dba_tab_cols WHERE owner = 'U8' AND reservable_column = 'YES') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE u8."' || t.table_name || '" PURGE';
  END LOOP;
  FOR u IN (SELECT username FROM dba_users WHERE username = 'U8') LOOP
    EXECUTE IMMEDIATE 'DROP USER u8 CASCADE';
  END LOOP;
  FOR t IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name = 'TBS_U8') LOOP
    EXECUTE IMMEDIATE 'DROP TABLESPACE tbs_u8 INCLUDING CONTENTS AND DATAFILES';
  END LOOP;
END;
/
SET ECHO ON FEEDBACK ON
CREATE TABLESPACE tbs_u8 DATAFILE 'tbs_u8_01.dbf' SIZE 200M AUTOEXTEND ON NEXT 50M MAXSIZE 2G;
CREATE USER u8 IDENTIFIED BY "&PWD_DEMO" DEFAULT TABLESPACE tbs_u8 QUOTA UNLIMITED ON tbs_u8;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE PROCEDURE, CREATE SEQUENCE TO u8;
GRANT SELECT ON v_$transaction TO u8;
GRANT SELECT ON v_$database TO u8;
GRANT SELECT ON v_$session TO u8;
GRANT SELECT ON v_$mystat TO u8;
GRANT SELECT ON v_$statname TO u8;
GRANT SELECT ON v_$sql_plan_statistics_all TO u8;
GRANT SELECT ON v_$sql TO u8;
GRANT SELECT ON v_$sql_plan TO u8;
GRANT EXECUTE ON dbms_lock TO u8;
SET ECHO OFF
CREATE TABLE u8.cliente (
  id_cliente NUMBER       CONSTRAINT pk_cliente PRIMARY KEY,
  nombre     VARCHAR2(40) NOT NULL,
  pais       VARCHAR2(2)  NOT NULL,
  segmento   VARCHAR2(10)
);
CREATE TABLE u8.cuenta (
  id_cuenta  NUMBER       CONSTRAINT pk_cuenta PRIMARY KEY,
  id_cliente NUMBER       NOT NULL REFERENCES u8.cliente,
  titular    VARCHAR2(40) NOT NULL,
  saldo      NUMBER(12,2) NOT NULL CONSTRAINT ck_saldo_no_negativo CHECK (saldo >= 0),
  estado     VARCHAR2(10) DEFAULT 'ACTIVA' NOT NULL,
  version    NUMBER       DEFAULT 1 NOT NULL
);
-- MOVIMIENTO.id_cuenta es FK SIN índice: a propósito, para la demo C3 y el incidente INC-803
CREATE TABLE u8.movimiento (
  id_mov     NUMBER GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_movimiento PRIMARY KEY,
  id_cuenta  NUMBER       NOT NULL CONSTRAINT fk_mov_cuenta REFERENCES u8.cuenta,
  importe    NUMBER(12,2) NOT NULL,
  concepto   VARCHAR2(30),
  fecha      DATE DEFAULT SYSDATE NOT NULL,
  relleno    VARCHAR2(100)
);
INSERT INTO u8.cliente
  SELECT level, 'Cliente ' || level, CASE MOD(level, 4) WHEN 0 THEN 'ES' WHEN 1 THEN 'PT' WHEN 2 THEN 'FR' ELSE 'IT' END,
         CASE WHEN MOD(level, 10) = 0 THEN NULL WHEN MOD(level, 3) = 0 THEN 'PREMIUM' ELSE 'ESTANDAR' END
  FROM dual CONNECT BY level <= 2000;
INSERT INTO u8.cuenta (id_cuenta, id_cliente, titular, saldo)
  SELECT level, MOD(level - 1, 2000) + 1, 'Titular ' || level, 1000 FROM dual CONNECT BY level <= 10000;
UPDATE u8.cuenta SET titular = 'Ana'   WHERE id_cuenta = 1;
UPDATE u8.cuenta SET titular = 'Bruno' WHERE id_cuenta = 2;
UPDATE u8.cuenta SET titular = 'Carla' WHERE id_cuenta = 3;
INSERT /*+ APPEND */ INTO u8.movimiento (id_cuenta, importe, concepto, fecha, relleno)
  SELECT MOD(level - 1, 10000) + 1, ROUND(DBMS_RANDOM.VALUE(-200, 200), 2), 'Alta inicial',
         DATE '2026-01-01' + MOD(level, 300), RPAD(level || '-', 100, 'x')
  FROM dual CONNECT BY level <= 200000;
COMMIT;
-- Cola de pagos para SKIP LOCKED (8.3.4) y tabla de guardias para write skew (8.4.2)
CREATE TABLE u8.pago_pendiente (id_pago NUMBER PRIMARY KEY, id_cuenta NUMBER, importe NUMBER(12,2), estado VARCHAR2(10));
INSERT INTO u8.pago_pendiente SELECT level, level, 10 * level, 'PENDIENTE' FROM dual CONNECT BY level <= 6;
-- GUARDIA: cada médico en un bloque distinto (relleno de 2000 bytes y 4 filas intermedias que luego se borran).
-- Si las dos filas compartieran bloque, SERIALIZABLE daría ORA-08177 en vez de mostrar el write skew (8.4.2)
CREATE TABLE u8.guardia (medico VARCHAR2(10) PRIMARY KEY, de_guardia CHAR(1) NOT NULL, nota CHAR(2000) DEFAULT 'x' NOT NULL);
INSERT INTO u8.guardia (medico, de_guardia) VALUES ('ALBA', 'S');
INSERT INTO u8.guardia (medico, de_guardia) SELECT 'X' || level, 'N' FROM dual CONNECT BY level <= 4;
INSERT INTO u8.guardia (medico, de_guardia) VALUES ('BRUNO', 'S');
DELETE FROM u8.guardia WHERE medico LIKE 'X%';
COMMIT;
-- Laboratorio 8: registro de incidentes (quién rompió qué, con qué semilla y detalle) y stock para C11
CREATE TABLE u8.l8_inc_registro (inc VARCHAR2(8), alumno VARCHAR2(4), semilla NUMBER, roto DATE DEFAULT SYSDATE, detalle VARCHAR2(200));
CREATE TABLE u8.l8_stock (id_producto NUMBER CONSTRAINT pk_l8_stock PRIMARY KEY, producto VARCHAR2(30) NOT NULL,
  unidades NUMBER NOT NULL CONSTRAINT ck_l8_stock CHECK (unidades >= 0));
INSERT INTO u8.l8_stock VALUES (1, 'Entradas concierto', 100);
COMMIT;
EXEC DBMS_STATS.GATHER_SCHEMA_STATS('U8')
SET ECHO ON
SELECT table_name, num_rows FROM dba_tables WHERE owner = 'U8' ORDER BY table_name;
SELECT id_cuenta, titular, saldo FROM u8.cuenta WHERE id_cuenta <= 3 ORDER BY 1;
SELECT COUNT(*) AS l8_listo FROM u8.l8_stock;
