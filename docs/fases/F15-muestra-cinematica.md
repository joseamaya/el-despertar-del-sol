# F15 · Muestra de realismo cinematográfico en la apertura de Carmenca

**Fecha:** 2026-12-27 (tarea 19, `DECISIONS/0030`). Primera etapa de la propuesta de `docs/auditoria-visual.md`.
**Estado:** dirección aprobada por el desarrollador el 2026-12-27. Falta confirmar los 60 FPS con el equipo libre.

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
**Falta la cifra que decide: 60 FPS con el equipo libre.** Otra tarea ocupaba el procesador y la GPU, así que
los FPS absolutos de la muestra completa no son válidos. Lo que sí se sabe:

- **Luz e ichu nuevos** (medidos antes, 1080p, 3D al 83 %, en los dos órdenes): mediana de 12,6 a 15,8 ms, frente a
  13,4 a 15,0 ms del aspecto anterior. El 5 % peor queda entre 14,6 y 18,7 ms: el margen sobre 16,7 ms es escaso.
- **Suciedad, sombra al pie, pasto del muro, paja y desgaste** (alternados cada pocos fotogramas en el mismo
  proceso): 17,9 ms sin ellos y 18,2 ms con ellos en el paso; en el inicio, la diferencia queda dentro del ruido.
- **Desenfoque del diálogo:** unos 4 ms según `docs/auditoria-visual.md`, solo mientras alguien habla. Sin medir en
  este nivel.
- Primitivas por fotograma, antes y ahora: inicio 0,98 y 0,90 M; primer combate 1,24 y 1,05 M; paso 1,05 y
  0,92 M (medidas antes de cambiar los cantos rodados).

El bot recorre Carmenca de principio a fin sin errores (4 min 56 s de juego).

## No verificado
- Jugarlo a mano, una build exportada y Windows.

## Materiales CC0 propuestos (sin descargar: esperan tu aprobación)
Todos de Poly Haven, licencia CC0, a 2K en JPG (color, normales y ARM):

| Uso | Material | Autoría | Tamaño |
| --- | --- | --- | --- |
| Roca y peñones | [Rock Boulder Dry](https://polyhaven.com/a/rock_boulder_dry) | Dimitrios Savva, Rico Cilliers | 9,9 MB |
| Camino | [Aerial Ground Rock](https://polyhaven.com/a/aerial_ground_rock) | Rob Tuytel | 5,8 MB |
| Tierra seca | [Brown Mud Dry](https://polyhaven.com/a/brown_mud_dry) | Rob Tuytel | 9,6 MB |
| Pasto ralo | [Grass Ground](https://polyhaven.com/a/grass_ground) | Charlotte Baglioni | 13,6 MB |

Ninguno es de los Andes: se eligieron por sus etiquetas y habría que ajustar su color al del nivel.

## Queda pendiente
- El pelo aún se ve como un casco: hay que modelarlo de nuevo.
- La porra, el escudo y los fardos conservan sus facetas.
- El suelo, la roca y el pasto siguen dibujados por código. Lo siguiente sería usar materiales fotográficos CC0.
