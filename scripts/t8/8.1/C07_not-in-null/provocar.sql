-- C07 · fase 1 · provocar: la lista de segmentos vetados para la campaña recibe una fila vacía (NULL)
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
DROP TABLE IF EXISTS u8.l8_vetado PURGE;
CREATE TABLE u8.l8_vetado (segmento VARCHAR2(10));
INSERT INTO u8.l8_vetado VALUES ('PREMIUM');
INSERT INTO u8.l8_vetado VALUES (NULL);
COMMIT;
CREATE OR REPLACE VIEW u8.l8_campana AS
  SELECT id_cliente, nombre FROM u8.cliente WHERE segmento NOT IN (SELECT segmento FROM u8.l8_vetado);
