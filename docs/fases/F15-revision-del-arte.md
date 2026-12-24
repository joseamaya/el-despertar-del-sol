# F15 · Revisión del arte antes de la versión 0.5

**Fecha:** 2026-12-24 · 26 capturas por nivel en los ocho niveles, antes y después.

| Fallo | Dónde se veía | Arreglo |
| --- | --- | --- |
| Matas flotando sobre el valle | Extremo bajo de seis niveles | `SectorVegetation` descarta lo que cae fuera del sector |
| Rayas negras en los laterales de las casas | Disputa y centro | Una capa de adobe sobre las juntas (`tools/blender/house.py`) |
| Muesca en V en el horizonte | Al mirar cuesta abajo | `BackdropBuilder` baja al valle también a los lados |
| Camino con el final cortado en recto | Todos | Final redondeado, solo en los extremos libres |
| Pirca del linde hueca por los extremos | Bordes de los niveles | Dos caras que miraban hacia adentro |

## Medidas de la build exportada (Linux, equipo de referencia, 3D a 0,833)

| Nivel | FPS | 1 % más lento |
| --- | --- | --- |
| Prólogo | 149 | 110 |
| Carmenca | 108 | 63 |
| Centro | 115 | 78 |
| Provisiones | 134 | 89 |
| Presos | 145 | 91 |
| Disputa | 167 | 117 |
| Combate | 158 | 96 |
| Susurpuquio | 170 | 124 |

Pasadas de 6 a 8 s caminando en círculo desde el inicio, sin combate.

## No verificado
- El `.exe` no se ha ejecutado en Windows.
- Nadie ha jugado el capítulo entero con esta build.
- El prólogo y el Carmenca conservan las laderas rectas: la tarea 7 cubrió solo las misiones.

La versión `0.5-paisaje` sale sin los sonidos por lugar, por decisión del desarrollador.
