# F15 · Muestra: laderas y suelo naturales en Provisiones

**Fecha:** 2026-12-27 (tarea 17). El desarrollador aprobó hacer una muestra en un solo nivel, después de repasar
el video del capítulo. **Estado:** aprobada por el desarrollador el 2026-12-27. Extenderla a otros niveles, por decidir.

![Izquierda, antes; derecha, ahora](../img/f15/laderas-provisiones.jpg)

## Qué cambia (solo `mision_provisiones`)

| Qué se veía | Ahora | Dónde se ajusta |
| --- | --- | --- |
| Franja oscura con dientes al pie de los cerros | Taludes de tierra y pasto; la roca asoma por tramos | `soil_banks` en `ambience/provisiones.tres` |
| Matas iguales, claras y repartidas por igual en la ladera | Crecen en manchones, toman la luz de su ladera y, al alejarse, el color del suelo | `far_blend`, `far_tussocks`; `gentle` en el trazado |
| Cerros lisos | Más altos, con lomos, quebradas y estratos | `hills/valle.tres` |
| Suelo vacío | Pasto corto más alto y dorado en el centro de cada mancha, y más ichu | `turf`, `turf_tall`, `turf_gold`, `ichu_corridor_density` |
| Rocas facetadas | Gastadas y en grupos, con 24 peñones medio enterrados | `rock_count`, `outcrops` |
| Arroyo recto y celeste | Con curvas, ancho irregular y agua más oscura | `streams`, `stream_vary`, `water` en la paleta |

El camino, los combates, las casas y los campos están donde estaban. El muro bajo de la entrada termina ahora en
tramos cortos que suben por la ladera. Los valores nuevos valen 0 en los demás niveles, que quedan igual.

## Medido (equipo de referencia, 1080p, 3D al 83 %, girando la cámara, tres rondas alternadas)

| Lugar | Antes: mediana / 5 % peor | Ahora: mediana / 5 % peor |
| --- | --- | --- |
| Inicio | 123 / 93 FPS | 103 / 78 FPS |
| Encuentro del rastro | 103 / 82 FPS | 89 / 71 FPS |
| Encuentro de los porteadores | 86 / 67 FPS | 79 / 65 FPS |

Se midió en el editor, no en una build exportada, y antes del último retoque del arroyo y del muro.

## No verificado
- Jugarlo a mano: si el pasto más alto estorba en los combates o al buscar los fardos.
- Una build exportada y Windows.

## Queda pendiente
- La loma que se ve detrás del muro de la entrada es del fondo lejano y sigue más oscura que el valle.
- Árboles: no hay ninguno. Los alisos y queñuas solo están registrados para la quebrada de los presos.
