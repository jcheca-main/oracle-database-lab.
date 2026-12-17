# _lote.sh · el lote nocturno: dos transferencias cruzadas a la vez (L1: 201 -> 202 de 10; L2: 202 -> 201 de 20).
#   Cada una deja su resultado (OK o el error) en U8.L8_LOTE. Lo usan provocar y validar.
lote() {
  sesion_bg L1 "$U8" <<'SQL'
EXEC DBMS_APPLICATION_INFO.SET_MODULE('L8-C02', 'lote L1')
DECLARE e VARCHAR2(60);
BEGIN l8_transferir(201, 202, 10); INSERT INTO l8_lote VALUES (SYSTIMESTAMP, 'L1 201->202', 'OK'); COMMIT;
EXCEPTION WHEN OTHERS THEN e := SUBSTR(SQLERRM, 1, 60); ROLLBACK;
  INSERT INTO l8_lote VALUES (SYSTIMESTAMP, 'L1 201->202', e); COMMIT; RAISE;
END;
/
SQL
  espera 0.5
  sesion_bg L2 "$U8" <<'SQL'
EXEC DBMS_APPLICATION_INFO.SET_MODULE('L8-C02', 'lote L2')
DECLARE e VARCHAR2(60);
BEGIN l8_transferir(202, 201, 20); INSERT INTO l8_lote VALUES (SYSTIMESTAMP, 'L2 202->201', 'OK'); COMMIT;
EXCEPTION WHEN OTHERS THEN e := SUBSTR(SQLERRM, 1, 60); ROLLBACK;
  INSERT INTO l8_lote VALUES (SYSTIMESTAMP, 'L2 202->201', e); COMMIT; RAISE;
END;
/
SQL
  wait
}
