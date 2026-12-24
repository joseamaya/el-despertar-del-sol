# F15 — Sonidos por lugar

Tarea 9 del backlog. Todos los niveles compartían un solo viento, el de Carmenca, tan bajo que casi
no se oía. Ahora cada lugar suena a lo que hay en él.

## Qué suena en cada nivel

| Nivel | Viento | Agua | Fuego | Aves |
| --- | --- | --- | --- | --- |
| Prólogo | Fuerte | — | — | Zorzal, gorrión |
| Carmenca | Medio | Acequia | Fogones | Colibrí, gorrión |
| Centro del Cusco | Suave | Los dos arroyos | Fogón de la plaza | Gorrión, zorzal |
| Valle (provisiones) | Suave | Arroyo y acequia | Fogones | Zorzal, gorrión |
| Quebrada (presos) | Fuerte | Arroyo | Fogón | Colibrí, zorzal; más espaciadas |
| Pueblo (disputa) | Suave | — | Fogones | Gorrión, zorzal |
| Ladera (combate) | El más fuerte | — | Fogón | Gorrión, poco |
| Susurpuquio | Suave | El manantial | — | Búho, muy de vez en cuando; grillos |

- **El agua y el fuego suenan desde su sitio:** crecen al acercarse. El agua sigue a Cusi por la
  orilla.
- **Las aves** cantan cada tanto desde puntos distintos, a entre 12 y 40 m. Se callan en los combates y
  tardan 8 s en volver.
- **El pueblo no tiene murmullo de gente:** no se halló una grabación libre que no fuera de voces
  modernas. Las llamas tampoco suenan, por lo mismo.

## Dónde se ajusta

- `resources/audio/places/`: un archivo por nivel, con volúmenes, alcances y pausas.
- `resources/audio/birds/`: un archivo por ave, con sus tomas y su volumen.
- `PlaceAudio` (`scripts/audio/place_audio.gd`) lo reproduce por el bus Ambience, así que obedece al
  volumen de ambiente. `SliceAudio` no cambia: sigue con la música, los pututus y su viento.

## Las aves y el canon

Las cuatro especies viven hoy en la zona del Cusco: GBIF tiene registros de todas entre los
13,3°–13,7° S y 71,7°–72,3° O (consulta del 2026-12-24).

| Ave | Registros en la zona | Grabada en |
| --- | --- | --- |
| Zorzal chiguanco (*Turdus chiguanco*) | 14 747 | La Paz, Bolivia |
| Gorrión andino (*Zonotrichia capensis*) | 16 811 | Cosanga, Ecuador |
| Colibrí (*Colibri coruscans*) | 8 087 | La Paz, Bolivia |
| Búho (*Bubo magellanicus*) | 337 | Hualpén, Chile |

Que se oyeran allí en 1438 es una inferencia: constan como «Licencia del juego» en
`HISTORICAL_REFERENCES.md`, con el visto bueno del desarrollador (2026-12-24).

## Licencias

Agua, fuego y grillos son CC0. Las aves son CC BY 4.0: sus autores salen en los créditos
(`CREDITS_BIRDS`). Todo está en `docs/ASSET_SOURCES.md`.

## Rendimiento

Equipo de referencia sin otros programas pesados, build exportada de Linux, 3D al 83 %, 2026-12-24.
Cusi corriendo en círculos desde el inicio del nivel, 8 s, dos pasadas por build en orden alternado.
**No es el recorrido completo ni un combate:** no se compara con las tablas anteriores.

| Nivel | FPS medio, antes | FPS medio, ahora | 1 % más lento, ahora |
| --- | --- | --- | --- |
| Valle | 140 | 140 | 98–102 |
| Centro | 123 | 123 | 88–93 |
| Quebrada | 140 | 137 | 83–92 |
| Susurpuquio | 152 | 145 | 90–92 |

La diferencia entre builds es parecida a la que hay entre dos pasadas de la misma.

## No verificado

- **Nadie lo ha escuchado todavía.** Se revisó con espectrogramas y midiendo el volumen grabado en cada
  nivel: el agua y el fuego destacan sobre el viento al acercarse. Falta el oído del desarrollador.
- La mezcla con la música, los pasos y los golpes durante una partida.
- Windows, y los FPS de los otros cuatro niveles.
