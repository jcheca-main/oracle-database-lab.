#!/usr/bin/env bash
# C11 · fase 2 · entender: el día de la venta, tres taquillas a la vez sobre la misma fila
source "$(dirname "$0")/../../_comun.sh"
source "$(dirname "$0")/_ventas.sh"
titulo "C11 · entender · tres taquillas venden a la vez"
ventas | grep -aE 'Elapsed|ACTION|taquilla|ORA-'
paso "Cada taquilla espera a la anterior: 0 s, unos 3 s y unos 6 s. Con cien taquillas, una cola de minutos"
