# F15 · Visión de la huaca y realismo (tareas 21 a 25)

**Fecha:** 2026-12-28 · **Estado:** hecho, pendiente de tu revisión

## Visión de la huaca (21)
![La visión](../img/f15/vision-huaca.jpg)

Las siluetas planas desaparecen. En la ladera, sobre la huaca, hay ahora nueve piedras que están ahí siempre. Al dejar la
ofrenda sube la niebla, el sol se enfría y la cámara baja; las piedras se levantan como guerreros con porra y escudo, sin
dejar de ser piedra, y se oyen golpes lejanos. Después vuelven a ser piedras. Dura 9,8 s. Ningún texto lo explica
(GDD §3.3). Se ajusta en `resources/tuning/huaca_piedras.tres`.

## Ollas, cestos y humo (22)
![Ollas, cestos y asientos](../img/f15/ollas-sin-facetas.jpg)

Piezas redondeadas, con hollín y tejido. El tope de triángulos por olla, cesto o asiento sube de 400 a 1 400. El humo se
deshacía en hilos con el paso de los segundos; ya no.

## Trenzas y pelo (23)
![Arriba, antes; abajo, ahora](../img/f15/trenzas.jpg)

Eran tubos ondulados que se levantaban de la espalda y perforaban el manto. Ahora son trenzas de tres cabos, apoyadas en la
ropa y movidas con ella. Las de delante acaban en cordones de lana (Cieza, ya en el registro). El pelo de la refugiada cae
sobre la manta, y ya no asoma pelo entre las vueltas del turbante del curaca del valle.

## Llamas (24)
![Arriba, antes; en medio, ahora; abajo, la marcha](../img/f15/llamas.jpg)

Cuerpo continuo en vez de bloques, vellón de mechones, cara y patas de pelo corto, dos dedos en cada pie. Una es blanca, otra
manchada y otra parda. Respiran, miran alrededor y mueven las orejas. Al liberarlas se giran y salen andando con las patas,
no deslizándose. El corral usa la misma piedra que los muros. 13 840 triángulos por llama.

## Los chancas pisan el suelo (25)
![Rodear a cada lado, retroceder, perseguir y golpear](../img/f15/pisada-chancas.jpg)

Parecían flotar por tres motivos: caminaban de frente aunque se movieran de lado o hacia atrás, los pies resbalaban y el
trote, puesto a cámara lenta, los dejaba en el aire. Ahora las piernas giran hacia donde se mueven, el pie de apoyo se queda
quieto y el salto del trote se recorta. **No cambian velocidades, distancias ni tiempos de ataque.**

| Movimiento | Resbalón del pie de apoyo, antes | Ahora |
| --- | --- | --- |
| Rodear | 2,00 m/s | 0,04 m/s |
| Retroceder | 7,19 m/s | 0,25 m/s |
| Perseguir | 0,88 m/s | 0,04 m/s |
| Golpear | 0,66 m/s | 0,04 m/s |

En un combate real de Carmenca, con un guerrero y dos lanceros, el pie de apoyo resbalaba entre 1,41 y 2,49 m/s (mediana).
Ahora la mediana es 0,00.

![Combate en Carmenca](../img/f15/pisada-combate.jpg)

Se ajusta en `resources/tuning/enemy_stride.tres` y `enemy_animation.tres`. Vale también para el lancero.

## Rendimiento
Equipo de referencia, 1920×1080 con el 3D al 83 %, sin sincronía vertical.

| Carmenca, dos pasadas con el equipo libre | Mediana | p95 |
| --- | --- | --- |
| Inicio | 15,4 ms (65 FPS) | 16,6 ms (60 FPS) |
| Combate del paso | 13,8 ms (72 FPS) | 15,8 ms (63 FPS) |

La visión pasaba de presupuesto: 19,1 ms de mediana. Se apaga la sombra del sol mientras la niebla es espesa y hay cuatro
bancos de niebla menos. Alternando en el mismo proceso, con el equipo cargado, la GPU baja de 24,2 a 17,5 ms, menos que jugar
en ese mismo punto (18,7 ms).

**No verificado:** los FPS de la visión con el equipo libre, los demás niveles y la build exportada. Falta tu juicio al
jugar: el ritmo de la visión, el paso de los chancas y las llamas.
