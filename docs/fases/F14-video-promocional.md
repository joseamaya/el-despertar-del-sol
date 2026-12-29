# F14 · Video promocional para captar jugadores

**Fecha:** 2026-12-23 · **Base:** `main` `1f7c299` · **Decisión:** `0025` (para todos, en
español, con una build nueva).

El tráiler de F11 lleva el arte anterior. Este se graba con el de F14. Publicarlo es
cosa del desarrollador.

La primera versión (51 s) enseñaba poco del juego. Esta segunda, a petición del desarrollador,
enseña todo lo que se puede jugar, con un rótulo grande por cada cosa.

## Versión del 2026-12-29 (F15)

Grabada entera de nuevo sobre `main` `9f5ac2a`, con el aspecto de Carmenca en todos los niveles.
Mismo guion y mismos rótulos, con estos cambios:

- **Huaca:** la ofrenda se graba en Carmenca, con las piedras que se vuelven guerreros. Ningún
  texto encima de ellas (`0017`).
- **Diálogos:** se ve el rostro de quien habla.
- **Cierre:** el enlace es el de itch.io, `joseamaya.itch.io/el-despertar-del-sol`.
- **Salida,** en `build/trailer/promo-realismo/`: horizontal de 77,6 s y vertical de 50,7 s.

La build publicada en itch.io (`0.7-demo`, `f3d3e37`) es anterior a lo que se ve: antes de
publicar el video hay que subir una nueva.

## Cómo se hace

1. `bash tools/trailer/film_promo.sh h && bash tools/trailer/film_promo.sh v`: graba las
   tomas (varios minutos cada formato). Cada toma es una línea de `promo_takes_h.sh` o
   `promo_takes_v.sh`; con sus nombres detrás se graban solo esas. No se graban los dos
   formatos a la vez: el tamaño va en un `override.cfg` temporal, que el guion borra al acabar.
2. `bash tools/trailer/film_play.sh`: graba cuatro niveles tal como se juegan, con su interfaz,
   hasta el último segundo que usa el video (casi media hora). Cada toma se comprime al
   terminar (`compact.sh`): todo junto ocupa unos 15 GB, que se borran al dar el video por bueno.
3. `bash tools/trailer/make_promo.sh`: monta (unos 4 minutos). Los planos, sus tiempos y los
   textos están en `promo_shots.sh`.

- **Imágenes reales del juego:** unas con cámara de video (`film_shot.gd`) y otras con la
  cámara y la interfaz de juego. En las peleas juega un bot (`film_fight_driver.gd`; su modo
  `duel` para golpes, esquiva y remata). Se graba a 60 fps fijos, no en tiempo real: el video
  no demuestra el rendimiento.
- **Salida,** en `build/trailer/promo/` (no se versiona): `promo-horizontal.mp4` (16:9, 75 s,
  YouTube), `promo-vertical.mp4` (9:16, 48 s, Shorts, Reels y TikTok) y las dos portadas.
- **Sonido:** el del juego, *Peru Style 3* (Tozan, CC0), el pututu (David Bolton, CC BY 2.5,
  con crédito en el cierre) y un golpe grave en cada rótulo (Kenney, CC0). Son recursos ya
  registrados en `docs/ASSET_SOURCES.md`.

## Guion (16:9)

| # | Imagen | Rótulo |
| --- | --- | --- |
| 1 | El valle con humos; suena el pututu | «Un ejército viene por el Cusco.» |
| 2 | Una familia cargada que se va | «Tu padre, el Inca, se ha ido.» |
| 3 | Cusi, de cara, en la calle | «Tú te quedas.» |
| 4 | Entra la música: cuatro golpes y el título | «PACHACÚTEC» |
| 5 | Duelo | «GOLPEA», «BLOQUEA en el último instante», «ESQUIVA», «REMATA» |
| 6 | El entrenamiento | «ENTRENA» |
| 7 | El paso, las terrazas y el pueblo | «DEFIENDE CARMENCA» |
| 8 | El Cusco | «RECORRE EL CUSCO» |
| 9 | Los tres curacas y una conversación | «HABLA CON LOS CURACAS» |
| 10 | Las cuatro misiones; en la tercera, la decisión | «LO QUE SE LLEVARON», «LOS PRESOS DE CONCHACALLA», «IRSE O QUEDARSE», «ANTE LOS CURACAS» |
| 11 | La huaca, y las siluetas sin texto | «DEJA TU OFRENDA en la huaca» |
| 12 | El corral | «DESATA LAS LLAMAS» |
| 13 | El códice | «INSPIRADO EN LAS CRÓNICAS» |
| 14 | Susurpuquio: baja la música y aparece la figura | — |
| 15 | Ocho golpes muy rápidos y el título | «PACHACÚTEC» |
| 16 | Negro | «JUÉGALO GRATIS», «Capítulo I · Windows y Linux», el enlace y los créditos |

La vertical lleva lo mismo, más corto, sin el entrenamiento ni el primer título.

## Idioma

Español neutro, sin formas de España («viene por», «quédense»), a petición del desarrollador
(2026-12-23). Por lo mismo se corrigen doce textos del juego en `localization/ui.csv`; uno, la
elección del pueblo dividido, se lee en el video.

## Canon

Revisado con `canon-check`: sin errores ni entradas nuevas.

| Rótulo | Etiqueta | Fuente |
| --- | --- | --- |
| «Un ejército viene por el Cusco» | Según los cronistas | `CTX_SHOT_2` |
| «Tu padre, el Inca, se ha ido» / «Tú te quedas» | Según los cronistas | Betanzos; `CTX_SHOT_3` |
| «Defiende Carmenca» | Licencia del juego | Exploradores antes del asalto (F4, GDD §14.1) |
| Nombres de las misiones y sus lemas | Licencia del juego; Conchacalla, según los cronistas | `MISSION_*`; Sarmiento, XXVII |
| «Sus hombres pelean a tu lado» | Licencia del juego | `NOTICE_ALLIES_CURACAS` |
| «Deja tu ofrenda en la huaca» | Práctica documentada; aquí, licencia del juego | Ofrenda de coca (F4, tarea 4; F11, tarea 1) |
| «Desata las llamas» | Licencia del juego | Ayllu de Carmenca (F4, tarea 6) |
| «Inspirado en las crónicas» | — | No «basado»: las misiones son licencia del juego |

La figura de Susurpuquio sale sin texto: nada la explica (`0017`).

## Texto de presentación

> **PACHACÚTEC: El Despertar del Sol — Juégalo gratis**
>
> Un ejército viene por el Cusco. Tu padre, el Inca, se ha ido. Tú te quedas.
>
> Acción en tercera persona en los Andes, hacia 1438:
>
> ⚔️ Golpea, bloquea en el último instante, esquiva y remata.
> 🏔️ Defiende Carmenca y recorre el Cusco.
> 🤝 Gánate a los curacas en cuatro misiones: sus hombres pelearán a tu lado.
> 🗣️ Decide qué le dices a un pueblo dividido.
> 📜 Descubre en el códice qué cuentan las crónicas y qué es licencia del juego.
>
> El Capítulo I se juega entero en unos 30–40 minutos. Gratis, para Windows y Linux:
> https://joseamaya.itch.io/el-despertar-del-sol
>
> Juega y cuéntanos qué te parece. Juego en desarrollo; imágenes reales, con cámara de video.
>
> Música: «Peru Style 3», Tozan (CC0). Pututu: David Bolton, CC BY 2.5
> (https://creativecommons.org/licenses/by/2.5/), Wikimedia Commons, recortado y mezclado.

## Sin verificar

- **El sonido, de oído:** está medido (−14 LUFS, pico real cerca de −1,5 dB), no escuchado.
- **La vertical, en un celular** y con los botones de cada aplicación encima.

## Visto al grabar

- La toma `remate` es una segunda grabación de `duelo`, guardada a mano: si se vuelve a grabar
  todo, hay que elegir de nuevo la parada y el golpe de gracia en la hoja de contactos.
- En las lomas lejanas salen puntos claros en las juntas de la malla. En el video se quitan
  con un filtro; en el juego siguen.
