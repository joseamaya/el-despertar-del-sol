# F15 — Laderas naturales en las misiones

Tarea 7 del backlog. En las cuatro misiones, los costados eran cortes rectos: subían siempre con la
misma pendiente y a la misma altura, y arriba acababan planos como una mesa.

![Arriba, antes; abajo, ahora: valle, quebrada, pueblo y ladera del combate](../img/f15/laderas-misiones.jpg)

## Cómo son ahora

- **Un talud bajo al pie,** gastado, con entrantes y salientes. Es lo que detiene a Cusi.
- **Una ladera encima,** con lomas de distinta altura y cárcavas que bajan por ella.
- **La cresta sube y baja** contra el cielo, también al fondo de cada nivel.
- **Cada misión tiene la suya,** en `resources/hills/`: altas y cerradas en la quebrada, bajas en el
  pueblo.

El terreno por donde se camina y se pelea conserva su forma. Al pie de las laderas hay hasta 5 m más
de suelo en los entrantes.

## Un fallo que ya estaba: se podía caer del nivel

Al empujar a Cusi contra todos los bordes salió que **podía salir del nivel y caer al vacío**:

- **En las cuatro misiones,** por el extremo de abajo: el muro era más corto que el terreno.
- **En Susurpuquio,** por detrás del manantial y por las esquinas de abajo.

Ahora los muros llegan hasta la ladera, y detrás del manantial hay uno bajo de piedra que deja ver los
fuegos chancas. El prólogo y Carmenca no tenían el fallo; el centro ya se comprobó en F14.

`tests/world/test_mission_hills.gd` lo repite en esos cinco niveles con el jugador real.

## Rendimiento

Equipo de referencia, 3D al 83 %, 2026-12-23. **Todas las pasadas compartieron el equipo con otros
programas,** en distinta medida.

| Nivel | FPS medio | 1 % más lento | Draw calls máx. | Primitivas máx. |
| --- | --- | --- | --- | --- |
| Pueblo del camino | 140 | 80 | 107 | 0,54 M |
| Quebrada de los presos | 98 | 49 | 79 | 0,70 M |
| Combate visible | 98 | 43 | 84 | 0,47 M |
| Combate visible, pelea | 109 | 42 | 104 | 0,54 M |
| Susurpuquio | 117 | 66 | 76 | 0,46 M |
| Ayllu del valle | 48 a 89 | sin dato fiable | 105 | 0,62 M |

- Son la mejor pasada de cada nivel; otras, con el equipo más cargado, bajaron de 60 de media en el
  pueblo, la quebrada y el valle, **también con la build anterior** cuando se midió a la vez.
- Comparadas en el pueblo alternando el orden, la build nueva no salió más lenta (140 y 55 frente a 112
  y 47).
- La geometría cambia entre un −2 % y un +9 %. Sigue muy por debajo del presupuesto.
- **El valle hay que repetirlo con el equipo libre** antes de cerrar F15.

## No verificado

- La sensación al jugar y la build de Windows.
- Si los enemigos aprovechan bien los entrantes nuevos al pie de las laderas.
- Los costados de Susurpuquio siguen rectos: son bajos y de noche casi no se ven.

## El prólogo, después (2026-12-24)

> Sustituido el mismo día: el prólogo está dentro del Cusco y ya no lleva laderas (`F15-prologo-en-el-cusco.md`).

El desarrollador pidió las mismas laderas para el prólogo. Llevan su propio ajuste, `resources/hills/ayllu.tres`,
y el nivel es más ancho a los lados para que quepan. El camino, las casas y la gente no se mueven; los muros de
los dos extremos llegan hasta el pie de la ladera.

![Antes y ahora](../img/f15/laderas-prologo.jpg)

- **Bordes:** la prueba que empuja a Cusi contra todos los bordes incluye ahora el prólogo.
- **Rendimiento:** 92 · 97 · 95 FPS, frente a 93 · 97 · 99 de la build anterior; 0,54 M de primitivas frente a 0,49 M.
- **`mision_esbozo`** usa el mismo terreno, así que también cambia.

## El Carmenca (2026-12-24)

También a petición del desarrollador. Su ajuste es `resources/hills/carmenca.tres`. El camino, las casas, las
peleas y los andenes de la zona jugable no se mueven.

![Antes y ahora](../img/f15/laderas-carmenca.jpg)

- **Andenes:** cada muro llega hasta el pie de la ladera de su lado (`SectorLayout.side_reach`). Ladera arriba,
  los escalones del terreno se van suavizando; al pie todavía se notan un poco.
- **Bordes:** hay pruebas nuevas que empujan a Cusi contra todos los bordes y comprueban que los muros de los
  andenes no dejan huecos.
- **Rendimiento**, build nueva frente a la anterior, pasadas alternadas (media / 1 % peor):

| Medida | Ahora | Antes |
| --- | --- | --- |
| Camino entero | 91/54 · 94/69 | 89/31 · 92/64 |
| Pelea del paso | 75/48 · 86/41 | 78/44 · 87/51 |

  La media queda igual, dentro de lo que varía de una pasada a otra. Los peores momentos del paso siguen por
  debajo de 60, como antes.
- **Siguen rectos** los costados de Susurpuquio.
