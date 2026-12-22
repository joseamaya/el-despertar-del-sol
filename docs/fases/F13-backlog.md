# F13 · Arte de las zonas clave — backlog

**Estado:** aprobado por el desarrollador (2026-12-21); fase cerrada el 2026-12-22.

- **Criterio de salida (GDD §15, `DECISIONS/0023`):** el centro del Cusco con el kit de
  Blender y su luz, Apo Mayta y los tres curacas, y las armas, con el arte final, en build
  exportada a 60 FPS en el equipo de referencia; y la estimación del resto del capítulo
  revisada con esas horas.
- **Estimación:** 1 semana, de 12 a 18 horas de agente (`F12-informe-coste.md`, §5). Si se
  pasa un 50 %, se recorta (ver «Qué se recorta primero»).

**Base:**
- **La guía de estilo** (`F12-guia-estilo.md`) y la tubería de Blender
  (`F12-tuberia-blender.md`): no cambian.
- **El reparto (`0020`):** el agente modela por script; tú diriges, revisas y apruebas.
- **Lo que deja F12** (`F12-arte-objetivo.md`, «Pasa a F13»).

**Lo que hay hoy en el centro,** contado en `centro_layout.tres` y en el kit:
- **Casas** de cuatro tipos: normales, grandes, cerradas y de piedra. La casa de Blender
  solo cubre la normal de 1,6 m (`F12-kit-escenario.md`).
- **Muros de kancha,** con sus jambas de entrada; dos canales; peñones; un adoratorio y la
  piedra de la guerra.
- **Objetos sueltos:** fogón, olla, fardo, cesto y asiento.
- **Casas lejanas** en las afueras.
- **Apo Mayta y los tres curacas,** con piezas del maniquí. Cada uno lleva un tocado
  distinto, ya registrado: turbante, tocado alto con placa de plata y llauto con plumas.
- **Su coste al cerrar F10:** 0,87 M primitivas y 230 draw calls en el peor caso del Apoyo,
  a 113 FPS. Es el nivel con más gente.

**Fuera del alcance:** las misiones, el prólogo, Susurpuquio, los comuneros, los
refugiados, la música y los efectos. Siguen como hoy (`0023`).

## Tareas

| # | Tarea | Estado |
| --- | --- | --- |
| **Antes de modelar** | | |
| 1 | **Las dos pruebas de resistencia** que fallan en la batería completa en local: buscar la causa y arreglarla, o dejar escrito por qué no se puede. Deuda de F12 | Hecha: una suite cambiaba el ajuste de resistencia compartido; 758 de 758 en local (PR #180) |
| 2 | **Medir el centro y Carmenca con la máquina libre,** como base para comparar: `scene_benchmark` al 83 %, tres pasadas. Te aviso antes: abre ventanas y pide que no haya otras sesiones en marcha | Hecha (`docs/rendimiento/2026-12-base-f13.md`): el centro da unos 80 FPS, frente a los 115 de F10, por la luz de Carmenca que heredó. Arreglado: paleta propia para el centro y el prólogo, y el sol que sube ya casi no cuesta |
| 3 | **El canon de las armas:** qué dicen las fuentes de la forma de la porra y la lanza chancas y de la maza de Cusi, con `canon-check`. Propuesta de lo que se registra y lo que queda como licencia. **Decides tú** | Hecha: aprobado el 2026-12-22, con el escudo redondo (`F13-canon-armas.md`) |
| **El centro** | | |
| 4 | **Las piezas que le faltan al kit:** las casas grande, cerrada y de piedra, la jamba de entrada, el canal y la casa lejana. Con capturas junto a las de hoy | Hechas, pendientes de tu revisión (`F13-kit-centro.md`) |
| 5 | **Los objetos sueltos y el adoratorio:** fogón, olla, fardo, cesto, asiento y el adoratorio. La piedra de la guerra, solo si la apruebas: sale en la visión | Hechos, pendientes de tu revisión; la piedra de la guerra nueva, aprobada el 2026-12-22 (`F13-objetos-centro.md`) |
| 6 | **Encender el kit en el centro** (`target_art`) y **su luz,** con dos o tres versiones en capturas, como en Carmenca. **Eliges tú.** Medido en el peor caso del Apoyo | Hecha: el kit encendido y medido, con la luz B · Lateral, elegida el 2026-12-22 (`F13-luz-centro.md`) |
| **Los nobles incas** | | |
| 7 | **Apo Mayta:** ropa y cabeza sobre el maniquí, con su tocado. Se revisa antes de seguir con los curacas | Hecho, con los colores B, elegidos el 2026-12-22; pendiente de tu prueba (`F13-apo-mayta.md`) |
| 8 | **Los tres curacas:** cada uno con su tocado ya registrado. Aquí se mide cuánto cuesta una variante | Hecho, sin coste medible en FPS; pendiente de tu revisión (`F13-curacas.md`) |
| 9 | **Niveles de detalle para la ropa,** si la tarea 6 o la 8 dejan el centro cerca del presupuesto (≤ 350 draw calls, ≤ 1,2 M primitivas) | No hace falta según la medida de la tarea 8 (223 llamadas y 0,85 M). Cerrada sin hacer, por decisión tuya (2026-12-22) |
| **Las armas** | | |
| 10 | **La porra y la lanza chancas** y **la maza y el escudo de Cusi,** en Blender, según lo que decidas en la tarea 3. Sin tocar las cajas de golpe ni los valores de combate | Hecho; las cajas de golpe no se han movido. Pendiente de tu prueba (`F13-armas.md`) |
| **Cierre** | | |
| 11 | **La estimación revisada** del resto del capítulo, con las horas de esta fase y las tuyas de revisión | Hecha: F13 llevó unas 3,5 h de reloj del agente. El resto, con la gente y el kit (`DECISIONS/0024`). Faltan tus horas (`F13-estimacion.md`) |
| 12 | **Cierre de F13** con `phase-gate`: build exportada y tu partida en el centro | Hecha el 2026-12-22 (`F13-zonas-clave.md`) |

## Orden

- **Primero 1, 2 y 3,** que no modelan nada: dejan las pruebas en verde, una base de
  medida y el canon de las armas decidido.
- **Después el centro** (4, 5 y 6) y **los nobles** (7 y 8). Sin tu visto bueno a Apo Mayta
  (7) no se empieza con los curacas.
- **Las armas** (10), cuando esté decidida la 3.
- **Tus horas de revisión:** apúntalas por tarea en la nota de cada una. En F12 no quedó
  ninguna y el informe de coste salió incompleto.

## Decisiones que se te piden

1. **Aprobar este backlog.**
2. **En la tarea 3:** el canon de las armas.
3. **En la tarea 5:** si la piedra de la guerra entra.
4. **En la tarea 6:** la luz del centro.
5. **En la tarea 7:** Apo Mayta, antes de los curacas.

## Qué se recorta primero

1. **La piedra de la guerra y el adoratorio** (tarea 5): se quedan como hoy.
2. **La maza y el escudo de Cusi** (tarea 10): solo las armas chancas.
3. **Las casas lejanas** (tarea 4): de lejos, las de código bastan.
4. **Un curaca:** los dos que el jugador ve antes.

**No se recortan:** Apo Mayta, el kit encendido en el centro con su luz, los 60 FPS en el
equipo de referencia y la estimación revisada.

## Riesgos

- **Los curacas no son variantes baratas.** El informe de coste contaba media hora por
  curaca; con un tocado propio cada uno, puede ser más. Es justo lo que mide la tarea 8.
- **El centro es el nivel más cargado.** La ropa nueva suma unos 2 draw calls por
  personaje y no tiene niveles de detalle. Por eso existe la tarea 9.
- **Medir pide la máquina libre** (`F12-arte-objetivo.md`, «Rendimiento»).
- **La versión de la build:** propongo no cambiarla hasta el cierre; el nombre lo decides
  tú entonces.
