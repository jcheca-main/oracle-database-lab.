-- C02 · fase 2 · entender: lo que ve el negocio por la mañana. El lote dejó una transferencia hecha y otra no.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
COLUMN paso FORMAT A12
COLUMN resultado FORMAT A60
SELECT TO_CHAR(cuando, 'HH24:MI:SS') AS hora, paso, resultado FROM u8.l8_lote ORDER BY cuando;
SELECT id_cuenta, saldo FROM u8.cuenta WHERE id_cuenta IN (201, 202) ORDER BY 1;
-- El dinero no se pierde (la suma sigue siendo 2000): la víctima deshizo su transferencia entera. Pero falta una.
SELECT SUM(saldo) AS suma FROM u8.cuenta WHERE id_cuenta IN (201, 202);
