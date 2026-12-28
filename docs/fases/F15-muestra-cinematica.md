# F15 · Muestra de realismo cinematográfico en la apertura de Carmenca

**Fecha:** 2026-12-27 (tarea 19, `DECISIONS/0030`). Primera etapa de la propuesta de `docs/auditoria-visual.md`.
**Estado:** pendiente de tu revisión.

![Izquierda, antes; derecha, ahora](../img/muestra-cinematica/antes-ahora.jpg)

![El diálogo de apertura](../img/muestra-cinematica/dialogo.jpg)

## Qué cambia (solo `carmenca`)

| Qué se veía | Ahora | Dónde se ajusta |
| --- | --- | --- |
| Todo teñido de naranja, sombras del mismo tono que la luz | Sol cálido y sombras frías del cielo, con más contraste | `style/palette_carmenca_cine.tres` |
| Ichu de hojas anchas y planas | Matas finas dibujadas en tarjetas, con luz a través; menos triángulos | `grass_cards` en `ambience/carmenca.tres` |
| Casas y muros posados sobre el suelo | Tierra desnuda y sombra al pie, barro que sube por el muro y pasto contra él | `contact` |
| Aleros con dientes de sierra | Paja suelta sobre cada capa del techo | `contact` |
| Rocas con filo de cuchillo | Rocas y peñones gastados; cantos redondos junto al camino | `worn_stones` en `levels/carmenca_layout.tres` |
| Ropa de color puro, piel lisa | Tintes apagados, polvo desde el ruedo, poros y relieve en la piel, pelo más suelto | `people_wear` |
| Fondo tan nítido como la cara al hablar | Fondo suave, solo durante el diálogo | `blur` en `tuning/dialogue_shot_carmenca.tres` |

Camino, combates, casas, textos y cámara de juego están como estaban.

## Medido
MEDIDAS

## No verificado
- Jugarlo a mano, una build exportada y Windows.

## Queda pendiente
- El pelo aún se ve como un casco: hay que modelarlo de nuevo.
- La porra, el escudo y los fardos conservan sus facetas.
- El suelo, la roca y el pasto siguen dibujados por código. Lo siguiente sería usar materiales fotográficos CC0.
