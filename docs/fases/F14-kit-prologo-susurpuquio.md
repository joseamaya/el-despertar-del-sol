# F14 · El kit en el prólogo y Susurpuquio (tarea 6)

**Fecha:** 2026-12-22 · **Estado:** hecho; pendiente de tu revisión.

Los dos niveles usan ya las piezas de Blender, con la luz que tenían.

## 1. El prólogo

Antes a la izquierda, ahora a la derecha.

![El prólogo](../img/f14/kit-prologo.jpg)

- Las casas tienen el techo de ichu por capas; los muros y las piedras son los del centro del Cusco.
- **El cerro ya no flota.** El terreno lejano solo se construía hacia el Cusco, y en el prólogo se
  camina hacia el otro lado: no había nada bajo el cerro. Ahora sigue también por detrás, con unas
  lomas, y el cerro asoma sobre ellas. Los dos cerros de ese lado son más altos, para que se vean
  casi como antes.

## 2. Susurpuquio

![Susurpuquio](../img/f14/kit-susurpuquio.jpg)

- **Tenía el mismo defecto,** más disimulado por la noche: una franja de cielo bajo un cerro, y los
  cinco fuegos de los chancas flotando en el aire. Ahora hay lomas y los fuegos están sobre ellas.
- **Los fuegos están más cerca:** a unos 1,5 km en lugar de 2–2,5, en la misma dirección y con el
  tamaño reducido para que se vean casi igual. Donde estaban, los tapaban las lomas.
- **Las peñas del manantial cambian de silueta:** son un 10 % más bajas y de cima redonda. La grande
  acababa en punta y destacaba más detrás de la figura. El kit tiene una sola forma de peña.

## 3. Cómo está hecho

- `target_art` en los dos `_layout.tres`.
- `BackdropLayout.behind`: cuánto sigue el terreno por detrás del nivel. Vale 0 si no se pide, así
  que los demás niveles no cambian. El prólogo tiene ya su propio fondo, `prologo_backdrop.tres`.
- Pruebas nuevas: los cerros de esos niveles se apoyan en el suelo, los fuegos se ven desde el
  manantial y el fondo de Carmenca no cambia de tamaño.

Pasan las 783 pruebas; lint y formato, limpios.

## 4. Lo que no se pudo verificar

- **Una partida.**
- **Los FPS** de los dos niveles: se miden en la tarea 8, con los seis.

## 5. Tu revisión

La peña del manantial: _(se queda redonda / la quiero en punta)_ · Horas de revisión: _(apúntalas aquí)_
