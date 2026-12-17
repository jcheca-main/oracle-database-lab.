#!/usr/bin/env bash
# C15 · fase 2 · entender: el cliente de la cuenta 77 ya no ve sus movimientos
source "$(dirname "$0")/../../_comun.sh"
titulo "C15 · entender · el extracto de la cuenta 77 sale vacío"
sesion APP "$U8" <<'SQL'
SELECT COUNT(*) AS movimientos_77 FROM movimiento WHERE id_cuenta = 77;
SQL
paso "El DELETE está confirmado: ROLLBACK ya no sirve. No hay copia de esta mañana y la base está en NOARCHIVELOG"
paso "Pero el undo de ese DELETE sigue ahí mientras lo cubra la retención: es lo que usa la consulta flashback"
