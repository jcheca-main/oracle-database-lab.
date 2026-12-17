# _guardia.sh · Alba (AL) y Bruno (BR) piden a la vez salir de la guardia con U8.L8_SALIR_GUARDIA
salir_a_la_vez() {
  printf "UPDATE u8.guardia SET de_guardia = 'S';\nCOMMIT;\n" | dba > /dev/null
  sesion_bg AL "$U8" <<SQL
$1
EXEC l8_salir_guardia('ALBA')
SQL
  espera 0.5
  sesion_bg BR "$U8" <<SQL
$1
EXEC l8_salir_guardia('BRUNO')
SQL
  wait
}
