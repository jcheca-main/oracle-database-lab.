# _ventas.sh · tres taquillas venden 10 entradas cada una a la vez (V1, V2, V3); cada venta tarda 3 s en confirmarse
#   (el cobro con tarjeta). Muestra cuánto tarda el UPDATE de cada taquilla.
ventas() {
  printf "DELETE FROM u8.l8_stock WHERE id_producto = 1;\nINSERT INTO u8.l8_stock VALUES (1, 'Entradas concierto', 100);\nCOMMIT;\n" | dba > /dev/null   # con RESERVABLE, «SET unidades = 100» no se admite
  for i in 1 2 3; do
    sesion_bg "V$i" "$U8" <<SQL
EXEC DBMS_APPLICATION_INFO.SET_MODULE('L8-C11', 'taquilla $i')
SET TIMING ON
UPDATE l8_stock SET unidades = unidades - 10 WHERE id_producto = 1;
SET TIMING OFF
EXEC DBMS_SESSION.SLEEP(3)
COMMIT;
SQL
    espera 0.4
  done
  espera 1.5
  sesion DBA "/ as sysdba" <<'SQL'
SELECT action, event FROM v$session WHERE module = 'L8-C11' ORDER BY action;
SQL
  wait
}
