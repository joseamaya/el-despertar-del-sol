# F13 · Arte de las zonas clave — nota de cierre

**Fechas:** 2026-12-21 – 2026-12-22 · **Estado:** cerrada

El desarrollador la dio por cumplida el 2026-12-22, tras la partida con la build exportada de
Linux: «va bien, cierra F13».

## Criterio de salida (GDD §15, `DECISIONS/0023`)

«El centro del Cusco con el kit de Blender y su luz, Apo Mayta y los tres curacas, y las armas,
con el arte final, en build exportada a 60 FPS; y la estimación del resto del capítulo revisada
con esas horas.»

| Parte | Evidencia | Estado |
| --- | --- | --- |
| El centro con el kit y su luz | Kit (#184, #185) y la luz B · Lateral (#186) | Hecho |
| Apo Mayta y los tres curacas | Ropa, cara y tocado de Blender (#187, #188) | Hecho |
| Las armas | Champi, porra, lanza y huallcanca (#189) | Hecho |
| En build exportada | **El desarrollador dio el visto bueno** a la de Linux el 2026-12-22 | Cumplido en Linux; Windows, sin ejecutar |
| A 60 FPS en el equipo de referencia | 125–128 FPS de media en el centro, con la máquina libre (ver «Rendimiento») | Cumplido |
| La estimación revisada | `F13-estimacion.md` (#190) | Hecha; faltan tus horas de revisión |

**Duración:** dos días, unas 3,5 horas de reloj del agente, frente a la semana y las 12–18 horas
estimadas. No hubo que recortar nada.

## Qué se hizo

| Tarea | PR | Resultado |
| --- | --- | --- |
| Backlog | #179 | `F13-backlog.md` |
| 1 · Las dos pruebas que fallaban en local | #180 | Una suite cambiaba un ajuste compartido; arreglado |
| 2 · La base de rendimiento | #182, #183 | El centro heredaba la luz de Carmenca y perdía un tercio de los FPS; arreglado, y el sol que sube ya casi no cuesta |
| 3 · El canon de las armas | #181 | Aprobado, con el escudo redondo |
| 4 · Las piezas del kit | #184 | Casas grande, cerrada y de piedra, jamba, orillas y casa lejana |
| 5 · Los objetos y el adoratorio | #185 | Con la piedra de la guerra nueva, aprobada |
| 6 · El kit encendido y su luz | #186 | La B, lateral, entre tres |
| 7 · Apo Mayta | #187 | Lana y granate, elegidos entre dos versiones |
| 8 · Los tres curacas | #188 | Turbante, tocado alto y llauto con plumas |
| 9 · Detalle por distancia en la ropa | — | Cerrada sin hacer: no hace falta con lo medido |
| 10 · Las armas | #189 | Según el canon, sin mover las cajas de golpe |
| 11 · La estimación revisada | #190 | El resto, gente y kit, en F14 (`0024`) |
| 12 · Cierre | este PR | Esta nota |

## Verificación

En la rama `docs/cierre-f13`, con todo F13 (hasta #190), el 2026-12-22:

- **Pruebas en local: 778 de 778.** Las dos que fallaban al cerrar F12 ya pasan.
- **Lint y formato:** sin problemas en los 360 archivos versionados.
- **Importación y builds:** desde una copia limpia, sin errores. Linux (78 MB) y Windows (112 MB).
  La de Linux arranca en headless sin errores. La de Windows no se ha ejecutado.
- **CI de `main`:** en marcha en el merge de #188 al escribir esta nota; el último resultado completo, el de #185, en verde. #189 pasa la suya, con las dos exportaciones. **#189 y #190 están sin
  mezclar:** la fase queda en `main` cuando entren, y este PR después.

## Rendimiento

`scene_benchmark` en el equipo de referencia (Intel RPL-S, Mobile), con los datos de la build
exportada de Linux cargados en el Godot del editor (`--main-pack`) y la máquina libre (carga
entre 0,5 y 3,1):

| Escena | 3D | FPS medios | 1 % más lento | Draw calls máx. | Primitivas máx. |
| --- | --- | --- | --- | --- | --- |
| **Centro,** peor caso del Apoyo, el camino | 83 % | 80 · 128 · 125 · 127 | 47 · 89 · 88 · 93 | 211 | 0,84 M |
| Centro | 75 % | 120 | 53 | 211 | 0,84 M |
| Centro | 100 % | 113 | 79 | 211 | 0,84 M |
| **Paso de Carmenca,** combate con comuneros | 83 % | 131 · 131 | 78 · 77 | 186 | 0,76 M |
| Paso de Carmenca | 100 % | 113 | 41 | 186 | 0,76 M |
| **Carmenca,** el camino entero | 83 % | 112 | 75 | 119 | 0,71 M |

- **Presupuesto** (≤ 350 y ≤ 1,2 M): cumplido en todas.
- **La primera pasada del centro** (80) fue la primera del día con esa build. Las tres siguientes
  coinciden entre sí; no he buscado la causa de la primera.
- **Al 75 % no sale más rápido** que al 83 %: es una sola pasada y no la tomo como medida fina.
- **Frente a la base de F13** (`docs/rendimiento/2026-12-base-f13.md`): el centro daba 74–85 antes
  de arreglar la luz. **Frente a F10** (115): lo iguala o lo supera, con el arte nuevo.
- **Con otras pruebas en marcha** en el equipo bajó a 92 en el centro y 77 en el paso.

## Decisiones de la fase

- **`0024`:** la gente y el kit en el resto del capítulo, en una fase propia (F14). La prueba de la
  demo pasa a F15.
- **Por el camino:** el escudo redondo, las cabezas de arma más pequeñas, la piedra de la guerra,
  la luz B, los colores de Apo Mayta y la tarea 9 sin hacer.
- **Registro histórico:** las armas, la cita de Xerez sobre los cascos, y el pelo, el llautu y la
  manta de Apo Mayta.
- **Recursos de terceros:** ninguno nuevo; lo propio está en `ASSET_SOURCES.md`. **Skills:** sin
  cambios.

## Lo aprendido

- **Las «horas de agente» de F12 eran a ojo.** Medido con reloj, modelar cuesta minutos: 4 por
  curaca, 12 por un personaje con prenda nueva. Desde ahora se mide con reloj.
- **Una variante sale barata si lo común está aparte.** `curaca.py` y `headdress.py` dejaron cada
  curaca en unas 30 líneas.
- **Medir antes de modelar sirvió:** la base de la tarea 2 destapó que el centro había perdido un
  tercio de los FPS por una luz heredada.
- **Un arma en una sola malla** baja las llamadas de dibujo: de 213 a 184 en el combate del paso.
- **Las decisiones van rápido con dos o tres versiones en capturas.** Las partidas, no: se
  juntaron cinco PR antes de la primera.

## No verificado

- **El ejecutable de Windows:** exportado, sin ejecutar.
- **Los FPS del ejecutable de lanzamiento,** que no corre los scripts de medida: los datos son los
  suyos; el motor, el del editor.
- **Los curacas en la misión del combate:** usan los mismos aspectos, pero no los he visto allí.
- **Tus horas de revisión:** no hay ninguna apuntada.

## Pasa a F14

- **F11 sigue abierta** (`0022`): falta la partida entera en Windows, cronometrada.
- **La gente y el kit** (`0024`), con el canon de la ropa de mujer. Empieza por su backlog.
- **Medir los FPS** de los seis niveles al encender el kit.
- **El cerro del prólogo flota** sobre el horizonte (`F13-estimacion.md`, §7).
- **Las puntas de los hombros** de Cusi y Vicaquirao: `keep_off_the_arms` las quita, sin aplicar.
- **La zona de golpe es mayor que la cabeza** del champi y de la porra (`F13-armas.md`, §4), por si
  se nota al jugar más.
- **La versión** sigue siendo `0.4-arte-objetivo`: el nombre de la siguiente lo decides tú.
- **`scripts/ui/hud.gd`,** en 326 líneas, por encima de las ~300 de `AGENTS.md`.
- **Las orejeras de Vicaquirao** (guía de estilo, 9.4) y **la fila de los objetos domésticos** del
  registro (`F13-objetos-centro.md`), sin decidir.
