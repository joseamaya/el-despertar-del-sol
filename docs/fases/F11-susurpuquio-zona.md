# F11 · La zona de Susurpuquio (tarea 3a)

**Fecha:** 2026-12-01 · **Base:** el diseño (`F11-diseno-susurpuquio.md` §2) y la noche
clara de la tarea 2 (`docs/rendimiento/2026-12-noche-f11.md`).

Solo el escenario. La escena (rezar, el cristal, la figura y el final) es de la tarea 3b.

## Qué hay

- **El nivel** `scenes/levels/susurpuquio.tscn`:
  - hereda de Carmenca como los demás niveles;
  - va con la paleta `palette_noche_clara`;
  - no tiene encuentros, gente, huaca ni llamas.
- **La forma** (`resources/levels/susurpuquio_layout.tres`):
  - una ladera de unos 50 m de ancho que sube 20 m;
  - un sendero de **164 m** que serpentea entre el ichu: un minuto a paso tranquilo, medio
    corriendo (decidido: ~1 min);
  - arriba, en un rellano llano, la fuente bajo una peña de 9 m, con otras dos más bajas
    al lado.
  - Puntos para la 3b: `Fuente` (el pozo), `Rezo` (donde Cusi se arrodilla) y `Mirador`
    (desde donde mira los fuegos).
- **La fuente** (`SpringPool`, valores en `susurpuquio_spring.tres`):
  - un pozo redondo de pirca baja con un collider: Cusi se arrodilla al borde, no entra al
    agua;
  - el agua es un shader nuevo (`resources/shaders/water_still.gdshader`) sin lecturas de
    pantalla ni de profundidad:
    - oscura vista desde arriba y azul de cielo en los ángulos rasantes;
    - el reflejo del cielo y de la luna lo pone el motor;
    - una ondulación muy lenta.
  - Lo que encenderá la 3b, apagado de partida:
    - la **luz de la visión**: la única luz local, `set_vision_light()`;
    - el **brillo dentro del agua** cuando cae el cristal, `set_inner_light()`.
- **El fondo propio** (`susurpuquio_backdrop.tres`):
  - **atrás y abajo, el Cusco:** 14 casas con una luz en la puerta, en una sola malla
    (`lit_houses`). El resto del pueblo, a oscuras;
  - **al frente, en los cerros, cinco fuegos chancas** (`fires`), a 2–2,5 km (a 1,5 km desde F14);
  - **sin humo**: así las columnas claras de la tarea 2 no aparecen de noche;
  - los campos nuevos de `BackdropLayout` valen 0 por defecto: los fondos de día no cambian.
- **La ladera cae hacia el valle** lo justo para que, desde la fuente, el Cusco asome por
  encima del borde. Una prueba lo comprueba con una línea de vista.
- **Las herramientas:** `level_capture` y `scene_benchmark` aceptan `--vision-light` y
  `--inner-light=E`, para ver y medir la fuente como estará en la visión.
- **Fuera del catálogo** hasta la 3b: si no, la misión se abriría tras el combate y no
  tendría final.

## Capturas

A la altura de los ojos de Cusi (1920 × 1080). La herramienta ya no pinta la flecha del
objetivo.

| | |
| --- | --- |
| ![](../img/f11/susurpuquio-entrada.jpg) La llegada: el sendero sube hacia la peña | ![](../img/f11/susurpuquio-fuente.jpg) La fuente bajo la peña |
| ![](../img/f11/susurpuquio-cusco.jpg) Desde la fuente, atrás y abajo: las luces del Cusco | ![](../img/f11/susurpuquio-mirador.jpg) Desde el mirador: los fuegos chancas y la luna |
| ![](../img/f11/susurpuquio-vision.jpg) Como estará en la visión (3b): la luz local y el agua iluminada por dentro | ![](../img/f11/susurpuquio-alto.jpg) Desde lo alto: el sendero en zigzag |

## Medido

`scene_benchmark`, 3D al 83 %, en la GPU de referencia:
- **el paseo:** el bot recorre el sendero entero hasta la fuente (`--walk`);
- **el giro:** 20 s girando en el sitio en la llegada, desde donde se ve todo
  (`--hold=look_right`);
- **con la luz:** `--vision-light --inner-light=4`, como estará la fuente durante la
  visión.

| | FPS medio | 1 % bajo | Frames > 16,7 ms | Primitivas máx. | Draw calls máx. |
| --- | --- | --- | --- | --- | --- |
| Paseo (2 pasadas, carga < 1) | 160,0 · 162,1 | 113,2 · 104,5 | 0 | 0,34 M | 91 |
| Giro (carga < 1) | 155,0 | 63,5 | 0,03 % (16,8 ms) | 0,34 M | 101 |
| Giro con la luz (2 pasadas, carga 1–2) | 119,5 · 119,7 | — | 1,8–2,8 % | 0,34 M | 101 |
| Paseo con la luz (carga 1–2) | 115,4 | — | 2,1 % | 0,34 M | 91 |

**Lo que dice:**
- **Es la zona más barata del capítulo:** 0,34 M primitivas y unos 90–100 draw calls,
  frente a los 0,50–0,96 M de las demás. Sin la luz va a 155–162 FPS.
- **La luz de la visión cuesta lo mismo que en la tarea 2:** de unos 160 a unos 120 FPS.
  Por eso solo se enciende durante la visión, unos 40 s.
- **Los frames de 150–170 ms de las pasadas con la luz no son de la luz.** Durante las
  pasadas se abrieron Chrome, Node y esbuild en la máquina (carga 2,0–2,3), y las
  repeticiones salieron con tirones también sin la luz (101–130 FPS, 30–190 ms). Es lo mismo
  que se vio al cerrar F10. **Pendiente:** repetir las pasadas con la luz en reposo.

## Sin verificar

- **Jugado a mano:** solo con capturas, el bot y las pruebas de navegación. Se abre desde
  el editor (F6 sobre `susurpuquio.tscn`).
- **La queñua** del diseño no está: el kit no tiene árboles. Hay ichu, arbustos y piedras.
- **El sendero se puede atajar:** la ladera es abierta, y quien suba recto llega en ~20 s.
  Si se quiere obligar al paseo, en la 3b se puede limitar la velocidad de Cusi en este
  nivel.
- **El reflejo de la luna** en el agua depende de dónde esté la cámara. En las capturas
  apenas se ve.
