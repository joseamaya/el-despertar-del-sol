# F15 · Laderas y suelo naturales en Combate y Disputa

**Fecha:** 2026-12-27 (tarea 18). Extiende a dos niveles la muestra aprobada en Provisiones
(`F15-laderas-provisiones.md`). **Estado:** pendiente de la revisión del desarrollador, cada nivel por separado.

## Combate
![Izquierda, antes; derecha, ahora](../img/f15/laderas-combate-natural.jpg)

## Disputa
![Izquierda, antes; derecha, ahora](../img/f15/laderas-disputa-natural.jpg)

## Qué cambia

| Qué | Combate | Disputa |
| --- | --- | --- |
| Laderas | Taludes de tierra, lomos y estratos; matas en manchones | Igual, y los cerros algo más altos |
| Suelo | Pasto corto alto en manchas, menos matas para no perder velocidad | Pasto más bajo y ralo: es un pueblo habitado |
| Rocas | Gastadas, en grupos; riscos más bajos | Gastadas, en grupos |
| Muro de la entrada | Tramos cortos que suben por la ladera | Igual; los muros del recinto no cambian |

El camino, las casas y los encuentros están donde estaban. Se ajusta en `resources/ambience/`, `resources/hills/`
(`ladera`, `pueblo`) y `resources/levels/` de cada nivel.

## Medido (equipo de referencia, 1080p, 3D al 83 %, girando la cámara, dos rondas alternadas)

| Lugar | Antes: mediana / 5 % peor | Ahora: mediana / 5 % peor |
| --- | --- | --- |
| Combate, inicio | 101 / 83 FPS | 94 / 80 FPS |
| Combate, primer encuentro | 91 / 66 FPS | 82 / 67 FPS |
| Combate, segundo encuentro | 93 / 68 FPS | 85 / 66 FPS |
| Disputa, inicio | 126 / 98 FPS | 113 / 89 FPS |
| Disputa, encuentro | 115 / 75 FPS | 107 / 85 FPS |

Combate se midió otra vez con los mismos ajustes: 80 y 81 FPS en los encuentros, 65 y 63 en el 5 % peor. En algunas
pasadas hubo tirones, también con la versión anterior. Se midió en el editor, no en una build exportada.

## Comprobado
- Todas las pruebas pasan, por partes; `gdlint` y `gdformat --check` sin errores. Con el equipo muy cargado falló una
  vez `test_the_cast_of_each_level_is_there`, en el prólogo, que no cambia aquí; sola, pasó las dos veces. Causa sin
  investigar.
- El bot termina las dos misiones, sin ventana.

## No verificado
- Jugarlos a mano, una build exportada y Windows.
- Combate con los aliados de Apoyo del capítulo: se midió sin ellos.

## Visto de paso, sin tocar
- En Combate, cerca del rellano, el borde del camino se corta en línea recta contra el pasto. Ya estaba antes.
