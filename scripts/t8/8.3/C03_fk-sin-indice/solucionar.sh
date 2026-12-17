#!/usr/bin/env bash
# C03 · fase 4 · solucionar: indexar la columna de la clave ajena. Con el índice, Oracle comprueba «¿tiene hijos esta
#   cuenta?» en el índice y bloquea solo lo necesario: el DELETE ya no pide el TM S(4) sobre toda la tabla hija.
source "$(dirname "$0")/../../_comun.sh"
titulo "C03 · solucionar · el índice que falta"
paso "1) Lo urgente: se terminan las dos sesiones (la baja se relanza después; la cafetería reintenta su apunte)"
matar L8-C03
paso "2) La causa: CREATE INDEX ... ONLINE (no impide el DML mientras se construye)"
sesion DBA "/ as sysdba" <<'SQL'
SET TIMING ON
CREATE INDEX u8.ix_mov_cuenta ON u8.movimiento (id_cuenta) ONLINE;
SET TIMING OFF
SELECT index_name, column_name, column_position FROM dba_ind_columns WHERE index_owner = 'U8' AND index_name = 'IX_MOV_CUENTA';
SQL
