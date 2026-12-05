# F11 · Tráiler del Capítulo I para buscar probadores

**Fecha:** 2026-12-05 · **Base:** `main` `63e3313`.

Para convocar a jugadores de prueba del Capítulo I. Se hace ahora, pero difundirlo es
decisión del desarrollador: la prueba del capítulo con jugadores es F12.

## Cómo se hace

- **Imágenes reales:** el bot (`scene_benchmark --playthrough`) juega cada nivel por separado
  y se graba con `--write-movie` a 1080p y 30 fps. Los comandos están en
  `tools/trailer/make_trailer_cap1.sh`.
- **Montaje:** `bash tools/trailer/make_trailer_cap1.sh`. Los planos están en
  `tools/trailer/cap1_shots.sh`.
- **Salida:** `build/trailer/cap1/` (no se versiona).
  - `trailer-capitulo-1.mp4`: 16:9, 77 s.
  - `trailer-capitulo-1-vertical.mp4`: 9:16, 32 s, para Reels, TikTok o estados.
- **Música:** *Peru Style 3* (Tozan, CC0), la provisional del juego. El crédito del pututu
  (CC BY 2.5) va en el cierre.

## Guion (16:9)

| # | Imagen | Rótulo |
| --- | --- | --- |
| 1 | El valle desde Carmenca, al amanecer | «Cusco, hacia 1438» |
| 2 | Negro | «El Inca Viracocha deja la ciudad.» / «Uscovilca acampa a siete leguas.» |
| 3 | Prólogo: la gente que se va | — |
| 4 | Negro | «Muchos se van con él.» / «Cusi Yupanqui se queda.» |
| 5 | Carmenca: el entrenamiento, las terrazas, la visión en la huaca, la pelea entre las casas | — |
| 6 | Negro | «Los curacas vecinos esperan» / «a ver quién gana.» |
| 7 | Las tres misiones: maizales y lanceros, la quebrada con los presos, el pueblo por la tarde | — |
| 8 | Ante los curacas: «¡Los hombres de los curacas pelean a tu lado!» y la batalla | — |
| 9 | Carmenca: los refuerzos chancas | — |
| 10 | Susurpuquio: Cusi llega al manantial | — |
| 11 | Cusi en el paso, mirando el valle | «PACHACÚTEC» / «El Despertar del Sol» |
| 12 | Negro | «Capítulo I · Demo gratuita · Windows y Linux» / «Buscamos jugadores de prueba» y créditos |

La vertical es un resumen: el valle, peleas, la huaca, Susurpuquio, el título y el cierre.

## Canon

No hay textos nuevos.
- **Rótulos 1, 2 y 4:** `CTX_SHOT_1` y `CTX_PROLOGUE_1–3`, ya en el juego.
- **Rótulo 6:** la entrada «Curacas vecinos» de `HISTORICAL_REFERENCES.md`, Según los
  cronistas (Betanzos, cap. VII).
- **Susurpuquio:** se ve el manantial y nada más, sin texto, para no explicar la figura
  (`0017`).

## Sin verificar

- **Cómo se ve en un móvil** el corte vertical: tamaño de letra y bandas.
- **Que el nivel de sonido** sea parecido en cada red social: está normalizado a −16 LUFS.
