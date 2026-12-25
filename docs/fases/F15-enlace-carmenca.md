# F15 — Del prólogo a Carmenca, un solo lugar

Lo pidió el desarrollador (2026-12-24) después de jugarlo: el prólogo está bien, pero al pasar a Carmenca «es otra
ciudad», detrás de una muralla de piedra, y abajo no se ve lo que se veía antes.

![Antes y ahora](../img/prologo/enlace_carmenca.jpg)

## La causa

- Carmenca dibujaba una **maqueta** de la ciudad a 500 m, con casas de una sola forma. No se reconocía.
- Un **muro** cruzaba todo el arranque del nivel, justo entre Cusi y la ciudad.
- Cuesta arriba, cinco **andenes con muro de lado a lado** parecían una fortaleza.

## El arreglo

| Lugar | Antes | Ahora |
| --- | --- | --- |
| La ciudad de abajo | Maqueta a 500 m | El mismo terreno del prólogo: sus casas, cercos, terrazas, arroyos y camino (`LowerSector`) |
| El inicio de Carmenca | Muro de pirca de 93 m | El borde de la última terraza del prólogo, cerrado por un límite invisible |
| Los andenes de Carmenca | Cinco muros enteros, sin casas | Tramos de muro y taludes de tierra (`terrace_gaps`), con 18 casas más |
| El final del prólogo | Un talud de 4 m que cortaba el camino | Dos terrazas con escalera: el camino sigue hacia Carmenca |
| La cumbre final | El Cusco quedaba tapado | 7 m más alta: se ven los techos del fondo de la ciudad |
| La bruma de Carmenca | Tapaba todo a 200 m | Más ligera. El sol y los colores del amanecer no cambian |

Si cambia el prólogo, cambia lo que se ve desde Carmenca: es el mismo recurso (`BackdropLayout.below`).

También cambian los muros de las terrazas del prólogo: ahora son tramos con tierra entre ellos, para que las dos
laderas se parezcan.

`BackdropTown`, la maqueta anterior, se quita: ya no la usa ningún nivel.

## Histórico

Sin filas nuevas: el registro ya recoge como licencia del juego la disposición de Carmenca (F3) y el Cusco que sube
hacia Carmenca con terrazas y casas (F14).

## Comprobado

@@

## No verificado

- Jugarlo de principio a fin, y la build de Windows en Windows.
- La ciudad se ve sin gente y sus casas no proyectan sombra desde Carmenca.
- El centro del capítulo sigue con su propia forma de ciudad.
