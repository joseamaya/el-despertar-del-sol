# F15 · Realismo del escenario

**Estado:** hecho, pendiente de que el desarrollador lo juegue. Decisión: `DECISIONS/0027`.

El desarrollador pidió que el humo se viera como humo y realismo en todo el escenario, con los
personajes para el final. Izquierda, antes; derecha, ahora:

![Antes y después](../img/realismo/antes_despues.jpg)

## Qué cambia
| Parte | Antes | Ahora |
| --- | --- | --- |
| Humo | Un tubo semitransparente | Sube, se curva, se deshilacha y toma la luz del sol; los incendios lejanos son oscuros y densos |
| Muros, casas y rocas | Color plano por cara | Piedra, adobe y paja con textura y relieve; la paja corre hacia el alero |
| Suelo | Manchas de color con borde duro | Tierra y pasto que se mezclan por altura, y roca en lo empinado |
| Camino | Franja de un color | Tierra pisada, más clara al centro |
| Pasto | Solo matas grandes de ichu | También hierba corta alrededor del camino |
| Cerros | Ondas lisas | Quebradas y crestas de una erosión simulada; chacras en el valle |
| Apus | Conos azules | Macizos erosionados, con aire en la base y nieve en los dos más altos |
| Nubes | Manchas | Bordes que se deshacen, base gris y canto iluminado |

## Cómo está hecho
- `tools/textures/build_materials.py` dibuja las nueve texturas (unos 10 s) y `erosion.py` simula la
  lluvia. Los apus y las plantas salen de `tools/blender/pieces/`.
- `SurfaceKind` marca en cada color de la paleta de qué está hecho; `scenery.gdshader` lo lee. Todo el
  kit sigue siendo un solo material.
- `AmbienceTuning.turf` regula la hierba corta y `BackdropLayout.hills_relief`, los cerros. En
  Susurpuquio van más bajos (60 m) para que se vean las cinco fogatas chancas.

## Rendimiento
Build de Linux, 1920×1080 con el 3D al 83 %, girando 5 s, versiones intercaladas. **Es orientativo:** el
equipo estaba muy cargado por otra tarea. Falta repetirlo en reposo.

| Lugar | FPS antes | FPS ahora | Primitivas | Draw calls |
| --- | --- | --- | --- | --- |
| Plaza del prólogo (mediana de 3) | 79 | 72 | 1,07 M | 182 |
| Centro (una medida) | 101 | 77 | 1,08 M | 187 |

Presupuesto: 1,2 M y 350.

## Lo que queda flojo
- Los personajes, de colores planos, contrastan con el escenario.
- El Cusco visto desde Carmenca sigue siendo de casas muy simples.
- Las piedras sueltas del camino son muy angulosas.
