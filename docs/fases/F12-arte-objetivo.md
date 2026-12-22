# F12 · Arte objetivo — nota de cierre

**Fechas:** 2026-12-07 – 2026-12-21 · **Estado:** cerrada

El desarrollador la dio por cumplida el 2026-12-21: jugó la apertura de Carmenca en la
build exportada de Linux, «va bien», con el contador por encima de 60 FPS.

## Criterio de salida (GDD §15, `DECISIONS/0020`)

«Cusi, Vicaquirao, el guerrero chanca, la apertura de Carmenca con su luz y la interfaz,
con el arte final, en build exportada a 60 FPS; y una estimación del arte del capítulo
hecha con horas medidas.»

| Parte | Evidencia | Estado |
| --- | --- | --- |
| Cusi, Vicaquirao y el chanca con el arte final | En el juego desde #172, con sus 43 animaciones; el chanca de porra y el de lanza llevan la misma ropa | Hecho; visto por el desarrollador en la build |
| La apertura de Carmenca con su luz | Kit de Blender (#173) y la luz A (#174) | Hecho; visto en la build |
| La interfaz | Bandas de tocapu, variante «cuadros» (#175) | Hecho; visto en la build |
| En build exportada | `0.4-arte-objetivo` (#176). **El desarrollador jugó la de Linux** el 2026-12-21: «va bien» | Cumplido en Linux; Windows, sin ejecutar |
| A 60 FPS en el equipo de referencia | **El desarrollador vio el contador por encima de 60** al jugar. `scene_benchmark` no dio una medida limpia (ver «Rendimiento») | Cumplido por su lectura |
| La estimación con horas medidas | `F12-informe-coste.md` (#177) | Hecha; faltan tus horas de revisión |

**Duración:** tres días de sesiones (7, 8 y 21 de diciembre) dentro de 15 días de
calendario, frente a las 3 semanas y la semana 0 estimadas. No hubo que recortar.

## Lo que se decidió al cerrar

1. **El criterio de salida, cumplido** por la partida del desarrollador en Linux.
2. **Las dos pruebas que fallan en local** (ver «Verificación») pasan como deuda a F13.
3. **La fase siguiente es F13 · Arte de las zonas clave** (`DECISIONS/0023`); la prueba de
   la demo pasa a F14.

## Qué se hizo

| Tarea | PR | Resultado |
| --- | --- | --- |
| Backlog | #162 | `F12-backlog.md`, con F12 en paralelo al cierre de F11 (`0022`) |
| 1 · El canon de la ropa chanca | #164 | Ocho filas en `HISTORICAL_REFERENCES.md`; *The Chanka* (2010), leído |
| 2 · La tubería de Blender | #163 | Scripts sin ventana → `.glb` → `KitGlb`, una llamada de dibujo por pieza |
| 3 · La prueba del reparto | #165 | Casa de ichu y chanca vestido. Decidido: el reparto vale |
| 4 · La guía de estilo | #166 | `F12-guia-estilo.md`, aceptada y enlazada desde el GDD §10 |
| 5 · Los tres personajes | #167–#172 | Cabezas por script, ropa de Blender, Vicaquirao más ancho, pelo y llautu según Garcilaso; en el juego |
| 6 · El kit del escenario | #173 | Seis piezas y la casa de ichu, solo en Carmenca (`target_art`) |
| 7 · La luz del amanecer | #174 | La A, de frente, con el sol que sube. `LightmapGI`, descartado |
| 8 · La interfaz | #175 | `TocapuBand` sin texturas en diálogos, barras, menús y título |
| 9 · Integración y muestra | #176 | Build `0.4-arte-objetivo`, dos capturas y un tráiler de 32 s |
| 10 · El informe de coste | #177 | 21,7 horas de agente apuntadas; el resto del capítulo, 30–50 |
| 11 · Cierre | este PR | Esta nota |

**No se hizo:** las armas (porra y lanza) siguen en blockout. No estaban en la muestra.

## Verificación

En la rama `docs/cierre-f12` sobre `main` `4cad9ce`, el 2026-12-21:

- **Importación** en headless: correcta.
- **Lint y formato:** sin problemas en los archivos versionados. `gdformat --check tools`
  señala `tools/agent_bridge.gd`, que es un archivo local tuyo sin versionar.
- **Builds:** Linux (81 MB) y Windows (117 MB) exportados. El de Linux arranca en headless
  sin errores. El de Windows no se ha ejecutado.
- **CI de `main`:** en verde en el merge de #177.
- **Pruebas en local: 744 de 746.** Fallan dos, las mismas en las dos pasadas completas de
  hoy:
  - `test_player_defense` › `test_holding_block_blocks_and_costs_stamina`;
  - `test_player_vitals` › `test_sprinting_spends_stamina_at_tuned_rate`.

  Son de tiempos de resistencia del jugador y no tocan nada de F12. Solas, pasan (17 de
  17), y en la CI, que reparte las suites, también. Ya fallaban así el 2026-12-08
  (`F12-personajes-en-juego.md`, §4). No he buscado la causa.

## Rendimiento

`scene_benchmark` en el equipo de referencia (Intel RPL-S, Mobile), Carmenca.

**La mejor pasada del día,** con el paquete de la build exportada y el 3D al 83 %
(`F12-muestra.md`, §5):

| | FPS medios | 1 % más lento | Draw calls máx. | Primitivas máx. |
| --- | --- | --- | --- | --- |
| Recorrido entero | 89 | 64 | 143 | 0,74 M |
| Combate en las terrazas (zona 1) | 93 | 66 | 130 | 0,70 M |

**Las pasadas del cierre,** desde el proyecto, con otros procesos tuyos usando la CPU y
la GPU (navegadores de Playwright, `vitest` y `ffmpeg` de otros proyectos; carga media
entre 2 y 20):

| | FPS medios | 1 % más lento |
| --- | --- | --- |
| Recorrido, 3D al 83 % (tres pasadas) | 77 · 90 · 92 | 21 · 30 · 47 |
| Recorrido, 3D al 75 % (dos pasadas) | 98 · 83 | 50 · 25 |
| Recorrido, 3D al 100 % (dos pasadas) | 62 · 61 | 20 · 21 |
| Zona 1, 3D al 83 % (tres pasadas) | 60 · 72 · 73 | 19 · 27 · 25 |
| Zona 3 con los comuneros, 3D al 83 % (dos pasadas) | 56 · 67 | 15 · 21 |

- **Lo que es firme:** los draw calls y las primitivas, iguales en todas las pasadas y
  dentro del presupuesto (≤ 350 y ≤ 1,2 M). La zona 3 llega a 215 y 0,85 M.
- **Lo que no:** los FPS. La media pasa de 60 al 83 % en casi todas las pasadas, pero el
  1 % más lento cae a 20–30 con la máquina ocupada. No puedo separar lo que es del juego
  de lo que es de la carga.
- **Frente a F10:** Carmenca daba 121–126 FPS de media en la partida completa
  (`2026-11-cierre-f10.md`). Hoy, 89 en la mejor pasada. Es de esperar una bajada por la
  ropa (sin niveles de detalle) y el brillo de la luz, pero su tamaño real pide una medida
  limpia.

## Decisiones de la fase

- **`0020`,** ampliada: el reparto vale y las caras van por script.
- **`0022`:** F12 en paralelo con el cierre de F11.
- **`0023`:** el arte objetivo llega a las zonas clave del capítulo.
- **Por el camino:** la pintura facial chanca (la franja en los ojos), Vicaquirao sin
  linaje inca y un 33 % más ancho, el kit solo en Carmenca, la luz A y el tocapu de
  cuadros.
- **Registro histórico:** la ropa chanca (8 filas), el pelo y el llautu de los incas, la
  faja de Cusi, la manta de Vicaquirao y las bandas de la interfaz.
- **Recursos de terceros:** ninguno nuevo; `ASSET_SOURCES.md` recoge las piezas propias
  de Blender. **Skills:** sin cambios.

## Lo aprendido

- **El reparto funciona.** El agente modela por script y el desarrollador decide: la
  muestra salió en tres días de sesiones.
- **Las vueltas se van en lo que se juzga a ojo.** La cara del chanca (cuatro), el muro de
  piedra (tres) y la silueta de Vicaquirao (tres). Lo que tenía una medida que cumplir
  salió a la primera.
- **Enseñar variantes ahorra vueltas.** Tres luces y tres tocapus en capturas: una
  decisión cada una, sin rehacer.
- **Los personajes cuestan más que el escenario:** 11,5 horas frente a 5.
- **La build de lanzamiento no ejecuta los scripts de medida.** Para medir lo exportado
  hay que cargar su paquete con el Godot del editor (`--main-pack`).
- **Medir pide la máquina libre.** Con otras sesiones en marcha, el 1 % más lento no
  significa nada.

## No verificado

- El ejecutable exportado de Windows: no se ha ejecutado.
- Los 60 FPS medidos con `scene_benchmark` y la máquina libre: solo consta la lectura del
  contador por el desarrollador.
- El tráiler de la muestra, visto entero y con sonido.
- La interfaz en resoluciones distintas de 1920×1080.
- Vicaquirao en las misiones y en el centro, mirado nivel a nivel.
- Tus horas de revisión: no hay ninguna apuntada.

## Pasa a F13

- **F11 sigue abierta** (`0022`): falta la partida entera en Windows, cronometrada.
- **Las zonas clave** (`0023`): el centro, los nobles incas y las armas. Es F13.
- **Las dos pruebas de resistencia** que fallan en la batería completa en local: deuda
  aceptada por el desarrollador al cerrar.
- **Una medida limpia de Carmenca** con `scene_benchmark` y la máquina libre.
- **Las horas de revisión del desarrollador,** sin apuntar; en F13 conviene apuntarlas por
  pieza.
- **Niveles de detalle para la ropa:** hoy no tiene, y el centro lleva más gente.
- **`scripts/ui/hud.gd`,** en 326 líneas, por encima de las ~300 de `AGENTS.md`.
- **Las orejeras de Vicaquirao** (guía de estilo, 9.4), sin decidir.
