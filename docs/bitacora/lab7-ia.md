He leído la política de uso de IA de la asignatura.

# Declaración de uso de IA · Lab 7 · E017

<!--
CÓMO SE RELLENA (léelo y borra este comentario si quieres; el script de evaluación lo ignora)
- La PRIMERA línea es obligatoria y no se toca: «He leído la política de uso de IA de la asignatura.»
- Copia este archivo como docs/bitacora/lab7-ia.md (junto a lab7-respuestas.md) y pon tu código en el título.
  Cada laboratorio tiene el suyo: el del Lab 6 (lab6-ia.md) no se toca.
- Si NO has usado IA: deja solo la línea «No he usado IA.» y borra la entrada de ejemplo.
- Si la has usado: borra la línea «No he usado IA.» y escribe UNA entrada por cada uso, con los 7 campos.
  Un campo vacío es una entrada incompleta (D3: −0,5 por entrada).
- Preguntar a la IA como tutor o corregir la ortografía de un texto propio está permitido: decláralo también.
  Si no copiaste código, escribe «no aplica» en «Código recibido» y en «Evidencia de ejecución» (no cuentan como vacíos).
  Los demás campos son siempre obligatorios.
- Una entrada con TODOS los campos vacíos (la de ejemplo sin tocar) no cuenta: se ignora.
- El código copiado de una IA puntúa si lo EJECUTAS en tu contenedor, lo EXPLICAS con tus palabras,
  dices para qué lo usaste y adjuntas aquí el código y el prompt LITERAL.
-->

Si he utilizado la IA como tutor del trabajo para que me ayude a poder realizar el laboratorio. Segun iba haciendo las cosas que ponia en el documento, he ido chekando que todo fuera bien y si tenia algun tipo d eproblema o duda, esta me lo intentaba solucionar. 

## Entrada 1
- **Herramienta:** ChatGPT
- **Prompt (literal, copiado tal cual):**
```text
	ALTER SESSION SET CONTAINER = FREEPDB1; SHOW CON_NAME q es lo que hace esta linea de SQL?
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```sql
ALTER SESSION SET CONTAINER = FREEPDB1;
SHOW CON_NAME
```
- **Dónde lo usé (parte, script o pregunta):** Parte A, preparación y comprobación del entorno; issue #9 y rama 
- **Propósito (para qué lo necesitaba):** Comprobar la base de datos.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** La primera orden cambia el contexto de la sesión a la PDB y la segunda comprueba en cuál estoy.
- **Evidencia de ejecución (archivo de docs/bitacora/lab7/evidencia con mi cabecera):** -- 
