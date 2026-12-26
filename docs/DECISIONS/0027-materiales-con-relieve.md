# 0027 · Escenario con materiales y relieve

**Fecha:** 2026-12-24 · **Estado:** aceptada (pedida por el desarrollador)

## Contexto
- Al jugar la muestra del prólogo, el desarrollador pidió realismo en el escenario: el humo parecía
  una cinta y el resto, maqueta de colores planos. Los personajes quedan para el final.
- El GDD (§10) decía «pocas texturas (colores planos + detalles pintados)» y `0026`, «el estilo no
  cambia». **Esta decisión cambia los dos, solo para el escenario.**

## Decisión
- **Piedra, paja, adobe, tierra, pasto, roca y camino tienen textura y relieve.** El color sigue
  saliendo de la paleta de cada nivel, así que las luces ya elegidas se conservan.
- **Las texturas las genera el proyecto** (`tools/textures/`), sin fotos ni descargas.
- **Los cerros y los apus se modelan con erosión simulada.** Los dos apus más altos llevan nieve.
- **El humo, las nubes y el suelo** se redibujan con el mismo criterio.

## Consecuencias
- Los personajes, todavía de colores planos, contrastan más con el escenario. Es lo siguiente.
- Un color de la paleta que nombre un material nuevo se añade en `SurfaceKind`.
- Sigue el renderer Mobile y el objetivo de 60 FPS en el equipo de referencia (`0004`).

## Cuándo revisarla
Después de que el desarrollador lo juegue. Si las texturas propias no bastan, la alternativa son
fotografías CC0, que habría que descargar y registrar.
