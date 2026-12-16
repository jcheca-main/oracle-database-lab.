#!/usr/bin/env bash
# C09 · fase 4 · solucionar: (1) los trabajadores de la cola usan SKIP LOCKED: se llevan los pagos libres sin esperar;
#   (2) el DDL espera a que termine el cobro (DDL_LOCK_TIMEOUT) en lugar de fallar al instante.
source "$(dirname "$0")/../../_comun.sh"
titulo "C09 · solucionar · SKIP LOCKED para la cola y DDL_LOCK_TIMEOUT para el cambio de esquema"
sesion W2 "$U8" <<'SQL'
SELECT id_pago, importe FROM pago_pendiente WHERE estado = 'PENDIENTE' ORDER BY id_pago FOR UPDATE SKIP LOCKED;
ROLLBACK;
SQL
sesion_bg DDL "$U8" <<'SQL'
ALTER SESSION SET ddl_lock_timeout = 60;
SET TIMING ON
ALTER TABLE pago_pendiente MODIFY (estado VARCHAR2(12));
SQL
espera 5
paso "El cobro termina (aquí se cierra su sesión): en ese instante el ALTER TABLE consigue la tabla"
matar L8-C09
wait
