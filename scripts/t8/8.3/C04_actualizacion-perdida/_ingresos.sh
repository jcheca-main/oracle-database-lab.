# _ingresos.sh · tres ingresos de 100 en la cuenta 400 a la vez (I1, I2, I3), con el procedimiento U8.L8_INGRESAR
ingresos() {
  printf "UPDATE u8.cuenta SET saldo = 1000 WHERE id_cuenta = 400;\nCOMMIT;\n" | dba > /dev/null
  for i in 1 2 3; do
    sesion_bg "I$i" "$U8" <<SQL
EXEC DBMS_APPLICATION_INFO.SET_MODULE('L8-C04', 'ingreso $i')
EXEC l8_ingresar(400, 100)
SQL
    espera 0.3
  done
  wait
}
