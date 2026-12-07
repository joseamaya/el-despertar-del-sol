# F12 · La tubería de Blender (tarea 2)

**Fecha:** 2026-12-07 · **Estado:** hecha, pendiente de revisión.
Base: `DECISIONS/0020` (el agente modela con scripts de Blender sin ventana) y
`F12-backlog.md`, tarea 2.

## 1. Cómo funciona

```text
tools/blender/pieces/<pieza>.py ──(Blender sin ventana)──> assets/environment/kit/<pieza>.glb
                                                              │ (importación de Godot)
scripts/world/kit_glb.gd  <── PaletteTuning (.tres) ──────────┘
   └─> una ArrayMesh con colores de vértice: una llamada de dibujo
```

- **Cada pieza es un script** en `tools/blender/pieces/`, con una función `build()`. Los
  ayudantes comunes, como crear la escena vacía, los materiales o la exportación, están en
  `tools/blender/kit_common.py`.
- **Los colores no viven en Blender.** Cada material de la pieza se llama como un color de
  `PaletteTuning` (`stone_light`, `stone_dark`, `ichu`, `adobe`…). Al cargarla, `KitGlb`
  pinta cada superficie con el color de la paleta y funde todo en **una sola malla** con el
  material de colores de vértice de siempre. Así:
  - cuesta una llamada de dibujo, como las piezas del kit en código, y `SectorBuilder`
    puede fundirla con las demás;
  - las paletas de noche y las de cada misión se le aplican sin tocar el archivo;
  - un material con un nombre que no está en la paleta se pinta de **magenta** y lo
    detectan las pruebas (`KitGlb.unknown_materials`).
- **Medidas:** metros, Z arriba en Blender, que es Y arriba en Godot. Las piezas siguen la
  convención del kit en código: corren por +X desde x = 0, con la base en y = 0.
- **Siempre sale lo mismo:** cada script usa una semilla fija. La pirca de prueba sale igual
  byte a byte en cada generación (comprobado con su SHA-256).

## 2. Regenerar una pieza

```bash
blender --background --factory-startup --python tools/blender/build_piece.py -- pirca_tramo
```

Escribe `assets/environment/kit/pirca_tramo.glb` y dice cuántos triángulos tiene. Después,
`godot --headless --path . --import`.

- **Lo que se guarda en el repositorio:** el script y el `.glb` (Git LFS, como el resto de
  3D), con su `.glb.import`.
- **La CI no necesita Blender:** usa el `.glb` guardado. Si cambias un script, regenera la
  pieza y sube los dos.
- **Blender usado:** 5.3.0 (snap, `/snap/bin/blender`), con su exportador glTF de serie.
  No hay addons ni dependencias nuevas.

## 3. La pieza de prueba: un tramo de pirca

`tools/blender/pieces/pirca_tramo.py`: 2 m de largo, 1 m de alto y 0,5 m de grueso; filas
de piedras irregulares, en piedra clara y oscura de la paleta; 312 triángulos.

![La pirca del kit en código (izquierda) y la de Blender (derecha), con la paleta del amanecer](../img/f12/pirca-codigo-y-blender.png)

A la izquierda, el muro de linde del kit en código (`KitWalls.boundary_wall`); a la derecha,
la pirca de Blender. Las dos usan la misma paleta y el mismo material. La de Blender **no es
todavía el arte objetivo:** solo comprueba que la tubería funciona (caras, normales,
sombras, colores y medidas). El aspecto se decide con la prueba de la tarea 3.

## 4. Pruebas

`tests/world/test_kit_glb.gd` (5 casos, grupo «Carmenca» de la CI):
- los colores salen de la paleta por el nombre del material, en una sola superficie;
- se aplican las transformaciones de los nodos;
- un material que no es de la paleta se informa y se pinta de magenta;
- la pirca de prueba solo usa colores de la paleta, y mantiene sus medidas y su
  presupuesto: 400 triángulos como máximo.

## 5. Lo que queda para la tarea 3

- **Personajes:** esta tubería sirve para piezas estáticas. Para el chanca vestido hay que
  exportar ropa pesada al esqueleto de UAL1 (pesos de hueso), y comprobar que las 43
  animaciones siguen valiendo. Es lo primero que probará la tarea 3.
- **Montaje en `SectorBuilder`:** la pieza todavía no entra en ningún nivel. Se hará con la
  casa de ichu de la tarea 3, midiendo llamadas de dibujo y FPS.
- **Colores dentro de una misma pieza:** si una pieza necesita matices (piedras más claras y
  más oscuras), hoy se hacen con dos materiales. Si hacen falta más, se puede añadir un
  matiz por vértice; se verá con las piezas reales.
