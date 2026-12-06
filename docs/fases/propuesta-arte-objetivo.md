# Propuesta · Una fase de arte objetivo (después de F11)

**Fecha:** 2026-12-05 · **Estado:** aceptada (2026-12-05) ·
**Decisión asociada:** `DECISIONS/0020`.

## 1. Por qué

- **Lo que dicen los jugadores:** todos los que han probado el Capítulo I querrían verlo con el
  arte final.
- **Lo que pide el GDD §10:** «low poly detallado con iluminación cinematográfica»: siluetas
  claras, un kit modular propio en Blender de 20–30 piezas (§10.5) y personajes con ropa y
  tocado distintos por facción, no solo cambios de color.
- **Lo que hay hoy:**
  - **Personajes:** todos son el mismo maniquí (UAL1 Standard, CC0) con piezas de ropa
    (`CharacterOutfit`). Los chancas son el maniquí entero teñido de azul verdoso
    (`chanca_warrior.tscn`), sin ropa, tocado ni pintura facial: se distinguen solo por el
    color.
  - **Escenario:** el kit se genera en código (`kit_*.gd`, unas 900 líneas: pirca, casas,
    terrazas, plantas, animales). El propio `SectorBuilder` lo llama «calidad de blockout».
  - **Interfaz:** funcional, sin los motivos textiles (tocapus) del GDD §12.
- **Lo que no se sabe:** cuánto cuesta una pieza con el arte final. Nunca se ha hecho un
  personaje ni un trozo de escenario a ese nivel, así que cualquier estimación del capítulo
  entero sería inventada.

**Lo que se propone:** una muestra pequeña al nivel final, para que los jugadores vean el juego
como será y para medir cuánto cuesta antes de comprometerse con meses de trabajo.

## 2. La muestra

| Qué | Por qué esa pieza |
| --- | --- |
| **Cusi Yupanqui** | Está en pantalla todo el tiempo |
| **Vicaquirao** | El primer personaje con el que se habla y se entrena |
| **Guerrero chanca**, con lanza y con porra | El enemigo de todo el capítulo. Con él se fija cómo se distingue una facción (ropa, tocado, pintura facial) |
| **La apertura de Carmenca:** el mirador, el entrenamiento y las primeras terrazas | Es lo primero que ve el jugador tras el prólogo, y sale en el tráiler |
| **La luz de esa zona:** el amanecer | El «cinematográfico» del GDD sale de la luz más que de la geometría |
| **La interfaz:** caja de diálogo, barras de vida y resistencia, pantalla de título | Se ve en todas las pantallas |

**No entra:** el resto de zonas, los otros personajes, la música ni los efectos. Siguen como
hoy.

## 3. Plan (unas 3 semanas)

| Semana | Trabajo | Sale |
| --- | --- | --- |
| **0** (2–3 días) | **Guía de estilo:** referencias, paleta (GDD §10.4), cuántos polígonos por personaje y por pieza, colores planos o textura pintada, siluetas por facción. Con conceptos, que pueden ser generados por IA solo como referencia (GDD §10.5) | Una página con la guía, aprobada por ti |
| **1** | **Los tres personajes** en Blender sobre el esqueleto de UAL1 (ver §4) y su integración en `CharacterOutfit` o el sistema que lo sustituya | Cusi, Vicaquirao y el chanca en el juego, con las 43 animaciones |
| **2** | **El escenario:** 8–10 piezas del kit en Blender (pirca, casa con techo de ichu, terraza, escalera, rocas, ichu, apu de fondo) para la apertura de Carmenca, y su luz | La apertura de Carmenca con el arte objetivo, medida a 60 FPS en el equipo de referencia |
| **3** | **La interfaz,** la integración, una captura y un tráiler corto, y el informe de coste con la estimación del capítulo | La build con la muestra y la estimación |

**Criterio de salida propuesto:** la apertura de Carmenca, con Cusi, Vicaquirao y los chancas,
se ve con el arte objetivo en build exportada a 60 FPS en el equipo de referencia; y hay una
estimación del arte del capítulo hecha con horas medidas.

Con ese dato decides si llevar el arte final a todo el capítulo, solo a las zonas clave, o
pasar antes a la prueba con jugadores.

## 4. Lo técnico que condiciona la fase

- **El esqueleto:** las 43 animaciones son de UAL1, con un `BoneMap` al perfil humanoide de
  Godot (`ual1_bone_map.tres`). Si los personajes nuevos se modelan sobre ese esqueleto, o con
  uno que encaje en el mismo perfil, siguen valiendo todas las animaciones y el lancero. Si no,
  hay que reanimar: no cabe en 3 semanas.
- **El rendimiento:** renderer Mobile con GPU integrada (UHD 770, `0004`), a 60 FPS. No hay
  SSAO, SDFGI ni niebla volumétrica: la luz «cinematográfica» tiene que salir de la luz
  direccional, el cielo, la niebla de distancia, los colores del material y, quizá, luz
  horneada. Cada pieza se mide con `scene_benchmark` antes de darla por buena (como en F3).
- **El kit en código y el kit de Blender:** hoy `SectorBuilder` monta las piezas desde código y
  las une en pocas mallas. Las piezas de Blender (`.glb`) tienen que entrar en ese montaje sin
  multiplicar los draw calls. Es lo primero que hay que probar en la semana 2.
- **La luz horneada** (`LightmapGI`) funciona en Mobile, pero el escenario se construye al
  cargar el nivel, así que hornear no es directo. Se investiga; no se promete.
- **Licencias:** arte propio o CC0. Si se usa una pieza de terceros, se registra en
  `ASSET_SOURCES.md`.

## 5. Lo que tienes que decidir

1. **Si se hace la fase:** **decidido (2026-12-05): sí** (`0020`).
2. **Dónde va en el plan:** **decidido (2026-12-05): antes de la prueba con jugadores.**
   - **Antes de la prueba con jugadores** (F12 · Arte objetivo, F13 · Prueba de la demo).
     **Lo recomiendo:** los jugadores ya han dicho que el aspecto les pesa, y la prueba medirá
     mejor el juego si la primera impresión es la final.
     - El riesgo: la demo mezclaría la apertura con el arte final y el resto como hoy. Se
       puede avisar al jugador o dejar la prueba solo en esa parte.
   - **Después de la prueba:** se prueba el juego como está, y el arte se decide con lo que
     digan los jugadores.
3. **Quién hace el arte:** **decidido (2026-12-05): tú, en Blender**, como prevé el GDD §10.5.
   Ver §5.1 para el reparto del trabajo.
4. **El canon de la ropa chanca.** La pintura facial está registrada como «inventada pero
   coherente» (`HISTORICAL_REFERENCES.md`). Leer Bauer, Kellett y Aráoz, *The Chanka* (2010),
   sigue pendiente. Si el chanca va a ser «final», conviene leerlo antes o registrar la licencia.

### 5.1. El reparto: tú modelas, el agente prepara y mide

| Quién | Qué |
| --- | --- |
| **Tú** | La guía de estilo (el agente redacta el borrador y tú decides), los modelos y las piezas en Blender, y el visto bueno de cada pieza en el juego |
| **El agente, antes de la semana 1** | Un `.blend` de partida con el esqueleto de UAL1, la escala y los ejes de Godot. Una guía corta de exportación: `.glb`, nombres, materiales y dónde guardar cada archivo. Una escena de prueba que carga un `.glb` y lo muestra con las animaciones y la paleta |
| **El agente, durante la fase** | Meter cada pieza en el juego (`CharacterOutfit` o lo que lo sustituya, y el montaje de `SectorBuilder`), medir FPS y draw calls, apuntar tus horas por pieza y escribir el informe de coste |

- **Las horas:** como el coste es lo que se mide, conviene que apuntes las horas de cada pieza,
  aunque sea a mano. El informe las necesita.
- **Lo que esto cambia del plan:** las semanas 1 y 2 dependen de tu tiempo en Blender, no del
  agente. Si son unas 20 h por semana (GDD §15), 3 personajes en una semana es justo; si no
  llega, se recorta la muestra (por ejemplo, Vicaquirao queda para después) antes de alargar
  la fase.

## 6. Antes de empezar: preguntar a los jugadores

«Quisiera verlo con el arte final» no dice qué les sacó del juego. A los que ya lo probaron,
una pregunta corta:

> ¿Qué es lo que más te hizo notar que el juego no está terminado? (los personajes / el
> escenario / la interfaz / las animaciones / el sonido / otro)

La respuesta decide el orden de la muestra. Si son los personajes, se empieza por ellos; si es
el sonido, esta propuesta no es la respuesta.

## 7. Lo que no cambia

- **F11 se cierra como está.** Su criterio de salida no depende del arte.
- **El GDD y `AGENTS.md`** solo se tocan si aceptas `0020`.
