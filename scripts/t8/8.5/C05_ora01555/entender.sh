#!/usr/bin/env bash
# C05 · fase 2 · entender: el informe de cierre (R) recorre MOVIMIENTO despacio; mientras, la actualización por
#   lotes (W) reescribe la tabla en 200 lotes con COMMIT. A los 20 s el informe necesita un undo que ya no existe.
source "$(dirname "$0")/../../_comun.sh"
titulo "C05 · entender · el informe de cierre y los lotes, a la vez"
informe_y_lotes
paso "El informe lee una foto CONSISTENTE (el SCN de apertura del cursor); para reconstruirla necesita el undo de los lotes"
