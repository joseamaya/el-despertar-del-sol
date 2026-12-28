# F15 · Muestra de realismo cinematográfico en la apertura de Carmenca

**Fecha:** 2026-12-27 (tarea 19, `DECISIONS/0030`). Primera etapa de la propuesta de `docs/auditoria-visual.md`.
**Estado:** dirección aprobada por el desarrollador el 2026-12-27. Más de 60 FPS medidos el 2026-12-28 con el equipo libre.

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
| Suelo, camino y roca dibujados por código | Grava, tierra pisada y roca con vetas, de fotografías | `photo_surfaces` |
| Fondo tan nítido como la cara al hablar | Fondo suave, solo durante el diálogo | `blur` en `tuning/dialogue_shot_carmenca.tres` |

Camino, combates, casas, textos y cámara de juego están como estaban.

## Medido
**La muestra supera los 60 FPS con el equipo libre** (2026-12-28, 1080p, 3D al 83 %, build del editor; la
muestra, con las fotos y el pelo nuevo):

| Lugar | Aspecto anterior: mediana y 5 % peor | Muestra: mediana y 5 % peor |
| --- | --- | --- |
| Inicio | 11,3 y 12,3 ms (88 y 81 FPS) | 14,7 y 15,7 ms (68 y 64 FPS) |
| Combate del paso | 10,6 y 12,4 ms (94 y 81 FPS) | 12,5 y 14,5 ms (80 y 69 FPS) |

- **Superficies fotografiadas:** de 0,1 a 0,3 ms de GPU, alternadas con las dibujadas en el mismo proceso. Se midió con
  otras tareas en la máquina: vale la diferencia, no el total. En el inicio queda cerca de 1 ms de margen en el 5 % peor.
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

## Superficies fotografiadas (2026-12-28)
![Superficies dibujadas, a la izquierda, y fotografiadas, a la derecha](../img/muestra-cinematica/suelo-fotografiado.jpg)

El desarrollador aprobó la descarga de cuatro materiales CC0 de Poly Haven (39 MB; `docs/ASSET_SOURCES.md`): roca, camino,
tierra y pasto. Ninguno es de los Andes, así que solo dan el tono y el relieve: el color sigue siendo el de la paleta. Se
encienden con `photo_surfaces` en `ambience/carmenca.tres`. La paja, el adobe, los cerros y las chacras siguen dibujados.
Añaden 12 MB de textura.

## Pelo de Cusi y Vicaquirao (2026-12-28)
![De lado y de atrás: en cada par, el pelo anterior a la izquierda y el nuevo a la derecha](../img/muestra-cinematica/pelo.jpg)

Mechones sueltos sobre un casco oscuro que sigue el cráneo (`tools/blender/tufts.py`), en vez de una lámina lisa. Siguen
los cortes ya registrados en `HISTORICAL_REFERENCES.md`: Cusi, de un dedo (antes le colgaba una melena en la nuca);
Vicaquirao, a media oreja. **Se ve en todos los niveles**, no solo en Carmenca: el modelo del personaje es uno. Cusi tiene
18 396 triángulos (tope: 18 500) y Vicaquirao, 16 158.

## Pelo de los demás personajes (2026-12-28)
![En cada par, el pelo anterior a la izquierda y el nuevo a la derecha](../img/muestra-cinematica/pelo-todos.jpg)

Los otros quince modelos usan la misma herramienta, cada uno con su corte ya registrado: de un dedo (Urco, Viracocha y
Apo Mayta), a media oreja (los curacas), recto y con flequillo (los comuneros y el leal), largo y gris (el anciano), largo
con trenzas (los chancas) y muy largo y suelto (la refugiada). Desaparecen los huecos de la nuca. Ninguno pasa de 17 548
triángulos.

**Coste, contra el pelo anterior en el mismo proceso** (mediana y 5 % peor, 1080p, 3D al 83 %):

| Lugar | Pelo anterior | Pelo nuevo |
| --- | --- | --- |
| Centro | 9,7 y 11,1 ms | 9,7 y 11,2 ms |
| Combate del paso (Carmenca) | 13,0 y 15,1 ms | 13,4 y 15,4 ms |
| Misión de los presos | 8,2 y 12,3 ms | 8,2 y 12,5 ms |

## Porra, escudo y fardos (2026-12-28)
![En cada par, la pieza anterior a la izquierda y la nueva a la derecha](../img/muestra-cinematica/objetos.jpg)

Las mismas piezas, con las mismas medidas, dibujos y zonas de golpe, pero redondeadas y con el relieve de lo que son
(`resources/shaders/weapon.gdshader`): piedra picada, madera con veta, cordón torcido, cuero, palma y tejido. Los
cuadros del escudo ya no sobresalen: van en la tela. Los fardos son una manta con pliegues, anudada por sus puntas. **Se
ven en todos los niveles.** Triángulos: porra, 2 304; escudo, 2 124; fardo, unos 1 300 (el prólogo tiene 22).

**Sin coste medible**, alternando el commit anterior y este con otro programa usando la gráfica: valen las diferencias, no
los totales. Inicio de Carmenca, 16,0 y 16,2 ms de mediana (antes, 16,6 y 16,7); combate del paso, 13,7 y 14,0 ms (antes,
14,7 y 14,8).

## Champi (2026-12-28)
![A la izquierda, el champi anterior; en el centro, el nuevo; a la derecha, en la mano de Cusi, en Carmenca y en Susurpuquio](../img/muestra-cinematica/champi.jpg)

La misma estrella de cobre de seis puntas, de 24 cm, y la misma zona de golpe. Ahora parece fundida: puntas algo gastadas,
cobre pardo junto al asta y brillante en las puntas, que son las que golpean. El asta tiene veta y el cordón va torcido, de
un rojo algo más apagado. **Se ve en todos los niveles** y también en el comunero armado. 2 298 triángulos y 0,1 ms
de GPU más, dentro del ruido (alternado con el anterior en el mismo proceso, con el equipo cargado).

## Lanza chanca (2026-12-28)
![A la izquierda, la lanza anterior; en el centro, la nueva; a la derecha, en manos de un lancero](../img/muestra-cinematica/lanza.jpg)

La misma lanza de una sola madera, de 2,56 m y con la punta en el mismo sitio, de donde sale el golpe. Es una vara
redonda, con algún nudo y no del todo recta. El fuego la oscurece poco a poco, subiendo por la veta, donde antes había dos
anillos de color (`WeaponLook.fired`). **Se ve en todos los niveles.** 1 430 triángulos, sin coste medible
(13,3 ms de GPU antes y ahora, alternadas en el mismo proceso).

## Queda pendiente
- Las trenzas de los chancas conservan su forma anterior, y los mechones delanteros de la refugiada atraviesan un poco la
  manta. Entre las vueltas del turbante del curaca del valle asoma algo de pelo por detrás.
- Las ollas y cestos del suelo conservan sus facetas y colores lisos.
