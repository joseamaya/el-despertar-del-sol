# F14 · Vídeo promocional para captar jugadores

**Fecha:** 2026-12-23 · **Base:** `main` `1f7c299` · **Decisión:** `0025` (para todos, en
español, con una build nueva).

El tráiler de F11 lleva el arte anterior. Este se graba con el de F14 y con cámara propia:
la gente, el Cusco y el combate se ven de cerca. Publicarlo es cosa del desarrollador.

## Cómo se hace

1. `bash tools/trailer/film_promo.sh h && bash tools/trailer/film_promo.sh v`: graba las
   tomas (unos 4 minutos cada formato). Cada toma es una línea de `promo_takes_h.sh` o
   `promo_takes_v.sh`; con su nombre detrás se graba solo esa. No se graban los dos formatos a
   la vez: el tamaño va en un `override.cfg` temporal, que el guion borra al acabar.
2. `bash tools/trailer/make_promo.sh`: monta. Los planos, sus tiempos y los textos están en
   `promo_shots.sh`.

- **Imágenes reales del juego,** sin interfaz y con una cámara de vídeo (`film_shot.gd`). En
  las peleas juega un bot (`film_fight_driver.gd`). Se graba a 60 fps fijos, no en tiempo
  real: el vídeo no demuestra el rendimiento.
- **Salida,** en `build/trailer/promo/` (no se versiona): `promo-horizontal.mp4` (16:9, 51 s,
  YouTube), `promo-vertical.mp4` (9:16, 30 s, Shorts, Reels y TikTok) y las dos portadas.
- **Sonido:** el del juego, *Peru Style 3* (Tozan, CC0) y el pututu (David Bolton,
  CC BY 2.5, con crédito en el cierre). Son recursos ya registrados en `docs/ASSET_SOURCES.md`.

## Guion (16:9)

| # | Imagen | Rótulo |
| --- | --- | --- |
| 1 | El Cusco, con gente | «Cusco, hacia 1438» |
| 2 | Prólogo: una familia cargada que se va | «El Inca Viracocha deja la ciudad.» |
| 3 | Cusi, de cara, quieto en la calle | «Cusi Yupanqui se queda.» |
| 4 | El valle con humos, desde Carmenca | «Los chancas de Uscovilca han llegado para tomar la ciudad.» |
| 5 | Suena el pututu: peleas en el paso, las terrazas y el pueblo | — |
| 6 | Apo Mayta y los tres curacas | «Los curacas vecinos esperan a ver quién gana.» (solo sobre los curacas) |
| 7 | Los presos y el pueblo al atardecer | — |
| 8 | La batalla con aliados | «¡Los hombres de los curacas pelean a tu lado!» |
| 9 | Susurpuquio: la música baja y aparece la figura | — |
| 10 | Cusi ante el valle, al amanecer | «PACHACÚTEC» / «El Despertar del Sol» |
| 11 | Negro | «Capítulo I · Demo gratuita», «Windows y Linux», «Juega y cuéntanos qué te parece», el enlace y los créditos |

La vertical usa los planos 1, 3, 5, 8, 9, 10 y 11, más cortos.

## Canon

Revisado con `canon-check`: sin errores ni entradas nuevas.

| Rótulo | Etiqueta | Fuente |
| --- | --- | --- |
| «Cusco, hacia 1438» | Según los cronistas | Fecha tradicional (`HISTORICAL_REFERENCES.md`); `CTX_SHOT_1` |
| «El Inca Viracocha deja la ciudad» / «Cusi Yupanqui se queda» | Según los cronistas | Betanzos VII; `CTX_PROLOGUE_2` y `3` |
| «Los chancas de Uscovilca…» | Según los cronistas | `CTX_SHOT_2` |
| «Los curacas vecinos esperan…» | Según los cronistas | Betanzos VII |
| «¡Los hombres de los curacas…!» | Licencia del juego | `NOTICE_ALLIES_CURACAS` |

La figura de Susurpuquio sale sin texto: nada la explica (`0017`).

## Texto de presentación

> **Pachacútec: El Despertar del Sol**
>
> Cusco, hacia 1438. Los chancas llegan para tomar la ciudad y el Inca Viracocha se marcha.
> Su hijo Cusi Yupanqui se queda.
>
> Acción en tercera persona en los Andes: defiende el paso de Carmenca, gánate a los curacas y
> llega a la noche de Susurpuquio. El Capítulo I se juega entero en unos 30–40 minutos.
>
> Demo gratuita para Windows y Linux:
> https://github.com/joseamaya/el-despertar-del-sol/releases
>
> Juega y cuéntanos qué te parece. Juego en desarrollo; imágenes reales, con cámara de vídeo.
>
> Música: «Peru Style 3», Tozan (CC0). Pututu: David Bolton, CC BY 2.5
> (https://creativecommons.org/licenses/by/2.5/), Wikimedia Commons, recortado y mezclado.

## Sin verificar

- **El sonido, de oído:** está medido (−14 LUFS, pico real cerca de −1,5 dB), no escuchado.
- **La vertical, en un móvil** y con los botones de cada aplicación encima.

## Visto al grabar

- En las lomas lejanas salen puntos claros en las juntas de la malla. En el vídeo se quitan
  con un filtro; en el juego siguen.
