# 0026 · Paisaje y ambiente, antes de la prueba de la demo

**Fecha:** 2026-12-23 · **Estado:** aceptada (decidida por el desarrollador)

## Contexto
- El desarrollador pidió trabajar el realismo de la partida y eligió empezar por el paisaje y el
  ambiente, no por la gente y el combate.
- **Lo que se vio en los niveles:** casi nada se mueve, el suelo es una cuadrícula de colores, el
  cielo está vacío, las plantas se repiten y las laderas de las misiones están cortadas rectas.
- **El estilo no cambia:** low poly detallado con iluminación cinematográfica (GDD §10). Se busca
  que el lugar parezca vivo, no texturas fotográficas.

## Decisión
**Una fase propia, F15 · Paisaje y ambiente,** y la prueba de la demo pasa a F16 (cambia lo que
decía `0024`).

**Empieza por una muestra en un solo nivel,** la quebrada de los presos: viento, suelo, nubes,
plantas, polvo. El desarrollador la juega y decide qué se queda antes de extenderla.

**La muestra se hace con F14 aún abierta,** a la espera de la partida del desarrollador. No toca los
otros niveles. Un fallo de F14 o de F11 tiene prioridad.

## Consecuencias
- **El ambiente es un recurso opcional por nivel** (`AmbienceTuning`): sin él, el nivel queda igual.
- **La `0.4` puede publicarse antes,** sin la muestra.
- **Los FPS mandan:** el centro es el nivel con menos margen; si no cabe, lleva menos.

## Cuándo revisarla
Después de que el desarrollador juegue la muestra.
