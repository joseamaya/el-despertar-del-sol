# F11 · Susurpuquio y cierre — backlog

**Estado:** aprobado por el desarrollador el 2026-12-01, con las cuatro recomendaciones.

- **Criterio de salida (GDD §15, `docs/capitulo-1.md` §8):** el Capítulo I se juega de
  principio a fin en build exportada, Windows y Linux, con su duración medida. Ya no pide
  90–100 min (`DECISIONS/0019`, 2026-12-05).
- **Estimación:** 2 semanas (2026-12-01 – 2026-12-12). Si se pasa de 3, se recorta alcance.

**Base:**
- **`docs/capitulo-1.md`:** estructura B (§3), sistemas (§6.2, «Noche y Susurpuquio»), arte
  y audio (§7.1, §7.3 y §7.4) y plan (§8).
- **GDD §9:** el cierre del capítulo es la visión de Susurpuquio, «contemplativa y jugable».
  GDD §8.4: huacas con ofrenda, visión, mejora pequeña y entrada del códice.
- **El registro:** «Visión de Susurpuquio» (cristal en la fuente, figura de luz **ambigua**:
  ni Sol ni Viracocha) y «Vicaquirao le dice a Cusi que vaya de noche a la fuente» (F9).
- **La nota de F10,** sección «Pasa a F11».

**Lo que hay hoy:**
- **El capítulo** ya define la misión `susurpuquio`, que se abre tras el combate visible.
  Su nivel no existe en el catálogo.
- **Una sola huaca,** la de Carmenca (`HuacaRite`). El GDD pide 2–3 en el capítulo.
- **El códice** tiene la entrada de esa huaca y poco más.
- **Música provisional:** *Peru Style 3*, con arpa y bajo, anacrónicos en 1438. No hay
  ambientes propios del centro, de la noche ni de la quebrada.
- **Sin noche:** todos los niveles son de día. Nada de luces dinámicas en el renderer Mobile
  todavía.
- **La duración del capítulo no se ha medido** jugando de principio a fin (ver la medición
  previa del bot en la tarea 10).

**Alcance:** cuatro bloques.
- **Susurpuquio:** la noche, la fuente, el cristal y la figura de luz, y el final del
  capítulo.
- **Huacas y códice nuevos.**
- **Música y ambientes CC0.**
- **Cierre del capítulo:** el ritmo (medido; los 90–100 min ya no son requisito, `0019`), deudas de F10 y la build final en Windows y
  Linux.

**Fuera del alcance:**
- la prueba con jugadores del capítulo (F13, tras el arte objetivo de F12: `0020`);
- el Capítulo II y sus enemigos (honderos, escuderos);
- voces;
- cambiar la `0.2-slice` publicada.

| # | Tarea | Estado |
| --- | --- | --- |
| 1 | **Diseño de Susurpuquio y del final:** la zona (fuente o manantial, a qué distancia del Cusco), el guion de pasos (Vicaquirao lo manda, Cusi va de noche, el cristal cae, la figura habla, el final), cuánto se controla a Cusi y qué texto dice la figura, siempre ambiguo. Qué pasa al terminar: «Fin del Capítulo I», créditos y vuelta al título. Las huacas nuevas (cuántas y dónde) y las entradas nuevas del códice. Textos con `canon-check`. Un documento corto con planos, para que decidas | Hecha: `F11-diseno-susurpuquio.md`. Fuente bajo una peña, de noche; Cusi va solo, reza, cae el cristal y una silueta de luz dice tres frases (Molina, Betanzos y Sarmiento) sin decir quién es; coge el cristal, rótulos y créditos; «Continuar» lleva al centro. Huaca nueva: la piedra de la guerra. Seis entradas del códice. Registro: corregida «Visión de Susurpuquio» y cinco entradas nuevas |
| 2 | **La noche en el renderer Mobile:** prueba técnica antes de construir la zona. Luz de luna, cielo nocturno, niebla de distancia (sin volumétrica), materiales emisivos y, como mucho, una o dos luces locales. Capturas para que decidas el aspecto y medición en la GPU de referencia | Hecha: tres paletas de noche; el desarrollador eligió la **clara**. La noche va a 140–151 FPS; el glow es gratis; una luz local cuesta unos 15–20 FPS. `docs/rendimiento/2026-12-noche-f11.md` |
| 3 | **Susurpuquio:** **3a, la zona:** el layout con la fuente, el agua (shader sencillo compatible con Mobile) y la noche de la tarea 2; medir. **3b, la escena:** el guion de la tarea 1 en el director; el cristal y la figura de luz (maniquí con material emisivo, sin rasgos); el final del capítulo. Pruebas de integración | **3a hecha:** `F11-susurpuquio-zona.md`. Sendero de ~150 m (~1 min, decidido), la fuente bajo la peña con agua (shader para Mobile), las luces del Cusco y los fuegos en el fondo propio, sin humo. 0,34 M primitivas, ~160 FPS (~120 con la luz de la visión). **3b:** PR 1, la visión (`F11-susurpuquio-vision.md`): rezar, el cristal, la figura de luz y sus tres frases, coger el cristal y mirar los fuegos. PR 2, el final (`F11-final-capitulo.md`): rótulos de cine, «Fin del Capítulo I», créditos, vuelta al título y «Continuar» al centro. **3b hecha** |
| 3c | **El hilo de la historia** (`F11-hilo-narrativo.md`, aprobado): la introducción del prólogo como cine (P0, **hecha en la 3b**) y los puentes P1–P6. Vicaquirao al acabar el prólogo, el rótulo de Carmenca en el capítulo, el campamento chanca y Apo Mayta al llegar al centro, el título de cada misión al empezar, Vicaquirao según las misiones hechas y Apo Mayta tras el combate. Con las dos entradas nuevas del registro y pruebas | **Hecha** (2026-12-05): el camino del prólogo con frases, P1–P6 y el rótulo de los actos; además, la familia de Carmenca baja por el camino de Cusi (`F11-hilo-narrativo.md` §6) |
| 3d | **Un lugar para cada misión** (`F11-identidad-lugares.md`, aprobado el 2026-12-04 con los maizales): la misión A repetía Carmenca y todas compartían luz, fondo y forma. Luz y lugar propios por misión, A en el valle con maizales y sin terrazas, y el rótulo del lugar bajo el título. Se paga con las tareas 6 y 7 | Hecha, salvo los FPS en reposo (§7) |
| 4 | **Huacas nuevas:** las de la tarea 1, con su ofrenda, visión breve, mejora pequeña y entrada del códice (`HuacaRite`, solo contenido). Pruebas | **Hecha** (2026-12-05): la piedra de la guerra en la plaza del centro, con ofrenda, visión de lanceros y entrada del códice (`F11-huaca-y-codice.md`) |
| 5 | **Códice nuevo:** las entradas de la tarea 1 (Quilescachi, los curacas, Conchacalla, Susurpuquio…), con `canon-check` | **Hecha** (2026-12-05): seis entradas nuevas, siete en total, cada una al hacer algo; `canon-check` con un error corregido (`F11-huaca-y-codice.md`) |
| 6 | **Música y ambientes:** buscar piezas CC0 con instrumentos prehispánicos (quena, antara, tinya, wankar) para el centro, el combate, la tensión y Susurpuquio, y ambientes CC0 (murmullo del Cusco, noche, quebrada). Te las presento para que elijas; se registran en `ASSET_SOURCES.md`. Si no aparecen, decides tú (ver «Decisiones») | **Recortada** (2026-12-04) por la 3d, salvo lo que ya esté hecho: se queda la música provisional |
| 7 | **Efectos nuevos:** estocada de lanza, cristal en el agua, la figura de luz y el aviso de resistencia (deuda de F6), CC0 | **Recortada** (2026-12-04) por la 3d: se quedan los efectos de hoy |
| 8 | **El tirón al crear guerreros** (deuda 2 de F10): unos 32 ms al empezar el combate visible y 20–30 ms en otros. Investigar y, si compensa, crear los guerreros antes (en la carga o en un frame tranquilo). Repetir de paso en reposo las mediciones de A, B y el combate (deuda 6) | **Hecha** (2026-12-05): la ropa se construye una vez por aspecto y el primer guerrero se crea al cargar; el tirón del primer combate baja de 33–40 ms a 26–30 ms. Las misiones en reposo, a 141–159 FPS (`rendimiento/2026-12-tiron-f11.md`) |
| 9 | **Deudas pequeñas de F10:** las llamas del corral de la misión C (deuda 4) y el rodeo de los caminantes junto a paredes (deuda 5) | **Hecha** (2026-12-05): tres llamas de decorado en el corral (no se sueltan); el rodeo mira si hay pared o escalón en cada lado y, si los dos están cerrados, el caminante espera |
| 10 | **Ritmo del capítulo:** medir cuánto dura de principio a fin (tu partida y la del bot) y comprobar la regla de `capitulo-1.md` §5: ninguna parte pasa de 20 min sin combate. Proponer ajustes si no llega a 90 min o si se pasa | **Medido** (2026-12-05): ~22–23 min de bot, unos 28–40 min para una persona; la regla de §5 se cumple. **El criterio de 90–100 min no se cumplía:** el desarrollador lo ajustó (`DECISIONS/0019`; `rendimiento/2026-12-ritmo-f11.md`) |
| 11 | **Build final y Windows:** exportar Linux y Windows con todo el capítulo; arrancar el de Windows en una máquina Windows (o con Wine si no hay). Mirar el mando en el capítulo entero | **En curso:** Linux y Windows exportan; la de Linux arranca hasta el título sin errores (2026-12-05). El desarrollador jugó la de Windows (2026-12-06). El mando, revisado por código: el foco del título y la ayuda de las elecciones, arreglados (#160). La `0.6-cusco` funciona en Windows (2026-12-26). **Falta** el mando físico en el capítulo entero, que también cubre la vista previa `0.3-capitulo-1` (`0021`) |
| 12 | **Prueba del desarrollador:** el capítulo de principio a fin en build exportada, cronometrado | **En parte** (2026-12-26): el desarrollador jugó la `0.6-cusco` entera en Windows, con detalles menores. **Falta** la duración: no la cronometró |
| 13 | **Prueba de la `0.2-slice` en paralelo** (`0016`, deuda 1 de F10): falta el enlace de la encuesta y la difusión | Pendiente |
| 13b | **Vista previa del capítulo** (`0021`, 2026-12-06): quienes jugaron la 0.2 piden el capítulo entero. Versión `0.3-capitulo-1` y guía (`F11-guia-capitulo.md`); sus tiempos y fallos sirven para las tareas 11 y 12 | En curso: falta publicar la pre-release y repartirla |
| 14 | **Cierre de F11** con `phase-gate` | **Preparado** (2026-12-26): `F11-susurpuquio-y-cierre.md`. La fase sigue abierta: falta la duración medida |

## Orden propuesto

- **Semana 1:** 1 → 2 → 3a → 3b → 3c. Sin el diseño (1) no se construye la zona, y sin la prueba
  de la noche (2) no se sabe qué cabe en la GPU.
- **Semana 2:** 4 → 5 → 6 → 7 → 8, y 9 en un hueco. Después 10 → 11 → 12 → 14.
- **13** en paralelo todo el tiempo.

## Decisiones que se te piden

Tomadas con el backlog (2026-12-01), las cuatro según la recomendación:

1. **El quipucamayoc narrador** (`capitulo-1.md` §5): su nombre está por decidir y el canon
   que lo apoyaría (Guamán Poma, la edición de 2010 de Betanzos) sigue pendiente.
   **Recomiendo dejarlo fuera del Capítulo I:** las jornadas ya se entienden sin él, y
   meterlo pide un personaje, textos y canon nuevos en una fase de 2 semanas.
2. **Cuántas huacas nuevas.** El GDD pide 2–3 en el capítulo y hay 1. **Recomiendo una
   más** (total 2), en una de las misiones o en el camino a Susurpuquio; dónde, en la
   tarea 1.
3. **Si no aparece música CC0 adecuada:** mantener *Peru Style 3* como provisional hasta F12,
   quitar la música y dejar solo ambientes, o encargarla (con precio). **Recomiendo**
   decidirlo cuando veas lo que encuentre la tarea 6.
4. **La tercera misión después del combate visible** (deuda 3 de F10) deja a su ayllu en
   Simpatizante. **Recomiendo dejarlo así:** el combate premia a quien ya estaba contigo.

Por el camino:

- **Tarea 1:** el diseño de Susurpuquio, el texto de la figura y el final.
- **Tarea 2:** el aspecto de la noche.
- **Tarea 6:** qué música y qué ambientes.
- **Tarea 12:** si se cumple el criterio.

## Qué se recorta primero

Si F11 se pasa de 3 semanas, en este orden (`capitulo-1.md` §8.2 y lo de esta fase):

1. **Los efectos nuevos** (tarea 7): se quedan los de hoy.
2. **La música nueva:** se queda la provisional.
3. **Susurpuquio interactivo:** la visión pasa a ser una escena breve sin control.
4. **La huaca nueva:** el capítulo se queda con la de Carmenca.

**No se recortan:** Susurpuquio como final del capítulo, la build en Windows y Linux, la
medición de la duración y de cada zona, y la prueba del desarrollador.
