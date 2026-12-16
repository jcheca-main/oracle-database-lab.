-- C07 · fase 4 · solucionar: NOT EXISTS compara fila a fila (el NULL de la lista no contamina) y se dice
--   explícitamente qué pasa con los clientes SIN segmento (aquí, no reciben la campaña)
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE OR REPLACE VIEW u8.l8_campana AS
  SELECT c.id_cliente, c.nombre FROM u8.cliente c
  WHERE  c.segmento IS NOT NULL
  AND    NOT EXISTS (SELECT 1 FROM u8.l8_vetado v WHERE v.segmento = c.segmento);
