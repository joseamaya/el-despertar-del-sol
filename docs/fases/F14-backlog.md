# F14 · Gente y kit — backlog

**Estado:** aprobado por el desarrollador (2026-12-22).

- **Criterio de salida (GDD §15, `DECISIONS/0024`):** los seis aspectos de gente que faltan y el
  kit de Blender en el prólogo, las cuatro misiones y Susurpuquio, con la luz de hoy, en build
  exportada a 60 FPS en el equipo de referencia.
- **Estimación:** 1 semana; de 2 a 3 horas de reloj del agente (`F13-estimacion.md`, §5), más tus
  revisiones y una partida. Si se pasa un 50 %, se recorta (ver «Qué se recorta primero»).

**Base:**
- **La guía de estilo** (`F12-guia-estilo.md`), la tubería (`F12-tuberia-blender.md`) y el reparto
  (`0020`): no cambian. El agente modela por script; tú decides.
- **Lo que deja F13** (`F13-zonas-clave.md`, «Pasa a F14»).

**Lo que hay hoy:**

| Aspecto | Lleva hoy (piezas del maniquí) | Dónde sale |
| --- | --- | --- |
| Comunero | Unku y manta | Carmenca, centro, disputa; los presos y los aliados del combate |
| Comunero armado | Unku, manta, banda y maza | Centro y combate, según el Apoyo |
| Guerrero leal | Unku, banda, llauto y escudo | Prólogo, Carmenca, centro |
| Anciano | Unku, manta y pelo | Todos los niveles con gente |
| Refugiado | Unku y q'epi atado | Prólogo, Carmenca, centro, disputa |
| Refugiada | Anacu, chumpi, lliclla, q'epi y pelo | Prólogo, Carmenca, centro, provisiones, disputa |

- **El nivel que más lo nota es el centro** con el Apoyo ganado: es donde más gente se junta.
  Hoy, 211 draw calls y 0,84 M primitivas.
- **El kit ya monta sin errores en los seis niveles** (`F13-estimacion.md`), con menos triángulos
  que el de código. Sus FPS están sin medir.
- **El canon de esta ropa es corto:** una fila del registro para la familia que huye y los leales,
  con «formas y colores provisionales» y sin fuente citada. El comunero y el anciano no tienen fila
  propia.

**Fuera del alcance (`0024`):** la luz nueva de cada nivel y las piezas que siguen en código
(canal, corral, poza, huaca, maíz, ichu, arbusto y llama). Tampoco `mision_esbozo`, que es un nivel
de prueba; comparte la distribución del prólogo, así que recibirá el kit con él.

## Tareas

| # | Tarea | Estado |
| --- | --- | --- |
| **Antes de modelar** | | |
| 1 | **El canon de la ropa de la gente,** con `canon-check` y fuentes leídas: la ropa de mujer (anacu, lliclla, chumpi, tupu, pelo), y lo que falta de la de hombre (comunero, anciano, leal, q'epi). Propuesta de filas para el registro y de lo que queda como licencia. **Decides tú** | Hecha: aprobado el 2026-12-22, con la lliclla a media pierna y la manta de Apo Mayta al hombro izquierdo (`F14-canon-gente.md`) |
| **La gente** | | |
| 2 | **El comunero,** base de los cinco hombres: unku, manta, cabeza y pelo, con dos versiones de color en capturas. **Se revisa antes de seguir** | Hecho, con los colores B, elegidos el 2026-12-22 (`F14-comunero.md`) |
| 3 | **Los otros cuatro hombres:** comunero armado, guerrero leal, anciano y refugiado, como variantes del comunero. El armado y el leal usan el champi y el escudo de F13 si el canon de la tarea 1 no dice otra cosa | Hecho, pendiente de tu revisión (`F14-hombres.md`) |
| 4 | **La refugiada:** ropa de mujer completa, con la cabeza y el pelo nuevos, y la silueta sobre el maniquí de hoy. Dos versiones en capturas. **Eliges tú** | Hecha, con los colores B, elegidos el 2026-12-22 (`F14-refugiada.md`) |
| 5 | **Medir el centro** en el peor caso del Apoyo con la gente nueva, frente a lo de F13. Si pasa del presupuesto (≤ 350 draw calls, ≤ 1,2 M primitivas) o baja de 60 FPS, niveles de detalle para la ropa | Hecha: 122–132 FPS, 219 draw calls y 0,90 M primitivas; no hacen falta niveles de detalle (`../rendimiento/2026-12-gente-f14.md`) |
| **El kit** | | |
| 6 | **Encender el kit en el prólogo y Susurpuquio,** con capturas antes y después. En el prólogo, arreglar el cerro que flota sobre el horizonte, ya que se toca el nivel | Hecho, pendiente de tu revisión (`F14-kit-prologo-susurpuquio.md`) |
| 7 | **Encender el kit en las cuatro misiones** (provisiones, presos, disputa y combate), con capturas antes y después | Hecho, pendiente de tu revisión (`F14-kit-misiones.md`) |
| 8 | **Medir los seis niveles** al 83 %, y comprobar que nada estorba: colisiones, caminos y puntos de cada misión, con las pruebas que ya hay | Hecha: los seis muy por encima de 60 FPS de media y los choques, idénticos (`../rendimiento/2026-12-kit-f14.md`) |
| **Cierre** | | |
| 9 | **Cierre de F14** con `phase-gate`: build exportada y tu partida por los seis niveles | Hecha: cerrada por el desarrollador el 2026-12-24 (`F14-gente-y-kit.md`) |

## Orden

- **Primero la 1:** sin el canon decidido no se modela a nadie.
- **La 2 antes que la 3:** cada cambio en el comunero se repite en sus cuatro variantes.
- **El kit (6 y 7) no depende de la gente:** puede adelantarse mientras decides el canon o revisas al
  comunero.
- **Una partida a mitad de fase,** después de la 5. En F13 se juntaron cinco PR antes de la primera,
  y corregir tarde sale más caro.
- **Tus horas de revisión:** en la nota de cada tarea. En F12 y F13 no quedó ninguna.

## Decisiones que se te piden

1. **Aprobar este backlog.**
2. **En la tarea 1:** el canon de la ropa y las filas del registro.
3. **En la tarea 2:** el comunero, antes de sus variantes.
4. **En la tarea 4:** la refugiada.

## Qué se recorta primero

1. **El cerro del prólogo** (tarea 6): se queda como está.
2. **El comunero armado:** el mismo comunero, con el champi en la mano y sin ropa propia.
3. **El refugiado:** el comunero con el q'epi a la espalda.

**No se recortan:** la refugiada, el kit en los seis niveles, la medida de los FPS y tu partida.

## Riesgos

- **La ropa de mujer es lo más incierto.** No hay ninguna pieza parecida hecha, y el maniquí es
  de cuerpo masculino. La falda larga puede deformarse mal al andar.
- **Las fuentes pueden no bastar.** Si no describen algo, se propone como licencia; no se inventa.
- **Mucha gente a la vez** en el centro. Por eso se mide en la tarea 5, antes de seguir.
- **La luz de cada nivel se eligió con el kit de código.** Si alguno queda mal con el nuevo, te lo
  enseño; cambiarla está fuera del alcance.

## Fuera de esta fase, sin decidir

- Las puntas de los hombros de Cusi y Vicaquirao, las orejeras de Vicaquirao, la fila de los objetos
  domésticos en el registro y `hud.gd` (326 líneas). Si quieres alguna aquí, dímelo al aprobar.
