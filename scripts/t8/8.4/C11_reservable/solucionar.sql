-- C11 · fase 4 · solucionar (26ai): columna RESERVABLE. Cada venta RESERVA su cantidad en un diario y la aplica al
--   confirmar; la CHECK se comprueba contando las reservas pendientes. Condición: actualizaciones incrementales
--   (unidades = unidades - x) y la tabla con clave primaria.
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER TABLE u8.l8_stock MODIFY (unidades RESERVABLE);
SELECT column_name, reservable_column FROM dba_tab_cols WHERE owner = 'U8' AND table_name = 'L8_STOCK' AND column_name = 'UNIDADES';
SELECT table_name AS diario_de_reservas FROM dba_tables WHERE owner = 'U8' AND table_name LIKE 'SYS_RESERVJRNL%';
