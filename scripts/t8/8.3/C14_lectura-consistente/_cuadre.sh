# _cuadre.sh · el informe de cuadre (R) suma los saldos dos veces con 3 s entre medias; a la vez, un ingreso de 500 € (W)
#   se confirma en la cuenta 1. $1 = la primera orden de la transacción del informe (vacía = READ COMMITTED).
cuadre() {
  printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta = 1;\nCOMMIT;\n" | dba > /dev/null
  sesion_bg R "$U8" <<SQL
$1
VARIABLE t1 NUMBER
EXEC SELECT SUM(saldo) INTO :t1 FROM cuenta
EXEC DBMS_SESSION.SLEEP(3)
SELECT 'DIFERENCIA=' || (SUM(saldo) - :t1) AS cuadre FROM cuenta;
COMMIT;
SQL
  espera 1
  sesion W "$U8" <<'SQL'
UPDATE cuenta SET saldo = saldo + 500 WHERE id_cuenta = 1;
COMMIT;
SQL
  wait
}
