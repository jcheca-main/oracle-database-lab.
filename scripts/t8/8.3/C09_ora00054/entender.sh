#!/usr/bin/env bash
# C09 · fase 2 · entender: un segundo trabajador y el cambio de esquema del sábado
source "$(dirname "$0")/../../_comun.sh"
titulo "C09 · entender · NOWAIT y un ALTER TABLE con transacciones abiertas"
sesion APP "$U8" <<'SQL'
-- un segundo trabajador de cobros intenta el pago 1 sin esperar
SELECT id_pago FROM pago_pendiente WHERE id_pago = 1 FOR UPDATE NOWAIT;
-- el script de mantenimiento: ampliar ESTADO a 12 caracteres
ALTER TABLE pago_pendiente MODIFY (estado VARCHAR2(12));
SQL
paso "Los dos fallan al instante con ORA-00054 (resource busy): NOWAIT por diseño; el DDL, porque por defecto no espera"
