# 0034 · Quien no tiene rival ayuda a Cusi con el suyo

**Fecha:** 2027-01-02 · **Estado:** aceptada (la decidió el desarrollador); el tope de dos lo propone el agente,
pendiente de que lo juegue

## Contexto
- Con `0032`, un aliado sin chanca propio se quedaba mirando. Con la escolta (`0033`) se nota más: en Provisiones y en
  los presos hay un combate contra un solo chanca.
- Un jugador de la F5 ya lo había pedido (`docs/fases/F5-resultados.md`, O1).

## Decisión
1. **El aliado sin rival golpea al chanca de Cusi.** Reemplaza el «no ayuda a Cusi con el suyo» de `0032`.
2. **Ese chanca sigue yendo contra Cusi:** el aliado ayuda, no se lo quita. El reparto de `0032` no cambia.
3. **Ayudan dos a la vez como máximo** (`max_helpers`, en `scripts/allies/support_allies_tuning.gd`). En «Ante los
   curacas» hay hasta seis aliados, y todos sobre un chanca lo taparían.

**Medido** con Cusi quieto, sin atacar y sin poder morir:

| Combate | Ayudan | Tiempo hasta ganar |
| --- | --- | --- |
| Provisiones, zona 2: un chanca (tres semillas) | 2 | 21–27 s |
| | 1 | 30–45 s |
| «Ante los curacas», zona 2, seis aliados (dos semillas) | 2 | 77 y 99 s |
| | 0 | no se gana en 240 s |

## Consecuencias
- **Un combate se puede ganar sin que Cusi ataque,** si aguanta vivo. Antes el último chanca era siempre suyo.
- Vale también para los comuneros del paso de Carmenca.

## Cuándo revisarla
- Al jugarla: si le quitan el protagonismo a Cusi, se baja `max_helpers` a 1; con 0 se vuelve a `0032`.
