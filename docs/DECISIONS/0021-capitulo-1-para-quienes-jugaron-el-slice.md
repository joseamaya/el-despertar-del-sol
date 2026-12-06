# 0021 · El Capítulo I, como vista previa, para quienes jugaron la 0.2

**Fecha:** 2026-12-06 · **Estado:** aceptada (decidida por el desarrollador)

## Contexto
- **Lo que piden los jugadores:** los que jugaron la `0.2-slice` publicada quieren jugar el
  Capítulo I entero.
- **Lo que hay:** el capítulo se juega de principio a fin en build exportada. El
  desarrollador lo ha jugado en Windows.
- **Lo que decía `0020`:** la prueba con jugadores (F13) va después del arte objetivo (F12),
  para que la primera impresión sea la final.

## Decisión
1. **Se reparte ya el Capítulo I** como vista previa, con el arte provisional, a quien lo
   pida. Versión **`0.3-capitulo-1`**, publicada como pre-release `v0.3-capitulo-1`
   igual que la 0.2 (`0016`).
2. **No es la prueba de F13.** Lo que digan sirve para F11 (duración, fallos, Windows y
   mando) y para F12 (qué les hace notar que no está terminado, propuesta de arte §6).
3. **F13 sigue después del arte,** con jugadores nuevos si se puede. Los de esta vista
   previa ya conocen el juego, y sus respuestas se marcan aparte.
4. **La build no cambia mientras se reparte,** salvo un fallo que impida terminar (como en
   `0013`, punto 8).

Guía para repartirla: `docs/fases/F11-guia-capitulo.md`.

## Consecuencias
- **`project.godot`:** `config/version` pasa de `0.2-slice` a `0.3-capitulo-1`.
- **La `0.2-slice`** sigue publicada; su encuesta (F11, tarea 13) sigue abierta.
- **Riesgo aceptado:** quienes jueguen esta vista previa verán el arte provisional del
  capítulo entero. Por eso F13 prefiere jugadores nuevos.

## Cuándo revisarla
Al cerrar F11, con lo que haya llegado: si algo pide cambiar el plan de F12.
