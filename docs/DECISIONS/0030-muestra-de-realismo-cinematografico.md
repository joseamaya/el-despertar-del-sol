# 0030 · Muestra de realismo cinematográfico, en la apertura de Carmenca

**Fecha:** 2026-12-27 · **Estado:** la muestra convence al desarrollador (2026-12-27); extenderla, por decidir

## Contexto
- El desarrollador pidió acercar el juego a referentes de realismo cinematográfico (*God of War* de 2018,
  *A Plague Tale: Requiem*, *Hellblade II*), con un diagnóstico antes de cambiar nada.
- El diagnóstico (`docs/auditoria-visual.md`) midió los efectos en el equipo de referencia: Forward+ con sus
  efectos no llega a 60 FPS. Propuso una muestra pequeña antes de tocar los demás niveles.
- El desarrollador aprobó la dirección y empezar ya, **antes de cerrar F11**.

## Decisión
- **La muestra vive solo en Carmenca.** Cada aspecto nuevo es un valor de los datos del nivel, apagado por
  defecto: `AmbienceTuning.grass_cards`, `contact`, `people_wear` y `photo_surfaces`, `SectorLayout.worn_stones` y
  `DialogueShotTuning.blur`.
- **Se mantienen el renderer Mobile y la UHD 770** (`0004`).
- **El desenfoque de fondo, solo en los diálogos.** En el juego costaría unos 4 ms.
- La identidad es la andina del siglo XV ya registrada: la muestra no añade plantas, prendas ni edificios.
- Los materiales CC0 de terceros se descargan solo con la aprobación del desarrollador, y solo roca, tierra y
  hierba. Arquitectura, ropa y armas siguen siendo propias. Aprobó los cuatro primeros el 2026-12-28; el color
  sigue siendo el de la paleta del nivel.

## Pendiente de decidir
- El GDD §10 dice «low poly detallado con iluminación cinematográfica». Habría que
  cambiarlo y dar a este trabajo una fase propia, con su estimación.

## Consecuencias
- El pelo en mechones de los diecisiete personajes es la excepción: forma parte de cada modelo y se ve en todos los niveles.
- Tampoco la porra, el escudo, el champi, la lanza y los fardos son solo de Carmenca: cada pieza es una y se ve en todos los niveles.
- Los niveles heredan la escena de Carmenca, así que cada uno fija su propio plano de diálogo.
- Los materiales del escenario y de la gente son compartidos: cada nivel los ajusta al construirse.
- `mision_esbozo` (el boceto de F8) usa el ambiente de Carmenca y por eso también cambia.
