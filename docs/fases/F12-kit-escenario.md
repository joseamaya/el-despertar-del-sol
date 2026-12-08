# F12 · El kit del escenario, en Carmenca (semana 2, tarea 6)

**Fecha:** 2026-12-08 · **Estado:** hecha, pendiente de tu prueba en el juego. Solo en
Carmenca, como decidiste: los demás niveles siguen con el kit de código.

## 1. Cómo se ve

**Las piezas, una a una:** a la izquierda la de código de hoy, a la derecha la de Blender.
De arriba abajo: muro de terraza, pirca de linde, rocas con guijarros y peñón, escalera y apu.

![Piezas](../img/f12/kit-piezas.jpg)

**En Carmenca, con las mismas cámaras:** a la izquierda `main`, a la derecha esta rama.
De arriba abajo: las terrazas desde la salida, las casas, los peñones del paso y la linde
con los apus al fondo.

![Carmenca](../img/f12/kit-carmenca.jpg)

- **Las terrazas y la linde:** pirca de piedra de campo, redondeada, con juntas finas y
  oscuras, piedras de cuatro tonos y algunas partidas en dos hiladas, para que no parezca
  ladrillo. La terraza lleva un remate de losas irregulares que sobresalen; la linde, una
  hilera de piedras redondas encima.
- **Las casas:** la casa de ichu de la tarea 3 (`casa_ichu.glb`) en las diez casas de
  Carmenca. Las casas cerradas o de piedra, que Carmenca no tiene, seguirían en código.
- **Rocas, guijarros y peñones:** facetas planas, como granito partido, con la cara de
  arriba más clara.
- **La escalera:** losas de dos o tres piedras por peldaño, con el canto biselado.
- **Los apus:** crestas y quebradas en vez de un cono. De lejos se nota poco: ver §6.

## 2. Qué cambia

- **Seis piezas nuevas en Blender** (`tools/blender/pieces/`), generadas por script como
  las de las tareas 2 y 3. Cada una tiene variantes:

| Pieza | Variantes | Triángulos por variante | La de código |
| --- | --- | --- | --- |
| `pirca_terraza`: módulo de 2 m × 1,6 m | 3 | 242–250 | 263 |
| `pirca_linde`: módulo de 2 m × 1 m, dos caras | 3 + 3 remates | 314–322 + 116–130 | 696 |
| `escalon`: un peldaño | 3 | 24–36 | 27 |
| `rocas`: tres tamaños y el guijarro | 4 | 30–38; guijarro 16 | 90 |
| `penon`: el peñón del paso | 1 | 126 | 270 |
| `apu`: montaña de fondo | 3 | 532 | 55 |

- **`stone.py`,** piezas comunes: la piedra de pirca (ocho esquinas biseladas al azar,
  hundidas en el muro, y el centro abombado), las hiladas que casan de un módulo al
  siguiente y la roca de facetas.
- **`KitGlb`:** un material puede mezclar dos colores de la paleta (`"stone_light|stone_dark|0.3"`)
  y un `.glb` puede guardar variantes, una por objeto.
- **`BlenderKit`,** nuevo: las mismas funciones, firmas y marcos que `KitWalls`,
  `KitBuildings` y `LowPolyTerrain`.
  - **Muros:** repite los módulos a lo largo y los estira hasta la longitud exacta. La pirca
    de linde se apila por hileras de 1 m hasta su altura, con el remate encima sin estirar.
  - **Al final,** lo funde todo en una malla por muro, como el kit de código: los draw
    calls no cambian.
- **El interruptor:** `SectorLayout.target_art`, activado solo en `carmenca_layout.tres`.
  `SectorBuilder` (terrazas, escaleras, linde, casas), `SectorDressing` (peñones, rocas,
  guijarros) y `BackdropBuilder` (apus) eligen el kit según él.
- **Sin cambios:** el ichu, el corral y el canal. El ichu ya cuesta 18 triángulos por mata
  y no había nada que ganar: me aparto del plan aquí. El corral y el canal no estaban en
  la lista.

## 3. Presupuesto

Triángulos de Carmenca entera (`main` → esta rama), sin contar personajes:

| Parte | `main` | Esta rama |
| --- | --- | --- |
| Terrazas | 91 296 | 84 074 |
| Guijarros del camino | 44 820 | 7 968 |
| Linde | 32 256 | 19 790 |
| Rocas | 15 300 | 5 508 |
| Casas | 11 512 | 27 640 |
| Escaleras | 1 776 | 1 668 |
| Peñones | 1 080 | 504 |
| Apus | 550 | 5 320 |
| **Total del kit** | **198 590** | **152 472 (−23 %)** |

Las casas y los apus cuestan más; los guijarros, la linde y las rocas lo pagan de sobra.

## 4. Rendimiento

`scene_benchmark` en el equipo de referencia (Intel RPL-S, Mobile, 3D al 83 %), en esta
rama con el kit de código (`target_art` apagado) y con el de Blender.

| | Kit de código | Kit de Blender |
| --- | --- | --- |
| **Paseo entero:** draw calls máx. | 141 | 140 |
| Primitivas máx. | 0,90 M | 0,74 M |
| FPS medios / 1 % más lento | 108 / 62 | 123 / 60 |
| **Zona 3 con los comuneros, 20 s:** draw calls máx. | 203 | 203 |
| Primitivas máx. | 1,00 M | 0,84 M |
| FPS medios / 1 % más lento | 118 / 53 | 122 / 54 |

- **Los draw calls no cambian:** cada muro sigue siendo una malla y las rocas siguen en
  MultiMesh.
- **Las primitivas bajan 0,16 M en las dos pasadas.** La zona 3 queda a 0,36 M del tope de
  1,2 M (guía §5); antes estaba a 0,2 M.
- **Los FPS,** por encima de 60 de media en todo. El 1 % más lento ronda los 55–60 FPS con
  los dos kits: lo marcan la física y los combates, no el escenario.

## 5. Pruebas

`tests/world/test_blender_kit.gd`, 12 pruebas:
- **cada pieza** usa solo colores de la paleta, tiene sus variantes y cumple su presupuesto
  de triángulos;
- **cada función de `BlenderKit`** deja la pieza en el marco de la de código: el muro de
  terraza de 0 a la longitud y con el frente a medio grosor; la linde a su altura con el
  remate; la escalera con la misma altura y el mismo fondo; las rocas y el peñón de un
  tamaño parecido; el apu de radio 1 y cima a 1;
- **las casas abiertas** son la casa de ichu y las cerradas siguen en código;
- **solo Carmenca** tiene `target_art`;
- **Carmenca entera** gasta en el kit menos triángulos que con el de código;
- **los apus** de Carmenca salen del kit de Blender.

**Toda la suite:** 733 pruebas, en verde salvo las dos de resistencia que fallan a veces con la
suite entera y pasan solas (`test_sprinting_spends_stamina_at_tuned_rate` y
`test_holding_block_blocks_and_costs_stamina`). `gdlint` y `gdformat --check`, sin errores.

## 6. Lo que no se pudo verificar y lo que queda abierto

- **Una partida entera:** solo las capturas fijas, el paseo y la zona 3 del benchmark.
- **En Windows:** nada medido.
- **La sensación de la pirca a ras de suelo:** en las piedras grandes de la hilada de abajo
  se ve a veces una pajarita oscura (las facetas del centro abombado). A distancia de juego
  no se nota; de cerca, sí.
- **Los apus:** con la bruma y a 3–5 km, el cambio casi no se ve y cuestan 4 800 triángulos
  más. Se pueden dejar en código si prefieres; también se les podría poner nieve, pero eso
  es dirección artística y no lo he tocado.
- **Los peñones** son ahora más redondos que los de código, que eran más afilados. Es
  cuestión de gusto.
- **La escalera:** cada peldaño baja 1,8 m. Con terrazas de más de 1,8 m de desnivel
  quedaría un hueco por los lados. En Carmenca todas son de 1,6 m.

## 7. Lo que tienes que hacer

**Probarlo en el juego,** en Carmenca. Fíjate en las terrazas y la linde de cerca, en las
casas y en los peñones del paso. Dime si los apus se quedan y si los peñones te gustan
redondos.

**Coste:** unas 4 horas de agente, para la estimación de la tarea 10:

| Pieza | Horas |
| --- | --- |
| Muro de terraza y `stone.py`: tres vueltas, de ladrillo a piedra de campo | 1,5 |
| Pirca de linde con su remate | 0,4 |
| Escalón, rocas con guijarro, peñón y apu, con una vuelta para rocas y apu | 0,6 |
| `BlenderKit`, el interruptor y los constructores | 0,6 |
| Pruebas, capturas, benchmark y este documento | 0,9 |
