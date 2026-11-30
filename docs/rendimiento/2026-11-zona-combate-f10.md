# Rendimiento · la ladera de «Ante los curacas» (F10, tarea 9a)

**Fecha:** 2026-11-29 · **Equipo:** la GPU de referencia (Intel RPL-S, Vulkan) ·
**Renderer:** Mobile · **3D:** 83 %.

**Qué es:** la zona del combate visible. Mide 120 × 170 m: una ladera abierta cerca del
Cusco que sube unos 25 m.
- **La llegada, abajo:** unas casas y un corral; Cusi sube desde aquí con Vicaquirao.
- **La ladera:** larga y despejada, con ichu, piedras y peñas a los lados. Aquí se pelea
  dos veces; la segunda, más arriba.
- **El rellano, arriba:** un llano al final de un talud con peñas, desde el que miran los
  curacas (puntos `Curaca_1` a `Curaca_3`). Detrás, una loma.

Datos en `resources/levels/combate_layout.tres`; escena `scenes/levels/mision_combate.tscn`,
que hereda de Carmenca. El catálogo ya manda aquí la misión. Hasta la 9b se juega con la
secuencia provisional.

**Por qué una zona nueva y no la ladera de Carmenca:** lo decidiste con el plan; repetir
Carmenca habría sido volver al mismo sitio.

## Capturas

A la altura de los ojos de Cusi, salvo las dos últimas.

| | |
| --- | --- |
| ![Llegada](../img/f10/combate-llegada.jpg) La llegada | ![Media](../img/f10/combate-media.jpg) Media ladera, donde se pelea primero |
| ![Subida](../img/f10/combate-subida.jpg) Hacia el rellano, donde se pelea después | ![Rellano](../img/f10/combate-rellano.jpg) Desde el rellano: lo que ven los curacas |
| ![Lado](../img/f10/combate-lado.jpg) El talud con peñas bajo el rellano, desde un lado | ![Plano](../img/f10/combate-alto.jpg) Plano desde lo alto |

**Un ajuste tras las primeras capturas:** la ladera parecía llana y el rellano no se
distinguía. Ahora sube más (de 17 a 25 m), tiene un talud con peñas bajo el rellano y una
loma detrás.

**Desde el rellano, al fondo,** el suelo acaba en la llanura gris del horizonte, como en
las misiones A y C.

## Medido

Benchmark: el recorrido entero del camino (`--walk`), dos pasadas.

| | Pasada 1 | Pasada 2 |
| --- | --- | --- |
| FPS medios | 161,6 | 167,5 |
| 1 % más lento | 98 FPS | 122 FPS |
| Frames de más de 16,7 ms | 1 (17,1 ms) | 0 |
| Primitivas máx. | 0,35 M | 0,35 M |
| Draw calls máx. | 100 | 100 |

**Lo que dice:** es la zona más barata del capítulo. Sobra margen para los dos combates,
los aliados y los curacas de la 9b.

## Pruebas

`tests/world/test_mision_combate.gd`:
- el catálogo carga esta escena para `combate_visible`;
- están los puntos de la misión;
- ninguna casa ni objeto pisa el camino;
- los curacas quedan por encima de los dos combates y lejos de ellos, y el segundo combate
  está más arriba que el primero;
- desde la llegada se alcanzan por el navmesh todos los puntos, los sitios de aparición y
  los de los refuerzos.

## Sin verificar

- **Jugarla a mano:** si la ladera se siente como una subida y si el rellano se ve desde
  abajo mientras se pelea.
