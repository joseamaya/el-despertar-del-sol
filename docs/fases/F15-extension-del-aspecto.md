# F15 · El aspecto de Carmenca, en todos los niveles (tarea 26)

**Fecha:** 2026-12-28 · **Estado:** hecho, pendiente de tu revisión. Pedido por el desarrollador el 2026-12-28 (`DECISIONS/0030`).

![A la izquierda, antes; a la derecha, ahora: prólogo y centro](../img/f15/extension-cusco.jpg)

![A la izquierda, antes; a la derecha, ahora: Combate, Provisiones, Disputa, Presos y Susurpuquio](../img/f15/extension-misiones.jpg)

## Qué cambia
- **Los siete niveles que faltaban** tienen el ichu en matas finas, el suelo y la roca fotografiados, la tierra y el pasto al pie
  de casas y muros, las piedras gastadas, la ropa con polvo, la piel con relieve y el fondo suave en los diálogos.
- **Luz:** cada nivel conserva la dirección y la altura del sol ya elegidas. Las sombras reciben más luz del cielo y los colores
  son menos puros.
- **Aleros, en todos los niveles:** el borde del techo ya no está cortado en dientes de sierra. Es redondeado, con paja suelta encima.
- **Cercos, en todos los niveles:** las piedras de arriba son cantos redondeados, no cuñas. También hay tierra y pasto al pie de
  cercos y corrales.
- **Lomas del fondo:** tienen matas y tierra en vez de una mancha borrosa. De noche, en Susurpuquio, ya no se ven pardas.

No cambian caminos, combates, textos ni la cámara de juego. En el prólogo, el centro y Susurpuquio, los peñones tienen otra
forma, y su colisión con ellos.

## La luz de relleno, fuera
Un segundo sol suave aclaraba las sombras de Carmenca y costaba de 2,5 a 3,7 ms de GPU. Lo sustituye más luz del cielo, que no
cuesta. A la vista apenas cambia, y **Carmenca gana unos 3 ms**.

## Medido
Equipo de referencia, 1920×1080 con el 3D al 83 %, cámara girando, sin sincronía vertical, en el editor. Milisegundos por cuadro,
mediana y 5 % más lento, en el peor de los dos o tres puntos medidos de cada nivel; el límite para 60 FPS es 16,7.

| Nivel | Antes | Ahora |
| --- | --- | --- |
| Prólogo | 13,2 y 14,3 | 14,2 y 15,3 |
| Centro | 10,5 y 12,3 | 11,2 y 13,4 |
| Carmenca | 15,6 y 16,9 | 13,1 y 14,0 |
| Combate | 11,3 y 14,0 | 11,7 y 13,9 |
| Disputa | 9,6 y 11,8 | 10,2 y 12,8 |
| Presos | 10,8 y 12,9 | 10,9 y 14,1 |
| Provisiones | 12,5 y 13,9 | 12,3 y 14,5 |
| Susurpuquio | 9,0 y 10,1 | 9,4 y 10,3 |

«Antes» usa los ajustes anteriores con los techos y cercos nuevos. Presos, Provisiones y Susurpuquio se midieron una vez de cada
modo; los demás, dos. Las medidas son previas a un último recorte de triángulos en los techos.

## Corrección en Susurpuquio (2026-12-29)
![A la izquierda, antes; a la derecha, ahora](../img/f15/susurpuquio-niebla.jpg)

Al revisar la versión de Windows aparecieron dos fallos mirando hacia la luna:
- **Motas negras en el pasto:** nuevas con el ichu fino. La luz que atraviesa las hojas se calcula ahora por mata, no por píxel.
- **Loma más clara que el cielo:** ya estaba antes. El brillo de la luna en la niebla baja de 0,35 a 0,08 (`fog_sun_scatter`), así
  que el cielo alrededor de la luna también queda más oscuro.

## Límites que cambian
- Las piedras de un módulo de cerco: de 140 a 300 triángulos.

## No verificado
- Una partida a mano, una build exportada y Windows.
- Los FPS durante un diálogo: el desenfoque cuesta unos 4 ms según `auditoria-visual.md`.
- Las peleas completas: se midió con los enemigos en escena, sin combatir.

## Pendiente
- A la refugiada le asoma la túnica por el hombro de la manta cuando gesticula. Es anterior a este cambio.
