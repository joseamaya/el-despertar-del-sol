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
| La ciudad de abajo | Maqueta a 500 m | El mismo terreno del prólogo: sus casas, cercos, terrazas, arroyos y camino (`NeighbourSector`) |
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

- 863 de 863 pruebas. Las nuevas (`test_lower_sector.gd`) comprueban que abajo está el mismo trazado del prólogo, que
  los dos terrenos se unen en el borde, que nada tapa la ciudad desde el inicio ni sus techos desde la cumbre, y que
  los andenes no forman una muralla.
- El jugador real no puede salirse por el borde sin muro. La prueba encontró un fallo: el límite invisible se apoyaba
  en las laderas y quedaba en el aire sobre el camino. Corregido en `SectorBuilder`, para todos los niveles.
- La familia que huye baja ahora hacia el Cusco y se cruza con Cusi al salir.
- **Geometría:** Carmenca pasa de 0,93 a 0,96 M de primitivas y de 146 a 194 llamadas; el prólogo, de 1,14 a 1,06 M y
  de 196 a 240. Límites: 1,2 M y 350.

## Rendimiento

Carmenca con la build de Linux en el equipo de referencia, 3D al 83 %, sin límite de cuadros.
Dos pasadas alternadas de cada una en ritmo y en combate; una sola en la carga.

| | Antes | Ahora |
| --- | --- | --- |
| Recorrido, FPS medios | 106 | 90 |
| Combate del paso con aliados, FPS medios | 96 | 85 |
| Combate, 1 % más lento | 63–65 | 60–61 |
| Combate, primitivas máximas | 1,11 M | **1,34 M** (el límite es 1,2 M) |
| Combate, draw calls | 218 | 268 |
| Carga del nivel | 2,3 s | 3,0 s |

El prólogo sigue igual (89 FPS).

**Recorte posterior:** desde más de 300 m, la ciudad de abajo se dibuja con las casas lejanas del
kit y sin muros, vasijas ni surcos (`NeighbourSector`). El combate del paso baja a 1,12 M de
primitivas y sube de 81 a 88 FPS (1 % más lento: 60), y en las capturas no se nota la diferencia.

## Corregido al grabar el tráiler

- La gente que camina dejaba su cuerpo físico donde empezó. En la escalera de Carmenca, la
  familia que huye formaba una pared invisible y Cusi quedaba encajado varios segundos. El
  cuerpo ahora va con cada persona (`SectorCrowd`, con prueba).
- Los refuerzos del paso aparecían a la vista y, por un instante, con los brazos en cruz. Ahora
  nacen 6,5 m más atrás, detrás de la cuesta (su borde sube 0,7 m), y ya en pie desde el primer
  cuadro. Tardan un poco más en llegar. Si Cusi sube la cuesta antes, todavía puede verlos salir.
- La neblina de las ofrendas volvía blanco el terreno cercano y dejaba nítidos los cerros, las
  nubes y el humo, que se dibujan sin niebla. `MistVeil` los cubre a la vez, en Carmenca y en
  el centro.

## Después: también desde el prólogo (2026-12-29)

El enlace solo funcionaba en un sentido: ver `F15-un-solo-cusco.md`.

## No verificado

- Jugarlo de principio a fin, y la build de Windows en Windows.
- Desde la cumbre solo se ven los techos del fondo de la ciudad: la propia ladera tapa el resto.
- El centro del capítulo sigue con su propia forma de ciudad.
