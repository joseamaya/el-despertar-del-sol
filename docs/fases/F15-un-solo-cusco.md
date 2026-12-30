# F15 — Un solo Cusco, visto desde los dos niveles

El 2026-12-29 el desarrollador preguntó si el Cusco del prólogo y el de Carmenca son el mismo escenario, porque los veía
distintos.

![Antes y ahora](../img/f15/un-solo-cusco.jpg)

## La revisión

Se construyeron los dos niveles y se comparó la geometría de cada pieza. **La ciudad es la misma**: terreno, 52 casas,
afueras, cercos, terrazas, escaleras, arroyos y camino coinciden vértice a vértice. Lo que cambiaba era lo demás:

| Diferencia | Causa | Ahora |
| --- | --- | --- |
| Desde el prólogo no había ladera arriba, solo cielo | Carmenca dibujaba la ciudad de abajo, pero el prólogo no dibujaba Carmenca | La Carmenca real, en su sitio (`BackdropLayout.above`) |
| La ciudad de abajo, vacía | No se le ponía gente | Nueve personas en calles y plaza; dos caminan. Sin nombre ni frases |
| Sus casas no daban sombra | Se quitó por rendimiento | Dan sombra con la forma de la casa sencilla; también cercos y terrazas |
| La tierra gastada al pie de las casas no aparecía | El mapa se leía desde el centro de Carmenca | Se lee desde el centro de la ciudad |
| Las casas redondas eran cuadradas a más de 300 m | Se usaba una sola casa lejana | Cada una con su forma |
| Atardecer y amanecer | Es otra hora | Sin cambios |

También se quitan los puntos blancos que aparecían a contraluz en cerros y techos lejanos: era el brillo del sol en
tierra y paja vistas casi de canto. Ese brillo se apaga entre 20 y 60 m, **en todos los niveles**; de cerca no cambia.

`LowerSector` pasa a llamarse `NeighbourSector`, porque ahora sirve para los dos sentidos.

## Rendimiento

Equipo de referencia, 1080p con el 3D al 83 %, desde el editor. Con y sin lo nuevo, alternados en la misma partida, con
la cámara quieta y sin combate. Tiempo de GPU, mediana de la pasada más tranquila:

| Vista | Sin | Con |
| --- | --- | --- |
| Prólogo, plaza | 12,0 ms | 12,7 ms |
| Prólogo, calle | 10,0 ms | 10,7 ms |
| Prólogo, final de la subida | 5,1 ms | 7,4 ms |
| Prólogo, inicio | 11,1 ms | 11,8 ms |
| Carmenca, inicio | 12,0 ms | 12,4 ms |
| Carmenca, zona del primer combate (sin enemigos) | 12,3 ms | 13,0 ms |

- El límite para 60 FPS es 16,7 ms. Había otros programas usando la máquina, y en otras pasadas el tiempo total por
  cuadro llegó a 17 ms, con y sin lo nuevo: vale la diferencia, no la cifra exacta.
- La plaza del prólogo pasa de 1,27 a 1,33 M de primitivas. Ya superaba el límite de 1,2 M.
- El prólogo tarda unos 0,8 s más en cargar.

## Histórico

Sin filas nuevas: el registro ya recoge como licencia del juego la disposición de Carmenca (F3) y el Cusco que sube hacia
ella (F14).

## Comprobado

- La suite completa: 939 pruebas, con tres nuevas en `test_neighbour_sector.gd` (Carmenca está en su sitio sobre el
  prólogo, la gente no pisa casas ni puquios, y camina sobre el suelo de la ciudad).
- La prueba que cuenta las piezas de Carmenca deja fuera a la gente de la ciudad, como ya hacía con sus casas.

## No verificado

- El recorrido jugado de principio a fin, el combate con enemigos medido, y la build en Windows.
- El centro sigue con su propio trazado de Cusco: ninguna de sus 43 casas coincide con las del prólogo.
