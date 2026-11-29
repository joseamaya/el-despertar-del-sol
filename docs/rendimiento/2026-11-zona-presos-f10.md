# Rendimiento · la misión B, la quebrada (F10, tareas 6a y 6b)

**Fecha:** 2026-11-28 · **Equipo:** la GPU de referencia (Intel RPL-S, Vulkan) ·
**Renderer:** Mobile · **3D:** 83 %.

**Qué es:** la quebrada de «Los presos de Conchacalla» (`F10-diseno-misiones.md` §4).
Mide 80 × 270 m y es casi un pasillo:
- **La boca, abajo:** por donde se entra y adonde se vuelve con los presos.
- **El fondo:** un arroyo que baja por un lado desde un manantial bajo el mirador, con
  laderas altas a los dos lados y peñas sueltas.
- **El mirador:** una loma desde la que se ve el campamento, más abajo.
- **El campamento:** en una hondonada al final, con su fogón, fardos y cestos. Ahí estarán
  los presos atados (6b).

Datos en `resources/levels/presos_layout.tres`; escena `scenes/levels/mision_presos.tscn`,
que hereda de Carmenca. El catálogo ya manda aquí la misión. Hasta la 6b se juega con la
secuencia provisional: rótulo y llegar al final del camino, en el campamento.

## Capturas

A la altura de los ojos de Cusi, salvo la última.

| | |
| --- | --- |
| ![Boca](../img/f10/presos-boca.jpg) La boca de la quebrada | ![Arroyo](../img/f10/presos-arroyo.jpg) El arroyo |
| ![Subida](../img/f10/presos-subida.jpg) Subiendo hacia el mirador | ![Mirador](../img/f10/presos-mirador.jpg) Desde el mirador, el campamento |
| ![Campamento](../img/f10/presos-campamento.jpg) El campamento | ![Vuelta](../img/f10/presos-vuelta.jpg) Desde el campamento, mirando atrás |

![Plano](../img/f10/presos-alto.jpg)

**Plano desde lo alto.** Solo sirve para ver la forma: desde ahí se ve dónde acaba la zona,
algo que Cusi no ve. Desde el campamento, mirando atrás, el horizonte es la loma del
mirador.

## Medido

Benchmark: el recorrido entero del camino (`--walk`), dos pasadas.

| | Pasada 1 | Pasada 2 |
| --- | --- | --- |
| FPS medios | 145,6 | 151,5 |
| 1 % más lento | 101 FPS | 103 FPS |
| Frames de más de 16,7 ms | 0 | 0 |
| Primitivas máx. | 0,42 M | 0,42 M |
| Draw calls máx. | 89 | 89 |

**Lo que dice:** es la zona más barata del capítulo, por ser un pasillo. Sobra margen
para los siete chancas, los tres presos y el refuerzo de la 6b.

## Un fallo del navmesh, corregido

**El síntoma:** la boca de la quebrada quedaba fuera del navmesh, el mapa por el que andan
los enemigos (y ahora los presos).

**La causa:** el horneado se limita a una caja alrededor del pasillo. Esa caja se calculaba
en coordenadas del mundo, pero Godot la aplica en las del sector, que está girado 45°.
Resultado: cada nivel perdía unos 20 m de cada punta, y a lo ancho no se limitaba nada.

**A quién afectaba:** a todos los niveles. En Carmenca, la salida de Cusi y el final del
paso estaban fuera del navmesh, pero ningún enemigo llegaba hasta ahí y no se notaba.

**El arreglo:** la caja se da en las coordenadas del sector
(`SectorNavigation.bake`). Ahora cada nivel tiene navmesh en todo su largo y solo en el
ancho del pasillo, y hornea en 16–76 ms. Hay una prueba nueva que comprueba que los dos
extremos del camino de cada nivel del capítulo están en el navmesh
(`tests/world/test_sector_navigation.gd`). Con el filtro antiguo falla en Carmenca y en la
quebrada.

**Un efecto secundario, también corregido:** con el navmesh nuevo, los puntos del camino
quedaban unos 0,55 m sobre el suelo, en vez de 0,45 m. El agente de los guerreros da por
alcanzado un punto a menos de 0,5 m, contando la altura, así que un explorador se quedaba
parado sin llegar a su ronda (lo pilló la prueba de las patrullas de Carmenca). Ahora el
agente baja los puntos 0,5 m (`path_height_offset`) en los guerreros y en los presos.

**Carmenca con el navmesh nuevo:** el bot la juega entera (`--playthrough`) en la GPU de
referencia. Termina, sin atascos, en 286 s de juego, con 129,5 FPS de media, 0,96 M
primitivas como máximo y un frame de 31 ms (de compilar shaders, en la exploración).

## La misión (6b)

**La secuencia** (`resources/slice/mision_presos.tres`), según el diseño (§4):
1. **La boca:** se entra en la quebrada.
2. **La patrulla:** un lancero que va y viene de lado a lado del fondo.
3. **El mirador:** Cusi mira hacia el campamento y dice dos líneas. **Punto de control 1.**
4. **El campamento:** dos porras y un lancero; al caer los tres, llega otra porra por detrás,
   con el aviso de refuerzos de Carmenca.
5. **Desatar a los presos,** uno a uno. **Punto de control 2,** al empezar a desatar. Uno
   cuenta que los cogieron en Conchacalla para que enseñaran el camino al Cusco.
6. **Escolta quebrada abajo,** hasta la emboscada.
7. **La emboscada:** dos porras salen de detrás de dos peñas junto al arroyo, ya sabiendo
   dónde está Cusi. Los presos se agachan.

   ![Emboscada](../img/f10/presos-emboscada.jpg)
   Bajando con los presos: las dos peñas, a la derecha del arroyo, tapan a los de la emboscada.
8. **Escolta hasta la boca** y, allí, el mayor de los presos. Se vuelve al centro.

**Si cae un preso** (o Cusi), se repite el combate desde el punto de control 2, con los tres
presos junto a Cusi. En el reintento, los de la emboscada esperan escondidos en vez de
correr hasta el campamento.

**Nuevo en el código:**
- `ArenaController.ambush_zones`: los guerreros de esas zonas salen a por Cusi en cuanto
  empieza el paso (en la misión B, la zona 3).
- El bot (`SlicePlaythroughDriver`) recorre el camino también hacia atrás y, en los pasos
  `ESCORT`, espera si algún preso se queda a más de 6 m.

**Un atasco del bot, corregido:** el camino acababa en (-2, -112), justo detrás del preso 2
sentado. Una de cada tres partidas, el bot salía del combate hacia ese punto y empujaba al
preso sin llegar nunca. El camino acaba ahora en el centro del campamento, delante de los
presos, y una prueba comprueba que no pasa a menos de 2,5 m de ninguno.

**La partida del bot** (`--playthrough`) en la GPU de referencia, tres veces seguidas:

| | Partida 1 | Partida 2 | Partida 3 |
| --- | --- | --- | --- |
| Terminada | Sí | Sí | Sí |
| Tiempo de juego | 274 s | 265 s | 269 s |
| FPS medios | 150,9 | 146,9 | 148,8 |
| 1 % más lento | 99 FPS | 90 FPS | 91 FPS |
| Frames de más de 16,7 ms | 0 | 2 | 3 |
| Peor frame | 15,6 ms | 19,7 ms | 18,9 ms |
| Primitivas máx. | 0,54 M | 0,54 M | 0,56 M |

Después se movió el escondite de la emboscada (una peña más y la zona más cerca del fondo).
Con eso, una cuarta partida: terminada, 267 s, 151,2 FPS, ningún frame de más de 16,7 ms y
0,54 M primitivas.

**Las otras partidas con el bot nuevo,** porque ahora también anda hacia atrás: Carmenca
termina en 272 s a 127,2 FPS (antes, 286 s) y la misión A en 155 s a 128,2 FPS (antes,
148 s).

Con los siete chancas, el refuerzo y los tres presos sigue siendo el nivel más barato del
capítulo, y sobra margen frente al límite de 1,2 M.

## Sin verificar

- **Jugarla a mano.** Solo la ha jugado el bot, que no puede morir. Falta saber si se
  entiende y si es justa, sobre todo:
  - si la emboscada sorprende o se ve venir;
  - si los presos estorban al pelear;
  - si escoltarlos a su paso resulta lento.
- **El escondite de la emboscada:** la captura muestra las peñas, pero no a los guerreros
  (la herramienta no los pone), así que no he visto cuánto asoman.
