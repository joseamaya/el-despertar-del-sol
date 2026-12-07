# 0022 · F12 empieza en paralelo con el cierre de F11

**Fecha:** 2026-12-07 · **Estado:** aceptada (decidida por el desarrollador)

## Contexto
- **Lo que falta de F11:** el criterio de salida pide el Capítulo I jugado de principio a
  fin en build exportada, en Windows y Linux, con su duración medida. Linux está medido (el
  bot, unos 22 min). En Windows, el desarrollador ha jugado parte del capítulo, pero aún no
  entero.
- **Lo demás de F11 está hecho:** tareas 1–10, el mando revisado (#160) y la vista previa
  `0.3-capitulo-1` publicada para quienes jugaron la 0.2 (`0021`).
- **La regla de `AGENTS.md`:** nada de la fase siguiente se adelanta. Esperar sin avanzar
  frena el proyecto, como pasó con la prueba de la 0.2 (`0016`).

## Decisión
1. **F12 · Arte objetivo empieza ya,** con su backlog (`docs/fases/F12-backlog.md`) y la
   semana 0 por delante.
2. **F11 sigue abierta** solo para su criterio de salida: una partida entera en Windows,
   cronometrada, del desarrollador o de un jugador de la vista previa. Con ella se pasa
   `phase-gate` y se escribe la nota de cierre de F11.
3. **Si esa partida encuentra un fallo que impide terminar,** tiene prioridad sobre F12 y
   se arregla en la build `0.3-capitulo-1` (`0021`, punto 4).
4. **Lo que hace F12 no entra en la 0.3** mientras se reparte.

## Consecuencias
- **`AGENTS.md`, «Fase actual»:** F12 como fase actual, con F11 pendiente de su cierre.
- **`F11-backlog.md`:** la tarea 14 espera esa partida.
- **El GDD §15** no cambia: el orden de las fases es el mismo.

## Cuándo revisarla
Cuando llegue la partida entera en Windows (F11 se cierra), o si al cerrar la semana 0 de
F12 F11 sigue sin esa partida.
