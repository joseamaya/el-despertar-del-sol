# F12 · Arte objetivo — backlog

**Estado:** aprobado por el desarrollador (2026-12-07, merge del #162). Empieza en
paralelo con el cierre de F11 (`DECISIONS/0022`).

- **Criterio de salida (GDD §15, `DECISIONS/0020`):** Cusi, Vicaquirao, el guerrero chanca,
  la apertura de Carmenca con su luz y la interfaz, con el arte final, en build exportada a
  60 FPS en el equipo de referencia; y una estimación del arte del capítulo hecha con horas
  medidas.
- **Estimación:** 3 semanas más la semana 0 (2–3 días). Si se pasa un 50 %, se recorta (ver
  «Qué se recorta primero»).

**Base:**
- **La propuesta:** `docs/fases/propuesta-arte-objetivo.md`: la muestra (§2), el plan (§3),
  lo técnico (§4) y el reparto (§5.1).
- **El GDD §10:** low poly detallado, colores planos con detalles pintados, la luz hace el
  trabajo, kit modular de 20–30 piezas, un cuerpo base con ropa, tocado y accesorios por
  facción. Paleta: ocres, marrones, grises de piedra, verdes secos y azules atmosféricos;
  rojo y amarillo para los incas, otra gama para los chancas.
- **El reparto (`0020`):** el agente modela con scripts de Blender sin ventana, guardados en
  el repositorio; el desarrollador dirige, revisa y aprueba.

**Lo que hay hoy:** ver la propuesta, §1. En corto: maniquí UAL1 con piezas
(`CharacterOutfit`), los chancas teñidos de azul sin ropa, el kit en código a nivel de
blockout (`kit_*.gd`) y la interfaz sin tocapus.

**Fuera del alcance:** el resto de zonas y personajes, la música, los efectos, reanimar
(las 43 animaciones de UAL1 se quedan) y cambiar la build `0.3-capitulo-1` mientras se
reparte (`0021`).

## Tareas

| # | Tarea | Estado |
| --- | --- | --- |
| **Semana 0** | | |
| 1 | **El canon de la ropa chanca:** buscar lo que dicen las fuentes de su ropa, tocado, armas y colores (Bauer, Kellett y Aráoz, *The Chanka*, 2010, si se puede consultar; si no, las crónicas ya leídas). Propuesta de lo que se registra como «Según los cronistas» y lo que queda como licencia, con `canon-check`. **Decides tú** | **Hecha** (2026-12-07, aprobada): `F12-canon-ropa-chanca.md` y ocho filas en `HISTORICAL_REFERENCES.md`. Unku y manto de lana, trenzas finas con cordones (Cieza XC) y tocado por nación (Cieza XCIII); la forma del tocado, la piel de puma del capitán y los colores, licencia. *The Chanka* (2010), leído: no añade fuentes sobre la ropa y confirma la piel de puma como costumbre de fiesta. |
| 2 | **La tubería de Blender:** un script sin ventana que genera una pieza, la exporta a `.glb` y la importa en Godot; dónde viven los scripts (`tools/blender/`) y los `.glb` (Git LFS); cómo se vuelven a generar y qué se prueba (medidas, polígonos, que encaje con el esqueleto). La CI no necesita Blender: usa los `.glb` guardados | **Hecha** (2026-12-07): `F12-tuberia-blender.md`. Materiales con nombre de color de la paleta; `KitGlb` los funde en una malla con colores de vértice (una llamada de dibujo). Pirca de prueba, 312 triángulos, igual byte a byte en cada generación |
| 3 | **La prueba del reparto:** una casa con techo de ichu y el chanca vestido sobre el esqueleto de UAL1, junto a lo de hoy, con capturas en el juego, polígonos, draw calls y FPS. Con ella decides si el reparto vale (`0020`, «Pendiente») | **Hecha** (2026-12-07): `F12-prueba-reparto.md`. Casa de ichu (2764 triángulos) y chanca vestido (unku, trenzas y banda; 1950 triángulos) con las 43 animaciones. Unos 0,08 ms por chanca y 0,03 ms por casa. Lo flojo, la cara. **Decidido** (2026-12-07): el reparto vale; caras por el camino (a), una cabeza por script en la semana 1 |
| 4 | **La guía de estilo (borrador):** referencias, paleta con valores, polígonos por personaje y por pieza, colores planos o textura pintada, siluetas por facción, cómo se ven las caras. Sale de la prueba 3. **Decides tú**; se enlaza desde el GDD §10 | **Hecha** (2026-12-07, aceptada): `F12-guia-estilo.md`, enlazada desde el GDD §10. Amplía la guía visual de F3 con personajes, caras, presupuestos y piezas de Blender. Detalle como la prueba, tocapus con geometría, cabeza suave y prueba de la silueta. Abiertas: la pintura facial (semana 1) y las orejeras de Vicaquirao |
| **Semana 1** | | |
| 5 | **Los tres personajes:** Cusi, Vicaquirao y el chanca (con lanza y con porra) sobre el esqueleto de UAL1, con las 43 animaciones; su integración en `CharacterOutfit` o lo que lo sustituya. Las caras van por el camino (a) (`0020`): primero una cabeza propia por script, con rasgos low poly y pintura facial plana, que se revisa antes de seguir | **En curso:** la cabeza del chanca, hecha (2026-12-07, `F12-cabeza-chanca.md`; 324 triángulos). Pintura: la franja en los ojos (decidida). Seguir así, decidido. Las cabezas de Cusi y Vicaquirao, hechas (`F12-caras-incas.md`), sobre su ropa de hoy. Pelo y llautu según Garcilaso (I-XXII y XXIII), registrados; Vicaquirao, sin linaje inca. Su ropa, hecha (2026-12-08, `F12-ropa-incas.md`): unku de Cusi con faja de tocapus y manta de Vicaquirao; 2444 y 2324 triángulos con la cabeza. Vicaquirao, un 33 % más ancho de tronco (decidido; `TrunkShaper`). La faja de tocapus y la manta, registradas. En el juego (2026-12-08, `F12-personajes-en-juego.md`): Cusi, Vicaquirao y el chanca con su ropa; unos 2 draw calls más por chanca, dentro del presupuesto. El chanca con porra ya llevaba la ropa: es la escena base, y el lancero la hereda (`F12-muestra.md`, §3). Pendiente: tu prueba en el juego. Las armas siguen en blockout; por decidir |
| **Semana 2** | | |
| 6 | **El kit del escenario:** 8–10 piezas (pirca, casa con techo de ichu, terraza, escalera, rocas, ichu, apu de fondo) para la apertura de Carmenca, montadas por `SectorBuilder` sin multiplicar los draw calls. Medidas con `scene_benchmark` | **Hecha** (2026-12-08), solo en Carmenca: `F12-kit-escenario.md`. Seis piezas (terraza, linde, escalón, rocas, peñón, apu) y la casa de ichu, detrás de `SectorLayout.target_art`. Mismos draw calls, 0,16 M primitivas menos; el ichu se queda en código |
| 7 | **La luz del amanecer** en la apertura de Carmenca: luz direccional, cielo, niebla de distancia y materiales, sin efectos de Forward+. `LightmapGI` solo si se puede con el montaje en carga; no se promete | **Hecha** (2026-12-08): `F12-luz-amanecer.md`. Elegida la A · De frente: sol bajo (8°) detrás de los apus hacia el Cusco, brillo, AgX y el sol que sube 4° en la apertura. Por encima de 60 FPS; unos 7 draw calls más (el brillo). B y C, alternativas. `LightmapGI`, descartado: el escenario se monta al cargar |
| **Semana 3** | | |
| 8 | **La interfaz:** caja de diálogo, barras de vida y resistencia y pantalla de título con motivos de tocapu (GDD §12) | **Hecha** (2026-12-21): `F12-interfaz.md`. Banda de tocapus sin texturas en diálogos, menús y título, marco de piedra y un tocapu en las barras; elegida la variante «cuadros», la faja de Cusi; anidado y escalonado, alternativas. Las bandas, registradas como licencia. 4 draw calls más. Pendiente: tu prueba en el juego |
| 9 | **Integración y muestra:** la build con la muestra, una captura y un tráiler corto | **Hecha** (2026-12-21), pendiente de tu prueba: `F12-muestra.md`. Build `0.4-arte-objetivo` de Linux y Windows, sin publicar; dos capturas y un tráiler de 32 s. Carmenca con el paquete exportado: 89 FPS de media y 64 en el 1 % más lento, con la máquina cargada. Sin medir: el ejecutable de lanzamiento y Windows |
| 10 | **El informe de coste:** horas de agente y de revisión por pieza, y la estimación del arte del capítulo. Con él decides: todo el capítulo, solo las zonas clave o seguir con el resto | **Hecho** (2026-12-21): `F12-informe-coste.md`. **Decidido: las zonas clave** (`DECISIONS/0023`). La muestra, 21,7 horas de agente apuntadas (sin las tareas 1, 2 y 4). El resto del capítulo, 30–50 horas; solo las zonas clave, 12–18. Faltan tus horas de revisión |
| 11 | **Cierre de F12** con `phase-gate` | **Hecho** (2026-12-21): `F12-arte-objetivo.md`. El desarrollador jugó la build exportada de Linux, por encima de 60 FPS. Dos pruebas que fallan en local pasan como deuda. Sigue F13 · Arte de las zonas clave (`0023`) |

## Orden

- **Semana 0:** 1 y 2 a la vez; después 3, y con ella 4. Sin tu visto bueno a la prueba 3
  y a la guía 4 no se empieza la semana 1.
- **Lo que digan los jugadores** de la vista previa (pregunta 5 de `F11-guia-capitulo.md`)
  puede cambiar el orden de las semanas 1–3: si lo que más notan es el escenario, va antes
  que los personajes.

## Decisiones que se te piden

1. **Aprobar este backlog.**
2. **En la tarea 1:** qué se registra de la ropa chanca y qué queda como licencia.
3. **En la tarea 3:** si el reparto vale, sobre todo para las caras.
4. **En la tarea 4:** la guía de estilo.

## Qué se recorta primero

1. **El tráiler corto** de la tarea 9: basta la captura.
2. **La luz horneada:** se queda la luz en tiempo real.
3. **La interfaz:** solo la caja de diálogo y las barras; el título se queda.
4. **El chanca con porra:** solo el de lanza (dos de cada tres, `0018`).

**No se recortan:** los tres personajes, la apertura de Carmenca, los 60 FPS en el equipo de
referencia y el informe de coste, que es para lo que existe la fase.
