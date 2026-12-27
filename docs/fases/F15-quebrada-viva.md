# F15 · La quebrada viva: muestra de geografía y personajes

**Fecha:** 2026-12-26 (tareas 14 y 15, `DECISIONS/0029`). El desarrollador pidió revisar a fondo personajes y
geografía, y aprobó arreglar los fallos y hacer una muestra en la quebrada de los presos.

![Antes y ahora: la quebrada](../img/f15/quebrada-viva.jpg)

## Fallos corregidos (en todos los niveles)

| Qué se veía | Causa | Ahora |
| --- | --- | --- |
| Claros pálidos en los cerros lejanos | El pie de un apu se dibujaba delante de los cerros | Los apus van siempre detrás |
| El Cusco, borrado en la batalla | Niebla baja demasiado densa | Se distingue desde el campo |
| Correas y atados metidos en la ropa; hombros que asomaban | Seguían el cuerpo, no la tela | Van sobre la ropa |
| Dientes al pie de las laderas de la quebrada | El ruido del suelo, visto desde arriba, se estira en una pared | Se lee sobre la propia pared (solo terreno silvestre) |

## La muestra: el paisaje (solo `mision_presos`)

| Qué | Cómo | Dónde se ajusta |
| --- | --- | --- |
| Curvas | El corredor serpentea unos 10 m a cada lado; el camino pasa de 232 a 248 m | `bends` en `presos_layout.tres` |
| Laderas | Estratos y bultos; 110 peñones | `quebrada_presos.tres`, `outcrops` |
| Rocas | Gastadas y en grupos: al pie de los cerros y en el arroyo | `rock_count` |
| Arroyo | Ancho irregular y orilla natural | `stream_vary`, `stream_bank` |
| Árboles | 14 arboledas, con una versión sencilla de lejos | `groves`, `grove_kinds` |
| Plantas | En manchones, no repartidas por igual | `scripts/world/sector_wild.gd` |
| Horizonte | Propio: lomas más altas y cercanas, y otros apus | `presos_backdrop.tres` |

## La muestra: la gente (en todos los niveles: los modelos son compartidos)

![Rostros y chancas](../img/f15/gente-distinta.jpg)

- **Rostros propios** y tonos de piel distintos para el comunero, el armado, el leal y el refugiado.
- **Parpadeo** de todos, cada uno a su ritmo. La boca no se mueve al hablar: queda fuera de la muestra.
- **Tres chancas** que se turnan: el de siempre, uno joven con faja en el unku y uno mayor con manto. Solo cambia
  el aspecto; vida, armas y ataques son los mismos.

## Lo que decidió el desarrollador

**Canon.** Filas aprobadas por el desarrollador (2026-12-26) y añadidas a `HISTORICAL_REFERENCES.md`:

| Elemento | Etiqueta |
| --- | --- |
| Alisos junto al arroyo de la quebrada | **Documentado** en la región: el polen de Marcacocha indica mucho aliso (*Alnus*) desde hacia 1100 (Chepstow-Lusty y Winfield, 2000, *Ambio*; leído solo en resumen). **Licencia del juego:** que crezca en esta quebrada |
| Queñuas en las laderas de la quebrada | **Licencia del juego.** Árbol andino de altura; no encontré fuente que lo ponga en el valle del Cusco en 1438. Revisar con especialista |
| Tres aspectos de guerrero chanca: unku con franjas y uno con manto | El manto y la camiseta de lana, **según los cronistas** (Cieza, *Crónica*, cap. XC; ya registrado). **Licencia del juego:** las franjas, los colores y quién lo lleva |

**Aspecto.** Aprobado por el desarrollador (2026-12-26). Queda por decidir si se extiende a los demás niveles.

## Comprobado (2026-12-26, equipo de referencia, 3D al 83 %)

| Prueba | Resultado |
| --- | --- |
| Suite completa | 876 de 876 |
| Caminata de punta a punta | 93 FPS de media, 70 en el 1 % peor; máximo 132 draw calls y 0,95 M de primitivas |
| Misión entera, jugada por el bot (dos pasadas) | Terminada en 4:39 y 4:44, sin atascos; 96 y 102 FPS de media, 55 y 75 en el 1 % peor |
| Exportar para Linux y Windows | Hecho; la de Linux arranca |

En la primera pasada hubo dos tirones (153 y 99 ms) hacia el segundo 148. En la segunda no aparecieron; no sé la causa.

## No verificado
- Jugarlo a mano: ritmo, combate en las curvas y si el camino se lee bien.
- La build de Windows, ejecutándose.
- Los FPS de los demás niveles con los tres chancas y el parpadeo.
