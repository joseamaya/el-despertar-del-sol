# F15 · Paisaje y ambiente — nota de cierre

**Fechas:** 2026-12-23 – 2026-12-24 · **Estado:** pendiente de confirmación del desarrollador

## Criterio de salida (GDD §15, `DECISIONS/0026`)

«Los niveles del Capítulo I con viento, suelo, cielo, plantas, aire, laderas, luz y sonido propios, en
build exportada a 60 FPS en el equipo de referencia.»

| Parte | Evidencia | Estado |
| --- | --- | --- |
| Viento, suelo, cielo, plantas y aire | La muestra (#205), que aprobaste para extender, y los demás niveles (#206) | Hecho |
| Laderas | Las misiones (#207) y el Carmenca, sin cortes rectos; el prólogo, rodeado de casas (`F15-prologo-en-el-cusco.md`). Los costados de Susurpuquio las conservan rectas | Hecho en parte: tú decides si basta |
| Luz | Carmenca (F12), centro (F13) y los otros seis, elegidas por ti (#211) | Hecho |
| Sonido | Viento, agua, fuego y aves por lugar (#208). El pueblo no tiene murmullo de gente: no se halló grabación libre | Hecho, sin tu oído |
| A 60 FPS en el equipo de referencia | Ver «Rendimiento» | Cumplido de media: entre 67 y 107 FPS. En los peores momentos, el Carmenca, su paso y la pelea de Combate bajan de 60 |
| En build exportada | Linux y Windows; la de Linux arranca | Sin una partida tuya apuntada |

**Duración:** dos días de calendario, frente a la semana estimada. No hubo que recortar nada.

## Qué se hizo

| Tarea | PR | Resultado |
| --- | --- | --- |
| 1 a 5 · La muestra en la quebrada | #205 | Viento, suelo, nubes, ichu y arbusto nuevos, polvo y briznas |
| 6 · Los demás niveles | #206 | Con el maíz y la llama nuevos |
| 7 · Laderas de las misiones | #207 | Laderas naturales y extremos cerrados |
| 8 · Luz de cada nivel | #211 | Seis luces elegidas entre doce; cumbrera de las casas cerrada |
| 9 · Sonidos por lugar | #208 | Siete sonidos libres, con las aves en el registro histórico |
| Revisión del arte | #209 | Casas, linderos y fondo sin huecos; versión `0.5-paisaje` |
| Lanceros del juego exportado | #212 | Vuelven a hacer daño y a avisar; el fallo salió al medir |
| El fondo lejano | `F15-fondo-lejano.md` | Lomas onduladas, chacras irregulares y apus distintos |
| 10 · Medir y cerrar | #213 | Esta nota |

## Verificación

El 2026-12-24, con la luz (#211) y los lanceros (#212) juntos, que aún no estaban en `main`:

- **Pruebas: 826 de 826.** Después solo cambió una línea de una herramienta de medida.
- **Lint y formato:** sin problemas en los archivos versionados.
- **Builds:** Linux y Windows, sin errores. La de Linux arranca en headless sin
  errores. La de Windows no se ha ejecutado.
- **Las 27 escenas** son idénticas en el proyecto y en la build de Linux.
- **CI:** en verde en `main` (`6062047`) y en #211.

## Rendimiento

Build de Linux, 3D al 83 %, equipo de referencia. Detalle en `../rendimiento/2026-12-cierre-f15.md`.

| Escena | FPS medios | 1 % más lento | F14, el mismo día |
| --- | --- | --- | --- |
| **Centro,** peor caso del Apoyo | 86 · 88 · 87 | 66 · 66 · 67 | 89 · 89 · 88 |
| **Carmenca,** el camino entero | 67 | 54 | 73 |
| **Paso de Carmenca,** combate | 68 · 71 | 46 · 51 | 78 |
| **Los otros seis niveles** | 87–107 | 62–72 | — |

- **El equipo iba hoy más lento que en el cierre de F14:** la misma build de F14 pasó de 117 a 73 FPS en el
  Carmenca. Había una pestaña de Chrome dibujando sin parar en la misma GPU; es la causa probable, no
  confirmada. Por eso se compara solo con lo medido el mismo día.
- **Lo que cuesta F15:** casi nada en el centro, y entre un 8 y un 13 % en el Carmenca.
- **Presupuesto:** cumplido, pero **el centro ya está casi en el límite:** 1,17 de 1,2 millones de
  primitivas. No admite más arte sin quitar algo.

## Decisiones de la fase

- **Tuyas:** extender la muestra, las laderas, los siete sonidos, las aves en el registro histórico, la
  versión `0.5-paisaje` solo con el arte y las seis luces.
- **En `docs/DECISIONS/`:** `0026`, que abrió la fase.
- **Skills:** ninguna nueva. **Recursos de terceros:** los sonidos, en `docs/ASSET_SOURCES.md`.

## Lo aprendido

- **La luz descubre fallos de las piezas:** un sol bajo sacó a la vista una rendija en la cumbrera de las
  casas que nadie había notado.
- **Revisar el arte terminado antes de publicarlo valió la pena:** salieron huecos en casas, linderos y
  fondo que las pruebas no cubrían. Ahora hay pruebas de caras.
- **Las versiones para elegir tienen que diferenciarse:** las dos primeras noches de Susurpuquio eran casi
  iguales y hubo que rehacerlas.
- **Hay que probar la build, no solo el editor.** Los lanceros exportados no hacían daño desde la `0.3`, y ni
  las pruebas ni el editor podían verlo. Ahora hay una prueba para esa causa.
- **Una medida suelta no vale:** con otros programas en marcha hubo pasadas a 0 FPS que al repetir dieron
  más de 130.

## No verificado

- **Una pelea jugada contra lanceros** en la build. El capítulo será más difícil que en las versiones
  publicadas, y el ajuste del combate no se ha revisado con ese cambio.
- **Tu partida** con la luz y los sonidos nuevos: las peleas, sobre todo la de Combate, más oscura; la
  visión; y la mezcla de los sonidos con la música, los pasos y los golpes.
- **El ejecutable de Windows:** exportado, sin ejecutar.
- **Los FPS del ejecutable de lanzamiento,** que no corre los scripts de medida: se usan sus datos con el
  motor del editor.
- **La causa de las pasadas a 0 FPS** de la tarea 8.
- **Si los enemigos aprovechan** los entrantes nuevos al pie de las laderas.

## Pasa a F16

- **F11 sigue abierta** (`0022`): falta la partida entera en Windows, cronometrada.
- **La `0.5-paisaje` publicada tiene los lanceros sin daño,** y no lleva los sonidos ni las luces nuevas.
  Conviene una versión nueva antes de la prueba de la demo. El video promocional muestra la
  `0.4`.
- **La `0.6-cusco` la reemplaza:** lleva el prólogo nuevo, el escenario y los personajes con relieve, el
  enlace con Carmenca, las seis luces, los sonidos por lugar y los lanceros corregidos.
- **Laderas rectas** en los costados de Susurpuquio.
- **Sin sonido:** el murmullo del pueblo y las llamas.
- **Detalles del ambiente:** la sombra de las nubes no oscurece a los personajes ni las casas, y solo Cusi
  levanta polvo.
- **De F14, sin cambios:** la peña que Cusi atraviesa, los roces de la ropa, las orejeras de Vicaquirao, los
  objetos domésticos del registro y la zona de golpe del champi y de la porra.
- **Scripts de más de ~300 líneas:** `sector_builder.gd` (337), `sector_crowd.gd` (337),
  `backdrop_builder.gd` (333), `kit_buildings.gd` (329), `hud.gd` (326), `sector_layout.gd` (321) y
  `arena_controller.gd` (320).
