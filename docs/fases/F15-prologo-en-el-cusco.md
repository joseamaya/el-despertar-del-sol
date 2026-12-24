# F15 — El prólogo, dentro del Cusco

Lo notó el desarrollador (2026-12-24): si el Cusco se ve abajo, ¿dónde está Cusi?

![Antes y ahora](../img/f15/prologo-en-el-cusco.jpg)

## La causa

El prólogo ocurre en una calle del Cusco, pero usaba casi el mismo fondo que el Carmenca: otra ciudad de 420
casas, 110 m más abajo. Además, las laderas a los lados hacían parecer la calle un pueblo en el campo.

## El arreglo

- **Alrededor:** 209 casas de fondo por los cuatro lados y muros bajos de pirca, en vez de laderas.
- **Caminos:** la calle sigue más allá de los dos extremos, y hay dos salidas laterales. No se puede pasar por
  ellas: las cierran límites invisibles, como en el centro.
- **La gente que se va** sale ahora de la ciudad por el camino de abajo; antes atravesaba el muro.
- **Fondo:** el valle queda a la misma altura que desde el centro, con las mismas 63 casas dispersas.
- **Al norte** el terreno sube un poco, hacia Carmenca.

La calle, sus diez casas y Vicaquirao no se mueven. Las laderas naturales del prólogo (`F15-laderas-misiones.md`)
duraron un día: `resources/hills/ayllu.tres` ya no existe.

## Histórico

Sin filas nuevas: el registro ya recoge como licencia del juego la calle del prólogo (F8) y el Cusco en
ladera con casas y terrazas (F14).

## Comprobado

- 835 pruebas. Las nuevas comprueban que hay casas por los cuatro lados, que no estorban los caminos, que no
  hay otra ciudad abajo y que Cusi no puede salir de la calle.
- `test_sector_navigation` fallaba a veces con la máquina cargada: no esperaba al mapa de cada nivel. Arreglada;
  12 de 12 con carga.
- **Rendimiento,** dos pasadas alternadas: 126 · 125 FPS, frente a 131 · 131 de la build anterior; 0,65 M de
  primitivas frente a 0,54 M.

## No verificado

- Jugarlo, y la build de Windows.
- `mision_esbozo`, el nivel provisional, comparte el terreno y también cambia; no lo miré en imagen.
