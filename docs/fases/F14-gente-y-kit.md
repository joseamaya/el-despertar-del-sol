# F14 · Gente y kit — nota de cierre

**Fechas:** 2026-12-22 – 2026-12-23 · **Estado:** cerrada

El desarrollador la dio por cerrada el 2026-12-24: «Sí, ciérrala». No hay apuntada una partida suya
por los seis niveles; queda en «No verificado».

## Criterio de salida (GDD §15, `DECISIONS/0024`)

«Los seis aspectos de gente que faltan y el kit de Blender en el prólogo, las cuatro misiones y
Susurpuquio, con la luz de hoy, en build exportada a 60 FPS en el equipo de referencia.»

| Parte | Evidencia | Estado |
| --- | --- | --- |
| Los seis aspectos de gente | Comunero (#194), armado, leal, anciano y refugiado (#195), refugiada (#196) | Hecho |
| El kit en los seis niveles | Prólogo y Susurpuquio (#197), las cuatro misiones (#198). Una prueba lo exige en los ocho | Hecho |
| Con la luz de hoy | No se ha tocado ninguna paleta | Hecho |
| A 60 FPS en el equipo de referencia | Entre 152 y 188 FPS de media en la mejor pasada de cada nivel; 87 en la peor de todas (ver «Rendimiento») | Cumplido |
| En build exportada | Exportadas Linux y Windows; la de Linux arranca | Cerrada por el desarrollador; sin partida apuntada |

**Duración:** dos días, frente a la semana estimada. No hubo que recortar nada.

## Qué se hizo

| Tarea | PR | Resultado |
| --- | --- | --- |
| Backlog | #192 | `F14-backlog.md` |
| 1 · El canon de la ropa | #193 | Aprobado; ocho filas en el registro histórico |
| 2 · El comunero | #194 | Versión B, lana clara |
| 3 · Los otros cuatro hombres | #195 | Como variantes del comunero |
| 4 · La refugiada | #196 | Versión B, anacu claro; la falda sigue a las piernas |
| 5 · Medir el centro | #196 | Sin cambios de FPS; no hacen falta niveles de detalle |
| 6 · El kit en el prólogo y Susurpuquio | #197 | Los cerros y los fuegos chancas ya no flotan |
| 7 · El kit en las cuatro misiones | #198 | Con el interior de las casas oscuro, para que se lean las puertas |
| 8 · Medir los seis niveles | #199 | Muy por encima de 60 FPS de media; choques idénticos |
| 9 · Cierre | este PR | Esta nota |

#195, #196 y #198 se mezclaron en ramas intermedias; su contenido llegó a `main` con #197 y #199.

## Verificación

En una copia limpia de `main` (`1f7c299`, con todo F14), el 2026-12-23:

- **Pruebas: 784 de 784.**
- **Lint y formato:** sin problemas en los 360 archivos versionados.
- **Importación y builds:** sin errores. Linux (78 MB) y Windows (112 MB). La de Linux arranca en
  headless sin errores. La de Windows no se ha ejecutado.
- **CI de `main`:** en verde en ese mismo commit.

## Rendimiento

La build de cierre de Linux, al 83 %, con los datos exportados y el motor del editor:

| Escena | FPS medios | 1 % más lento | Draw calls máx. | Primitivas máx. | Media en F13 |
| --- | --- | --- | --- | --- | --- |
| **Centro,** peor caso del Apoyo | 131 · 131 · 133 | 64 · 69 · 85 | 219 | 0,90 M | 125–128 |
| **Paso de Carmenca,** combate | 127 · 131 | 71 · 67 | 186 | 0,76 M | 131 |
| **Carmenca,** el camino entero | 117 | 77 | 119 | 0,72 M | 112 |

- **Los seis niveles** se midieron en la tarea 8 (`../rendimiento/2026-12-kit-f14.md`): entre 152
  y 188 FPS de media en la mejor pasada de cada uno, 87 en la peor (presos), y hasta un 35 % menos de
  primitivas que con el arte anterior.
- **Presos,** repetido con esta build: 150 FPS de media, con el 1 % más lento en 39. Había hasta 30
  procesos de otro proyecto a la vez. En la tarea 8 llegó a 166 y 117.
- **Presupuesto** (≤ 350 draw calls y ≤ 1,2 M primitivas): cumplido en todas.
- **El equipo no estaba libre:** en todas estas pasadas coincidió algún proceso de otros proyectos.

## Decisiones de la fase

- **Tuyas:** el canon de la ropa, los colores del comunero y de la refugiada, la peña del manantial
  redonda y el interior oscuro de las casas.
- **Ninguna nueva en `docs/DECISIONS/`:** las de arte están en la nota de cada tarea.
- **Skills:** ninguna nueva. **Recursos de terceros:** ninguno nuevo; la ropa es propia y está en
  `docs/ASSET_SOURCES.md`.

## Lo aprendido

- **Los PR encadenados se quedan a medias.** Tres no llegaron a `main` al mezclarlos. Desde ahora, cada
  PR sale de `main` y apunta a `main`.
- **Una pieza nueva puede tapar algo que se contaba con ella:** al poner suelo bajo los cerros de
  Susurpuquio desaparecieron los fuegos chancas. Ahora una prueba exige que se vean.
- **El kit se eligió a la luz del sol.** Las puertas no se leían en sombra hasta verlas en la disputa:
  cada pieza hay que mirarla también a contraluz.
- **Medir con otros proyectos en marcha engaña:** presos dio 87 y 166 FPS con la misma build. Hay que
  repetir y anotar qué más estaba corriendo.

## No verificado

- **Tu partida** por los seis niveles, y la de mitad de fase, de la que no hay nada apuntado.
- **El ejecutable de Windows:** exportado, sin ejecutar.
- **Los FPS del ejecutable de lanzamiento,** que no corre los scripts de medida.
- **Las peleas de las misiones,** salvo la segunda del combate (167 FPS).
- **Tus horas de revisión:** no hay ninguna apuntada.

## Pasa a F15

- **F11 sigue abierta** (`0022`): falta la partida entera en Windows, cronometrada.
- **La versión** al terminar F14 era `0.4-arte-objetivo`. El 2026-12-24 salió la `0.5-paisaje`, ya con F15.
- **Las peñas:** Cusi atraviesa la piedra adosada a un lado, que sobresale del choque. Ya pasaba.
- **La ropa:** sentada y de espaldas, a la refugiada le asoma un poco de anacu por la lliclla;
  arrodillada, un pie por delante de la falda. A Cusi, a Vicaquirao y al chanca el muslo les atraviesa
  el unku al andar, y las puntas de los hombros de los dos primeros siguen igual.
- **Sin decidir desde F13:** las orejeras de Vicaquirao, la fila de los objetos domésticos del
  registro y la zona de golpe del champi y de la porra, mayor que su cabeza.
- **Scripts de más de ~300 líneas:** `sector_crowd.gd` (337), `backdrop_builder.gd` (331),
  `kit_buildings.gd` (329) y `hud.gd` (326).
- **Fuera por `0024`:** la luz nueva de cada nivel y las piezas que siguen en código (canal, corral,
  poza, huaca, maíz, ichu, arbusto y llama).
