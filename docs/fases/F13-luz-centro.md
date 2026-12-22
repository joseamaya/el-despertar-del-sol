# F13 · El kit encendido en el centro y su luz (tarea 6)

**Fecha:** 2026-12-22 · **Estado:** hecha, pendiente de tu prueba en el juego. **Elegiste
la B · Lateral** (2026-12-22): el centro lleva `palette_centro_lateral.tres`. A y C se
conservan como alternativas; «Hoy» es la luz anterior, `palette_amanecer_suave.tres`, que
sigue en el prólogo.

## 1. Las tres versiones

Todas con el kit de Blender y las mismas cámaras.

**La entrada, lo primero que se ve:**

![Entrada](../img/f13/luz-centro-entrada.jpg)

**La plaza, con la piedra de la guerra:**

![Piedra](../img/f13/luz-centro-huaca.jpg)

**La plaza desde el sur:**

![Plaza](../img/f13/luz-centro-plaza.jpg)

**La kancha de un curaca:**

![Kancha](../img/f13/luz-centro-kancha.jpg)

**Desde arriba:**

![Desde arriba](../img/f13/luz-centro-alto.jpg)

| | Hoy | A · Dorada | B · Lateral | C · Mañana abierta |
| --- | --- | --- | --- | --- |
| **La idea** | — | Sigue la luz de Carmenca: sol de frente al entrar, tierra muy cálida | Sol de lado, sombras frías y relieve marcado | El sol ya alto: cielo más azul y sombras cortas |
| Sol: altura · rumbo | 14° · 60° | 14° · 58° | 18° · 110° | 28° · 80° |
| Curva de tono | Filmic | AgX | AgX | AgX |
| Brillo | No | Sí | No | No |
| La piedra de la guerra | En sombra | En sombra | Al sol | Al sol |
| GPU por fotograma, mediana | 6,8 ms | 7,3 ms | 7,0 ms | 6,9 ms |

En ninguna sube el sol: así no se paga el sobrecoste de Carmenca.

**Lo que recomendé: B.** Es la que mejor enseña las piedras y los techos del kit, y la piedra
de la guerra queda al sol. En contra: el camino de entrada queda en sombra, y el sol sale más
a la izquierda que en Carmenca. C es la más clara, aunque se parece a la mañana de la misión de
combate. A es la más continua con Carmenca, pero la que menos cambia.

Los archivos son `palette_centro_dorada.tres`, `palette_centro_lateral.tres` y
`palette_centro_manana.tres`. Para ver otra en
capturas: `--palette=res://resources/style/palette_centro_manana.tres` (`level_capture`).

## 2. Rendimiento

El peor caso del Apoyo (`--support=2 --chapter-flag=disputa_quedarse`), equipo de referencia,
Mobile, 3D al 83 %, desde el proyecto. Había otros programas abiertos, con la CPU al 6–7 %.

| Andando y girando, 14 s, luz de hoy | FPS medio (2 pasadas) | 1 % bajo | Draw calls máx. | Primitivas máx. |
| --- | --- | --- | --- | --- |
| Kit de Blender | 121 · 129 | 82 · 91 | 233 | 0,86 M |
| Kit de código | 86 · 94 | 5 · 5 | 233 | 0,88 M |

| El camino, kit de Blender | FPS medio | 1 % bajo | Draw calls máx. | Primitivas máx. |
| --- | --- | --- | --- | --- |
| **B · Lateral, la elegida** | 123 · 125 | 79 · 86 | 223 | 0,84 M |
| A · Dorada | 125 · 119 | 87 · 67 | 223 | 0,84 M |

Las cuatro pasadas del camino, alternadas y con la CPU por debajo del 8 %. Otra pasada de B,
sin esperar a que la CPU estuviera libre, dio 95 FPS.

- **Cumple:** por encima de 60 FPS, sin fotogramas de más de 16,7 ms, y dentro del presupuesto
  (≤ 350 draw calls, ≤ 1,2 M primitivas).
- **La comparación entre kits no es limpia:** con el de código se compilaron 33 sombreadores
  durante la medición, con un tirón de casi 0,1 s. No tomes la diferencia como la ganancia real
  del kit.
- **La GPU por luz** se midió alternando las cuatro en turnos de 1,2 s en una misma ejecución.
- **La tarea 9** (niveles de detalle para la ropa) no hace falta por ahora: quedan unos 115
  draw calls. Se revisa tras los curacas.

## 3. Qué cambia en el código

- `centro.tscn`: la paleta. Una prueba comprueba que es la elegida y que el sol no se mueve.
- `centro_layout.tres`: `target_art`. La prueba que vigila qué niveles lo llevan ya incluye el
  centro.
- `--code-art` (`LookPreset`): enseña un nivel con el kit de código, para comparar el coste.

## 4. Lo que no se pudo verificar

- **La build exportada** a 60 FPS: se comprueba en el cierre de la fase.
- **Una partida** en el centro con el kit y esta luz.

## 5. Tu revisión

Luz elegida: B · Horas de revisión: _(apúntalas aquí)_
