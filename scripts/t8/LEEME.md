# Kit del Tema 8 · Concurrencia y undo (Laboratorio 8)

Este kit acompaña al **PPTX del Laboratorio 8** y a la **guía del Laboratorio 8 (docx)**. Todo se ejecuta con tres
órdenes: `caso8`, `t8` e `incidente8` (llevan un 8 para no pisar los alias `caso`, `t6` e `incidente` del Lab 7).
Funciona en el contenedor **oralab-26ai** (Oracle AI Database 26ai Free, PDB FREEPDB1) con su propio banco **U8**,
el mismo de las demos de la Unidad 8.

## 1 · Dejarlo listo (una sola vez, unos 3 minutos)

```bash
# 1. Descarga kit-t8-lab8.zip del aula virtual (queda en la carpeta Descargas de Windows)
# 2. En Ubuntu (WSL2), dentro de tu repositorio:
cd ~/oracle-database-lab
cp /mnt/c/Users/$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')/Downloads/kit-t8-lab8.zip /tmp/
unzip -o /tmp/kit-t8-lab8.zip -d scripts/          # crea scripts/t8/
bash scripts/t8/instalar.sh                        # comprueba la base y crea los alias caso8, t8, incidente8
source ~/.bashrc
caso8 --preparar                                   # crea el banco U8 (unos 20 s; repetible)
caso8 --lista                                      # los 15 casos; ★ = evaluables
t8 bloqueos                                        # prueba: la caja de herramientas responde
```

## 2 · Los casos: seis fases, siempre las mismas

| Fase | Orden | Qué hace |
|---|---|---|
| 1 | `caso8 C01 provocar` | deja la base con el problema del enunciado |
| 2 | `caso8 C01 entender` | el síntoma que ve el usuario, con números |
| 3 | `caso8 C01 diagnosticar` | las vistas y herramientas que encuentran la causa |
| 4 | `caso8 C01 solucionar` | la solución de referencia (**inténtalo antes tú**) |
| 5 | `caso8 C01 validar` | cada línea dice `OK` o `FALLO` |
| 6 | `caso8 C01 observar` | qué ha cambiado, la pregunta de examen y lo que debes retener |

`caso8 --ref C01 validar` muestra la salida de referencia de esa fase. Cada fase guarda su salida en
`scripts/t8/salidas/` y, si `config/.env` tiene `ESTUDIANTE="E0NN"`, su **evidencia** con cabecera en
`docs/bitacora/lab8/evidencia/casos/`. Para ver las fases en dos terminales a la vez (quien bloquea y quien espera),
los casos lanzan las sesiones en segundo plano y te dicen qué está pasando.

**Los ★ (evaluables en el Lab 8 y temas fijos de la certificación):** C01 a C06, C09 y C12 a C15. **Sin ★** (C07, C08, C10 y C11): amplían la preparación de 1Z0-182/1Z0-183.

| Sección | Casos |
|---|---|
| 8.1 Consultas | C07 NOT IN y NULL |
| 8.2 Transacciones | C13★ SAVEPOINT, ROLLBACK TO y LOCK TABLE · C08 atomicidad y DDL |
| 8.3 Concurrencia y bloqueos | C01★ sesión bloqueadora · C02★ interbloqueo · C03★ FK sin índice · C04★ actualización perdida · C09★ ORA-00054, NOWAIT y SKIP LOCKED · C14★ READ COMMITTED frente a READ ONLY y SERIALIZABLE |
| 8.4 Aislamiento y técnicas de 26ai | C10 write skew y SERIALIZABLE · C11 RESERVABLE y prioridades |
| 8.5 Undo y recuperación | C05★ ORA-01555 · C06★ ORA-30036 · C12★ recuperación de la instancia (**reinicia la base**) · C15★ flashback, undo temporal y cambio de undo |

## 3 · La caja de herramientas `t8`

```
t8 bloqueos             árbol de bloqueos: quién bloquea, quién espera, objeto, y la orden KILL   (PB-8 A)
t8 locks [TABLA|-]      V$LOCK legible: TX/TM, modo que tiene y que pide
t8 transacciones        transacciones abiertas: desde cuándo, undo que usan (USED_UBLK/UREC)
t8 matar SID            termina una sesión (su transacción se DESHACE)
t8 interbloqueo         el grafo del último ORA-00060 (de la traza, sin salir de SQL)        (PB-8 B)
t8 alert [min] [texto]  el alert log de los últimos minutos, filtrado
t8 undo                 undo de la PDB: tamaño, AUTOEXTENSIBLE, retención y V$UNDOSTAT       (PB-8 E y F)
t8 fk [ESQUEMA]         claves ajenas sin índice y el CREATE INDEX que falta                  (PB-8 A)
t8 parametros           parámetros de concurrencia y undo
t8 fra [--liberar]      ocupación de la zona de recuperación
```

## 4 · Playbook

`playbooks/PB-8_concurrencia-y-undo.md`: qué hacer ante cada síntoma (espera, ORA-00060, ORA-00054, resultado
incorrecto, ORA-01555, ORA-30036). Los incidentes se resuelven con él.

## 5 · El banco de incidentes (Parte D del Lab 8)

```bash
incidente8 --mios               # tus 2 incidentes (uno de bloqueos y otro de undo o SQL; salen de tu E0NN)
incidente8 INC-8NN romper       # rompe la base con TU semilla (cuentas, importes y umbrales distintos)
incidente8 INC-8NN pistas       # el ticket, el síntoma y por dónde empezar (sin la solución)
incidente8 INC-8NN verificar    # OK / FALLO; tu evidencia queda en docs/bitacora/lab8/evidencia/incidentes/
```

## 6 · Limpieza y problemas frecuentes

- `caso8 --preparar` devuelve el banco U8 a su punto de partida (repetible); `caso8 --limpiar` lo borra todo y
  devuelve el undo y MAX_IDLE_BLOCKER_TIME a sus valores de partida.
- «Falta el banco U8»: `caso8 --preparar`.
- Una fase se queda esperando más de un minuto: en otra terminal, `t8 bloqueos`. Es lo que el caso enseña; si no
  termina, `caso8 --preparar` mata las sesiones de U8 y lo deja todo limpio.
- C12 reinicia la instancia: no lo ejecutes con otro trabajo abierto en la base.
- Los tiempos de tus salidas varían respecto a la referencia; lo que importa es el orden de magnitud y que `validar` diga `OK`.
