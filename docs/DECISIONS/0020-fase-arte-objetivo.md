# 0020 · Una fase de arte objetivo antes de la prueba con jugadores

**Fecha:** 2026-12-05 · **Estado:** aceptada (decidida por el desarrollador)

## Contexto
- **Lo que dicen los jugadores:** todos los que han probado el Capítulo I querrían verlo con el
  arte final.
- **Lo que hay hoy:** se queda lejos del GDD §10. Los personajes son un maniquí con piezas,
  los chancas son el maniquí teñido de azul, el kit del escenario sale de código a nivel de
  blockout y la interfaz no tiene tocapus.
- **Lo que no se sabe:** cuánto cuesta una pieza con el arte final, así que no se puede
  estimar el arte del capítulo.

Propuesta completa: `docs/fases/propuesta-arte-objetivo.md`.

## Decisión
Tras cerrar F11, una fase de unas 3 semanas, **F12 · Arte objetivo**, con una muestra al nivel
final:
- Cusi, Vicaquirao y el guerrero chanca;
- la apertura de Carmenca y su luz;
- la interfaz.

**Criterio de salida:** esa muestra en build exportada a 60 FPS en el equipo de referencia, y
una estimación del arte del capítulo hecha con horas medidas.

La prueba de la demo pasa a ser F13.

## Ya decidido
- **Se hace, antes de la prueba con jugadores** (2026-12-05). La demo de la prueba lleva la
  muestra con el arte final y el resto como esté.
- **Quién hace el arte:** el agente, con scripts de Blender sin ventana, guardados en el
  repositorio como el kit actual. El desarrollador dirige, revisa y aprueba, como en F3
  (`0010`, que no cuenta con que el desarrollador modele). Cambió el mismo 2026-12-05: antes
  decía «el desarrollador, en Blender».
- **El canon de la ropa chanca** (2026-12-07): *The Chanka* (2010) leído, y registrado en
  `HISTORICAL_REFERENCES.md` (`F12-canon-ropa-chanca.md`).
- **El reparto vale** (2026-12-07), con la prueba de la semana 0 (`F12-prueba-reparto.md`):
  la casa de ichu y el chanca vestido.
- **Las caras, camino (a)** (2026-12-07): se prueba una cabeza propia por script, con
  rasgos low poly sencillos y pintura facial plana, en la semana 1. Si no convence, quedan
  (b), retoques a mano o un encargo, y (c), caras lisas.

## Pendiente
- Blender MCP: no se usa para empezar. Se revisa, y se decide aparte, solo si hace falta
  (`0010`, punto 2).

## Consecuencias
- **El GDD §15 y `capitulo-1.md` §8:** se añade F12 · Arte objetivo y la prueba pasa a F13
  (hecho en este cambio).
- **`AGENTS.md`:** la sección «Fase actual», al abrir la fase.
- **La guía de estilo** que salga de la semana 0 se enlaza desde el GDD §10.

## Cuándo revisarla
Al cerrar la fase, con la estimación del capítulo: llevar el arte a todo, solo a las zonas
clave o seguir con el resto.
