#!/usr/bin/env bash
# C14 · fase 2 · entender: el cuadre falla aunque nadie haya hecho nada mal
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_cuadre.sh"
titulo "C14 · entender · el informe suma dos veces; en medio, un ingreso de 500 € se confirma"
cuadre ""
paso "READ COMMITTED: cada SELECT ve lo confirmado al EMPEZAR esa sentencia. La segunda suma ve el ingreso: no cuadra"
