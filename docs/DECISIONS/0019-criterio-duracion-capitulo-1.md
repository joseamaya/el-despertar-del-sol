# 0019 · El criterio de salida de F11 deja de pedir 90–100 minutos

**Fecha:** 2026-12-05 · **Estado:** aceptada (decidida por el desarrollador)

## Contexto
El criterio de salida de F11 (GDD §15, `capitulo-1.md` §8) era: «el Capítulo I se juega de
principio a fin (90–100 min) en build exportada, Windows y Linux».

Medido con todo el capítulo hecho (`rendimiento/2026-12-ritmo-f11.md`):
- el bot tarda **~22–23 min**;
- una persona, **unos 28–40 min**;
- la regla de `capitulo-1.md` §5 (ninguna parte pasa de 20 min sin combate) se cumple.

Llegar a 90 minutos pedía triplicar el contenido: semanas de trabajo, no los días que quedan
de F11.

Las opciones eran:
- **ajustar el criterio;**
- **mantenerlo y alargar F11** con misiones nuevas;
- **estirar lo que hay:** más enemigos, caminos más largos.

## Decisión
**Se ajusta el criterio.** F11 se cierra cuando el Capítulo I se juega de principio a fin en
build exportada, Windows y Linux, con su duración medida como dato.

Alargar el capítulo es una decisión de alcance para después de la prueba con jugadores
(F12), con lo que diga esa prueba: más misiones, misiones más largas o un centro con más que
hacer. No se alarga con relleno.

## Consecuencias
- **El criterio cambia** en el GDD §15, en `capitulo-1.md` §8 y en la sección «Fase actual»
  de `AGENTS.md`.
- **La duración prevista** de `capitulo-1.md` (90–100 min) queda como objetivo de diseño, no
  como requisito de F11.
- **F12** debe preguntar a los jugadores si el capítulo se queda corto.

## Cuándo revisarla
- Con la partida cronometrada del desarrollador (tarea 12 de F11).
- Con la prueba de F12.
