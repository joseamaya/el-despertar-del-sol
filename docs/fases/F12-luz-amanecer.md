# F12 · La luz del amanecer en Carmenca (semana 2, tarea 7)

**Fecha:** 2026-12-08 · **Estado:** hecha, pendiente de tu prueba en el juego.
**Elegiste la A · De frente** (2026-12-08), con el sol que sube: ahora es
`palette_amanecer_calido.tres`, la luz de Carmenca. B y C se conservan como alternativas.

## 1. Las tres versiones

Las cuatro con las mismas cámaras, arriba a la izquierda la de hoy. Las capturas fijas se
toman al segundo de cargar, con el sol todavía al principio de su subida (§3).

**Mirando al Cusco,** el plano de la apertura:

![Hacia el Cusco](../img/f12/luz-cusco.jpg)

**Las terrazas desde la salida:**

![Terrazas](../img/f12/luz-terrazas.jpg)

**Las casas:**

![Casas](../img/f12/luz-casas.jpg)

**Desde arriba:**

![Desde arriba](../img/f12/luz-alto.jpg)

| | Hoy | A · De frente | B · Rasante lateral | C · Primera luz |
| --- | --- | --- | --- | --- |
| **La idea** | — | El sol bajo detrás de los apus, hacia el Cusco: contraluz, sombras largas hacia el jugador | El sol de lado: sombras azuladas, el relieve de la pirca marcado | El sol apenas asomando, el cielo aún rosado y bruma en el valle |
| Sol: altura · rumbo | 14° · 60° | 8° · 58° | 12° · 100° | 5° · 70° |
| Sol: energía | 1,3 | 1,6 | 1,7 | 1,0 |
| Curva de tono | Filmic | AgX | AgX | AgX |
| Exposición · contraste · saturación | 1 · 1 · 1 | 1,3 · 1,1 · 1,15 | 1,3 · 1,12 · 1,18 | 1,25 · 1,05 · 1,1 |
| Brillo (glow) | No | Sí | No | Sí |
| Niebla iluminada por el sol | 0 | 0,35 | 0 | 0,5 |
| Luz de relleno | No | No | No | Sí, fría |
| El sol sube en la apertura | No | 4° | 4° | 3° |

- **El rumbo del sol:** en las tres, el sol sale entre el este-noreste y el este-sureste,
  como a la latitud del Cusco.
- **Lo que veo yo:**
  - **A** es la más cinematográfica mirando al Cusco: el sol detrás del apu central y la
    bruma encendida a su alrededor.
  - **B** es la que mejor marca la pirca y las casas, con sombras frías, pero el sol se
    queda fuera del plano de la apertura.
  - **C** es la más suave y la más cara (§4).

## 2. Qué cambia en el código

- **`PaletteTuning`, grupo «Grade»:**
  - curva de tono (Filmic, como antes, o AgX) y exposición;
  - contraste y saturación;
  - cuánto se ilumina la niebla hacia el sol (`fog_sun_scatter`).

  Todo lo admite el renderer Mobile, y con los valores por defecto la imagen queda como
  antes: las otras nueve paletas no cambian.
- **El sol que sube:** `sunrise_deg` y `sunrise_seconds` en la paleta.
  `PaletteMaterials.rise_sun` empieza el sol esos grados más abajo y lo sube hasta su altura
  en ese tiempo, 60 s, lo que dura la apertura. `SectorLevel` lo llama al montar la luz. No
  cuesta nada: la sombra del sol se dibuja en cada fotograma de todos modos.
  **Corrección (2026-12-22):** sí cuesta, unos 25 FPS mientras el sol se mueve
  (`docs/rendimiento/2026-12-base-f13.md`).
- **Un arreglo:** la luz de relleno pintaba un segundo sol, oscuro, en el cielo. Ninguna
  paleta la usaba hasta ahora; ahora solo ilumina.
- **La A pasa a `palette_amanecer_calido.tres`.** Esa paleta solo la usa Carmenca (y dos
  escenas de prueba), así que los demás niveles no cambian.
  **Corrección (2026-12-22):** no era cierto. El centro y el prólogo heredan de la escena de
  Carmenca y recibieron también esta luz (`docs/rendimiento/2026-12-base-f13.md`).
- **B y C se quedan como alternativas:** `palette_amanecer_rasante.tres` y
  `palette_primera_luz.tres`. Se pueden probar en cualquier nivel con
  `--palette=res://resources/style/palette_amanecer_rasante.tres` (`level_capture`,
  `scene_benchmark`).
- **La prueba de F11 que vigila que las paletas de día no cambien** ya no incluye la de
  Carmenca, que ahora tiene brillo a propósito; una prueba nueva comprueba la versión
  elegida.
- **`LightmapGI`: no se hace.** El escenario se construye al cargar, así que no se puede
  hornear sin cambiar el montaje, y es lo segundo de la lista de recortes.

## 3. El sol que sube

El sol empieza 3–4° más abajo y sube durante el primer minuto. A los 4 s (izquierda), con
la versión A, el sol asoma por detrás del apu central. A los 50 s (derecha) la apertura ya
ha llevado la cámara a la primera terraza y el sol está casi a su altura: la luz es más
dorada y las sombras, más cortas.

![El sol sube](../img/f12/luz-sol-sube.jpg)

## 4. Rendimiento

`scene_benchmark` en la zona 3 con los comuneros (lo más pesado de Carmenca), 20 s, en el
equipo de referencia (Intel RPL-S, Mobile, 3D al 83 %). Es la pasada más limpia de tres por
paleta: en las otras se recompilaron sombreadores (hasta 46) o el equipo iba más lento, y
salen hasta un 40 % peor en todas.

| | Hoy | A · De frente | B · Rasante | C · Primera luz |
| --- | --- | --- | --- | --- |
| FPS medios | 146 | 133 | 143 | 87 |
| 1 % más lento | 81 | 75 | 79 | 36 |
| Fotogramas de más de 16,7 ms | 0,03 % | 0,04 % | 0 % | 5 % |
| Draw calls máx. | 203 | 210 | 200 | 208 |

- **A:** unos 13 FPS menos, por el brillo. Le sobra margen.
- **B:** como hoy.
- **C:** la más lenta en las tres pasadas (87, 80 y 100 FPS medios), con el 1 % más lento por
  debajo de 60. La causa probable es la luz de relleno: una segunda luz direccional que el
  renderer Mobile suma en cada píxel. Si eliges C, la ajusto sin luz de relleno y vuelvo a
  medir.

## 5. Pruebas

`tests/world/test_palette_materials.gd`:
- **sin tocar nada,** la curva sigue en Filmic, sin ajustes ni niebla iluminada;
- **los valores nuevos** llegan al entorno;
- **sin subida, el sol no se mueve;** con ella, empieza más abajo, llega a su altura y no
  cambia de rumbo;
- **la luz de relleno** no se dibuja en el cielo;
- **las tres paletas nuevas** cargan.

**Toda la suite:** 738 pruebas, en verde salvo las dos de resistencia de siempre, que fallan
a veces con la suite entera y pasan solas. `gdlint` y `gdformat --check`, sin errores.

## 6. Lo que no se pudo verificar

- **El rendimiento es ruidoso:** de una tanda a otra, la misma paleta varía hasta un 40 %.
  Lo que se repite en las tres tandas es que C es la más lenta y que A cuesta algo por el
  brillo.
- **Una partida entera** con cada versión: solo las capturas, la apertura y la zona 3.
- **En Windows:** nada medido.
- **De noche:** las paletas de noche de las misiones no se tocan, y por defecto no cambian.

## 7. Con la A en Carmenca

`scene_benchmark` con la luz nueva ya en Carmenca:

| | Kit de Blender, luz de antes (tarea 6) | Luz A |
| --- | --- | --- |
| **Paseo entero:** FPS medios / 1 % más lento | 123 / 60 | 98 / 69 |
| Draw calls máx. · primitivas máx. | 140 · 0,74 M | 140 · 0,74 M |
| **Zona 3, dos pasadas:** FPS medios / 1 % más lento | 122 / 54 | 98 / 65 · 98 / 67 |
| Draw calls máx. · primitivas máx. | 203 · 0,84 M | 210 · 0,85 M |

- **Bajan los FPS medios,** por el brillo y por la curva AgX, pero el 1 % más lento sube y
  casi ningún fotograma pasa de 16,7 ms (0–0,1 %). Por encima de 60 FPS en todo.
- **Unos 7 draw calls más,** los de la pasada del brillo.

## 8. Lo que tienes que hacer

**Probarlo en el juego,** en Carmenca: la apertura mirando al Cusco con el sol subiendo, y si
la imagen te parece demasiado oscura o saturada en la zona de combate.

**Coste:** unas 2,3 horas de agente:

| Parte | Horas |
| --- | --- |
| Revisar la luz de hoy y el plan | 0,3 |
| Campos de la paleta, el sol que sube y el arreglo del relleno | 0,4 |
| Tres versiones con dos vueltas de exposición y saturación | 0,6 |
| Benchmark (tres tandas), pruebas y este documento | 0,7 |
| Pasar la A a Carmenca, pruebas y benchmark final | 0,3 |
