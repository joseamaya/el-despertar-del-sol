# El Apoyo se ve en el centro (F10, tarea 8)

**Fecha:** 2026-11-29 · **Equipo:** la GPU de referencia (Intel RPL-S, Vulkan) ·
**Renderer:** Mobile · **3D:** 83 %.

## Qué cambia

Según el estado de cada ayllu, aparece gente en su kancha del centro:

| Ayllu | Neutral | Simpatizante | Aliado |
| --- | --- | --- | --- |
| **Del valle y quilescachis** | La kancha vacía, como antes | Vuelven 4 personas a la kancha; una dice una frase al pasar | Además, 3 hombres armados junto al curaca, en la portada |
| **Pueblo del camino, «Quedaos»** | Vacía | 4 personas, y los 3 hombres armados ya desde Simpatizante | Igual |
| **Pueblo del camino, «Que se vaya quien quiera»** | Vacía | Solo 2 personas | Vuelven el anciano y los dos que se fueron, con 1 hombre armado |
| **Carmenca** (llamas liberadas) | — | 2 comuneros del paso en la plaza | Igual |

- **La frase de la anciana** «Los curacas no vendrán hasta ver quién gana» deja de oírse en
  cuanto uno de los tres curacas del centro es Simpatizante.
- **Los hombres armados** llevan ropa de comunero, un ceñidor verde y una porra colgada de
  la mano.
- **En el peor caso** (todos Aliados y «Quedaos») hay 23 personas más.

**Por qué una porra y no una lanza:** el registro da la lanza larga a los chancas, y a los
incas hondas, porras, hachas y flechas («Armas de los chancas», Sarmiento, cap. XXVIII).
Lo marcó el `canon-check`.

## Capturas

Kancha del valle, desde fuera de la portada (5 m de alto, para ver por encima de la pirca):

| | | |
| --- | --- | --- |
| ![Neutral](../img/f10/apoyo-neutral.jpg) Neutral | ![Simpatizante](../img/f10/apoyo-simpatizante.jpg) Simpatizante | ![Aliado](../img/f10/apoyo-aliado.jpg) Aliado |

Pueblo del camino, según la decisión de la misión C:

| | | |
| --- | --- | --- |
| ![Quedaos](../img/f10/apoyo-quedarse.jpg) «Quedaos», Simpatizante | ![Irse](../img/f10/apoyo-irse.jpg) «Que se vaya quien quiera», Simpatizante | ![Vuelven](../img/f10/apoyo-vuelven.jpg) Los que se fueron vuelven (Aliado) |

| | |
| --- | --- |
| ![Guardia](../img/f10/apoyo-guardia.jpg) Dos hombres armados del curaca del valle | ![Carmenca](../img/f10/apoyo-carmenca.jpg) Los del paso de Carmenca, junto al camino |

## Cómo está hecho

- **`SectorPerson`** gana una condición:
  - `ayllus`, con `min_level` y `max_level`: cada ayllu de la lista tiene que estar en ese
    rango;
  - `flag` y `without_flag`, flags del capítulo.

  `is_present()` la evalúa. Sin partida (pruebas, benchmark, la `0.2-slice`), todos los
  ayllus son Neutrales y no hay flags: el centro queda como antes.
- **`SectorCrowd`** recibe el Apoyo y el progreso del capítulo por `LevelEntry.crowds`, en
  `prepare()`. A quien no cumple, no lo pone; su índice queda vacío.
- **La gente del Apoyo** está en `resources/levels/centro_apoyo.tres`, en un nodo
  `SupportCrowd` del centro. Sus frases salen por el mismo `PassingLine`
  (`more_crowds`).
- **Para herramientas:** `ChapterPreset` (`tools/chapter_preset.gd`) da a un nivel un Apoyo
  y unos flags. El benchmark y `level_capture` aceptan `--support=2` o
  `--support=ayllu_valle:1,…`, y `--chapter-flag=…`.

## Medido

Mismo día y mismos comandos, antes (sin Apoyo) y en el peor caso
(`--support=2 --chapter-flag=disputa_quedarse`):

| | Sin Apoyo | Peor caso |
| --- | --- | --- |
| Andando y girando (25 s), FPS medios | 98,0 · 99,6 | 95,7 · 94,1 |
| Ídem, p99 | 12,9 · 12,5 ms | 13,1 · 12,8 ms |
| Ídem, primitivas máx. | 0,85 M | 0,87 M |
| Ídem, draw calls máx. | 205 | 230 |
| Recorriendo el camino, FPS medios | 105,7 | 119,1 |
| Ídem, primitivas máx. | 0,81 M | 0,84 M |
| Ídem, draw calls máx. | 187 | 220 |

**Lo que dice:**
- **Cuesta poco:** unos 4 FPS al girar y unos 25 draw calls más. La diferencia al recorrer
  el camino (106 frente a 119) es ruido de la máquina; las dos pasadas están por encima de
  100 FPS.
- **Los FPS de hoy son más bajos que en la tarea 1** (98 frente a 115 sin Apoyo, con el
  mismo comando). Las dos columnas se midieron seguidas, así que la comparación vale.
- **Las primitivas apenas suben** porque las kanchas quedan a los lados y casi nunca se ven
  las tres a la vez. Una cuenta a lo bruto, con los 23 cuerpos a la vista y sin LOD, daría
  unos 0,3 M más, todavía por debajo de 1,2 M. Esa vista no se ha medido.

## canon-check de los textos

| Clave | Afirmación | Estado | Etiqueta | Fuente / fila |
| --- | --- | --- | --- | --- |
| HUB_SUPPORT_VALLE | Vuelven a casa; guardan lo que dejaron los chancas | Registrada | Licencia del juego | Misión A |
| HUB_SUPPORT_QUILESCACHIS | Ninguno enseñará el camino a los chancas | Registrada | Según los cronistas + Licencia | Misión B (Sarmiento, cap. XXVII) |
| HUB_SUPPORT_CAMINO_STAY | Se quedan con sus chacras | Registrada | Según los cronistas + Licencia | Misión C |
| HUB_SUPPORT_CAMINO_LEFT | Los que quedan están con Cusi | Registrada | Según los cronistas + Licencia | Misión C |
| HUB_SUPPORT_CAMINO_BACK | Los que se fueron vuelven a su lado | Registrada | Según los cronistas | «Los que se fueron vuelven» (Betanzos, cap. IX) |
| HUB_SUPPORT_ARMED | Hombres que manda su curaca | Registrada | Según los cronistas | «Curacas vecinos» (Betanzos, cap. VII) |
| HUB_SUPPORT_CARMENCA | Los del paso recuerdan las llamas | Registrada | Licencia del juego | Ayllu de Carmenca (F4) |
| (arte) | Los hombres de los curacas, con porra | Registrada | Según los cronistas | «Armas de los chancas» (Sarmiento, cap. XXVIII) |

**Error corregido:** la primera versión les daba una lanza. Ninguna entrada nueva para el
registro.

## Sin verificar

- **Verlo en el juego,** con una partida real: si la gente que vuelve se nota al pasar y si
  la porra se lee como arma.
- **Aliado no se alcanza todavía jugando:** llega con «Ante los curacas» (tarea 9). Hasta
  entonces, el estado Aliado solo lo han visto las pruebas y las capturas.
- **La vista con las tres kanchas a la vez** no se ha medido (ver arriba).
