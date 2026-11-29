# Rendimiento · la zona de la misión C (F10, tarea 7a)

**Fecha:** 2026-11-28 · **Equipo:** la GPU de referencia (Intel RPL-S, Vulkan) ·
**Renderer:** Mobile · **3D:** 83 %.

**Qué es:** el pueblo del camino de «Irse o quedarse» (`F10-diseno-misiones.md` §5). Mide
140 × 140 m, en una ladera suave:
- **La llegada, abajo:** el camino sube desde el valle hasta el pueblo.
- **La plazuela:** rodeada de casas, con un fogón y asientos. Ahí estarán el anciano que
  quiere irse y la mujer que quiere quedarse (7b).
- **Una kancha con pirca y portada,** a un lado, y casas sueltas alrededor.
- **El camino de Xaquixaguana:** sale de la plazuela cuesta arriba y se pierde en un
  collado. A su lado, fardos y cestos ya atados para el viaje, y un corral arriba.

Reutiliza las casas, las pircas y las portadas del centro. Datos en
`resources/levels/disputa_layout.tres`; escena `scenes/levels/mision_disputa.tscn`, que
hereda de Carmenca. El catálogo ya manda aquí la misión. Hasta la 7b se juega con la
secuencia provisional.

## Capturas

A la altura de los ojos de Cusi, salvo la última.

| | |
| --- | --- |
| ![Llegada](../img/f10/disputa-llegada.jpg) La llegada | ![Plazuela](../img/f10/disputa-plazuela.jpg) La plazuela |
| ![Fardos](../img/f10/disputa-fardos.jpg) Los fardos atados junto al camino | ![Camino](../img/f10/disputa-camino.jpg) El camino de Xaquixaguana |
| ![Atrás](../img/f10/disputa-atras.jpg) Desde lo alto del camino, mirando atrás | ![Plano](../img/f10/disputa-alto.jpg) Plano desde lo alto |

**El plano desde lo alto** solo sirve para ver la forma: desde ahí se ve dónde acaba la
zona, algo que Cusi no ve. Desde el pueblo, el horizonte es el collado.

**Dos ajustes tras las primeras capturas:**
- La plazuela parecía un pastizal: menos ichu y menos piedras en lo llano, como en el centro.
- El borde de abajo se cerraba en dos losas grises. Ahora el suelo sigue abierto hacia el
  valle, como en la misión A.

## Medido

Benchmark: el recorrido entero del camino (`--walk`), dos pasadas.

| | Pasada 1 | Pasada 2 |
| --- | --- | --- |
| FPS medios | 150,0 | 141,4 |
| 1 % más lento | 98 FPS | 87 FPS |
| Frames de más de 16,7 ms | 0 | 0 |
| Peor frame | 12,2 ms | 15,0 ms |
| Primitivas máx. | 0,44 M | 0,44 M |
| Draw calls máx. | 111 | 111 |

**Lo que dice:** con 19 casas cuesta lo mismo que la quebrada. Sobra margen para los tres
exploradores y la gente del pueblo de la 7b.

## Sin verificar

- **Andarla a mano.** Solo la ha recorrido el benchmark.
- **Las llamas** del diseño no están: el corral está vacío. Las llamas del kit van unidas a
  la escena de la familia de Carmenca. Se pueden añadir en la 7b si hacen falta.
