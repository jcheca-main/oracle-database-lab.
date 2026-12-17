#!/usr/bin/env bash
# C06 · fase 6 · observar
source "$(dirname "$0")/../../_comun.sh"
titulo "C06 · observar"
cat <<'TXT'
== ORA-01555 frente a ORA-30036: el mismo undo, dos errores opuestos
                      ORA-01555 (C05)                    ORA-30036 (C06)
   Lo recibe          el LECTOR (consulta larga)          el ESCRITOR (transacción grande)
   Qué falta          undo CONFIRMADO ya reutilizado      sitio para undo NUEVO
   En V$UNDOSTAT      SSOLDERRCNT > 0                     NOSPACEERRCNT > 0
   RETENTION GUARANTEE lo evita                           lo hace más probable

== Variante de examen: «Una carga falla con ORA-30036. ¿Qué es lo PRIMERO que compruebas?»
   El tamaño y la autoextensión de los ficheros del undo (DBA_DATA_FILES) y el espacio UNEXPIRED/ACTIVE
   (DBA_UNDO_EXTENTS). Mide el undo de la transacción en pruebas (V$TRANSACTION.USED_UBLK) y dimensiona con margen.

== Lo que debes retener
   1. La transacción más grande marca el tamaño mínimo del undo.
   2. COMMIT por lotes no es una cura gratis: traslada el problema a los lectores (ORA-01555).
   3. TEMP_UNDO_ENABLED = TRUE manda el undo de las tablas TEMPORALES al tablespace temporal (menos undo y redo).
TXT
paso "En el aula se vuelve a UNDOTBS1 y se borra UNDO_L8"
undo_normal
