-- C07 · fase 2 · entender: marketing lanza la campaña y no sale ningún correo
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT COUNT(*) AS destinatarios FROM u8.l8_campana;
SELECT segmento, COUNT(*) AS clientes FROM u8.cliente GROUP BY segmento ORDER BY segmento;
