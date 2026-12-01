# F11 · La visión de Susurpuquio (tarea 3b, PR 1)

**Fecha:** 2026-12-01 · **Base:** el guion aprobado (`F11-diseno-susurpuquio.md` §3–4) y la
zona de la 3a (`F11-susurpuquio-zona.md`).

Esta parte llega hasta que Cusi mira los fuegos. El final del capítulo (rótulos de cine,
créditos, vuelta al título y la partida guardada) es el PR 2 de la 3b.

## Qué hay

| # | Paso | Cómo |
| --- | --- | --- |
| 1 | Llegada | Un plano de 4 s hacia la fuente con el rótulo «Susurpuquio» (la franja de siempre; el estilo de cine llega en el PR 2) |
| 2 | Rezar | «Ve a la fuente»; al llegar, «rezar» |
| 3 | El cristal | Paso nuevo `VISION`: la luz se enciende, el cristal cae al agua, el agua brilla por dentro y la figura aparece (~6 s) |
| 4 | Las palabras | Las tres frases, en la caja de diálogo **sin nombre** |
| 5 | Se apaga | `VISION` otra vez: la figura y la luz se desvanecen (3 s); el cristal queda en el fondo con un brillo débil |
| 6 | El cristal | «coger el cristal»: sale del agua y la fuente se queda a oscuras (`crystal_taken`) |
| 7 | Los fuegos | «Asómate al borde» hasta el mirador, y 6 s mirando los fuegos chancas |

- **Durante 3–5** Cusi no se mueve y la cámara mira la fuente.
- **`SpringVision`** (`scripts/world/spring_vision.gd`): lleva los dos pasos `VISION`. La
  figura es el maniquí compartido, todo de luz: material emisivo y semitransparente, sin
  sombras. Valores en `resources/levels/susurpuquio_vision.tres`.
- **Un punto nuevo, `Fuegos`,** en el layout: hacia dónde se mira al final.
- **Susurpuquio entra en el catálogo:** el centro ya la ofrece tras el combate. Hasta el
  PR 2, al terminar sale el panel «Misión cumplida».
- **`level_capture --vision`** hace aparecer la figura antes de las capturas.

## Capturas

| | |
| --- | --- |
| ![](../img/f11/susurpuquio-figura.jpg) Como la verá el jugador desde detrás de Cusi | ![](../img/f11/susurpuquio-figura-cerca.jpg) Desde el sitio donde reza |

## Medido

El bot juega el nivel entero en **61 s** (opening 4, exploration 33, ending 24) y no se
atasca. 0,34 M primitivas, 103 draw calls como máximo.

| | FPS medio | 1 % bajo | Frames > 16,7 ms |
| --- | --- | --- | --- |
| Pasada 1, todo el nivel | 144,2 | 68,5 | 0,19 % |
| Pasada 1, el final (visión con luz) | 140,1 | 78,3 | 0,09 % |
| Pasada 2, todo el nivel | 149,7 | 102,8 | 0 |
| Pasada 2, el final | 138,2 | 98,8 | 0 |

**La máquina no estaba en reposo** (carga 8–17 durante las pasadas). Aun así, ni la visión
ni la figura bajan de 138 FPS de media: la luz local es el único coste, el mismo de la 3a.
Una pasada anterior, con otra carga, dio 107,6 FPS en el final.

## Sin verificar

- **Jugado a mano:** solo con el bot, las pruebas y las capturas.
- **La duración:** el bot lee cada línea en 2,5 s; una persona tardará más. La visión dura
  ~6 s en aparecer y 3 en apagarse, menos que los ~40 s del diseño contando las palabras. Se
  ajusta en el `.tres` cuando lo juegues.
- **Cusi no se arrodilla:** reza de pie. El jugador no tiene esa animación; el kit sí tiene
  `Fixing_Kneeling`, pero meterla en el jugador es otra tarea.
- **Sin sonido** (viento, agua, el cristal): tareas 6 y 7.
- **La entrada del códice** al coger el cristal: tarea 5.
