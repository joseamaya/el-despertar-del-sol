# 0028 · Personajes con cuerpo, tela y piel realistas

**Fecha:** 2026-12-24 · **Estado:** aceptada (pedida por el desarrollador), pendiente de jugarla

## Contexto
- Con el escenario nuevo (`0027`), los personajes de colores planos sobre el maniquí de UAL1 eran lo
  que más desentonaba. El desarrollador pidió seguir con ellos.

## Decisión
- **Cada personaje tiene un cuerpo propio** (edad, complexión y rasgos), hecho con la malla base de
  MakeHuman (CC0) y encajado en el esqueleto de UAL1. Las animaciones y el combate no cambian.
- **La ropa es tela simulada**: el unku se arma como se tejía, un paño doblado y cosido a los lados,
  y cae sobre el cuerpo. No hay simulación mientras se juega.
- **Se conservan las prendas, los colores, los tocados y los complementos ya aprobados** (F12–F14).
- **El maniquí se oculta** cuando alguien se viste con ropa de Blender; sigue siendo el esqueleto.

## Consecuencias
- `scripts/characters/character_garments.gd` se reescribe: antes fundía superficies de color plano al
  vestir; ahora cuelga tres mallas ya hechas (piel, ropa y pelo) y les pasa los colores del look.
- Se retiran las piezas `f12/*_ropa.glb` y sus scripts. Quedan en el historial de git.
- Para regenerar un personaje hacen falta Blender y los datos del complemento MPFB. Para jugar, no.

## Cuándo revisarla
Después de que el desarrollador lo juegue.
