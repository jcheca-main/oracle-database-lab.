-- C04 · fase 6 · observar
@@../../_formato
ALTER SESSION SET CONTAINER = FREEPDB1;
SET ECHO OFF
PROMPT == Qué ha cambiado
SELECT id_cuenta, saldo FROM u8.cuenta WHERE id_cuenta = 400;
PROMPT
PROMPT == Variante de examen: «Dos usuarios leen 1000, uno suma 100 y otro 200. ¿Saldo final con READ COMMITTED?»
PROMPT    1100 o 1200: el último en escribir pisa al otro. READ COMMITTED no lo impide (cada sentencia es correcta).
PROMPT    Curas: (1) SELECT ... FOR UPDATE (pesimista); (2) UPDATE ... SET saldo = saldo + x (sin lectura previa);
PROMPT    (3) columna VERSION y WHERE version = :v_leida (optimista: 0 filas = alguien cambió la fila antes).
PROMPT
PROMPT == Lo que debes retener
PROMPT    1. La actualización perdida no da error ni espera: solo la encuentra quien revisa el código o los datos.
PROMPT    2. Leer, calcular fuera y escribir un valor absoluto es el patrón que la provoca.
PROMPT    3. La corrección serializa a los que tocan la misma fila: es el precio, y es correcto pagarlo.
