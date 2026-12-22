# F12 · La muestra del arte objetivo (semana 3, tarea 9)

**Fecha:** 2026-12-21 · **Estado:** hecha, pendiente de tu prueba de la build.

## 1. La build

- **Versión `0.4-arte-objetivo`** (`config/version` de `project.godot`). La `0.3-capitulo-1`
  publicada no cambia (`DECISIONS/0021`). Esta build no se ha publicado ni repartido.
- **Lleva todo lo de F12 junto:** Cusi, Vicaquirao y el chanca con su ropa y su cabeza
  (tarea 5), el kit de Blender en Carmenca (tarea 6), la luz del amanecer (tarea 7) y la
  interfaz con tocapus (tarea 8).
- **Exportadas las dos,** fuera del repositorio:
  - `build/muestra-0.4/linux/el-despertar-del-sol.x86_64` (81 MB);
  - `build/muestra-0.4/windows/el-despertar-del-sol.exe` (117 MB).
- **La de Linux** arranca sin errores en 20 s, sin ventana. **La de Windows** no se ha
  ejecutado: aquí no hay Windows ni Wine.

## 2. Las capturas

**La apertura,** como la ve el jugador:

![Apertura](../img/f12/muestra-apertura.jpg)

**Las primeras terrazas,** con un chanca de porra y uno de lanza:

![Combate](../img/f12/muestra-combate.jpg)

## 3. El chanca con porra

Era el resto pendiente de la tarea 5. **Ya estaba hecho:** la ropa nueva se puso en la escena
base del guerrero (`chanca_warrior.tscn`), que es el de porra, y el lancero la hereda. Los
dos salen vestidos en la captura de arriba. No hizo falta un PR aparte.

**Lo que sigue a nivel de blockout son las armas:** la porra es un cilindro con una esfera
y la lanza, dos cilindros. No estaban en la muestra (propuesta, §2). Si las quieres con el
arte objetivo, es una pieza nueva de Blender y la forma de la porra chanca pasa por el
canon; lo decides tú.

## 4. El tráiler corto

- **`build/trailer/muestra/trailer-muestra.mp4`:** 32,5 s, 1920×1080, fuera del
  repositorio.
- **Qué enseña:** el mirador al amanecer, a Vicaquirao hablando, el entrenamiento, la
  bajada por las terrazas, los primeros chancas y el título. Con la interfaz en pantalla.
- **Cómo se rehace:** `tools/trailer/make_trailer_muestra.sh`, sobre una partida del bot
  grabada en Carmenca (unos 7 min de grabación).
- **Textos:** solo el nombre del juego y los que ya salen en él. Música de Tozan (CC0),
  la misma de los tráilers anteriores.

## 5. Rendimiento

`scene_benchmark` en el equipo de referencia (Intel RPL-S, Mobile, 3D al 83 %), con el
paquete de la build exportada de Linux.

| | FPS medios | 1 % más lento | Fotogramas de más de 16,7 ms |
| --- | --- | --- | --- |
| **Recorrido entero de Carmenca** | 89 | 64 | 0,0 % |
| Mirador | 77 | 64 | 0,0 % |
| Terrazas | 76 | 62 | 0,1 % |
| Huaca | 81 | 65 | 0,0 % |
| Casas | 84 | 66 | 0,0 % |
| Paso | 121 | 77 | 0,0 % |
| **Combate en las terrazas (zona 1), 20 s** | 93 | 66 | 0,2 % |

- **Draw calls y primitivas, máximos:** 143 y 0,74 M en el recorrido; 130 y 0,70 M en el
  combate. Dentro del presupuesto (≤ 350 y ≤ 1,2 M).
- **Por encima de 60 FPS** en todos los tramos.

**Dos salvedades de la medida:**

- **No es el ejecutable exportado.** La build de lanzamiento no ejecuta el script de
  medida, así que se cargó su paquete con el Godot del editor (`--main-pack`). Los datos
  y los scripts son los exportados; el motor, no. El ejecutable de lanzamiento debería ir
  igual o mejor, pero no está medido.
- **La máquina no estaba libre.** Había otros procesos tuyos usando la CPU (carga media
  entre 4 y 12). Una primera pasada con la carga en 10 dio 73 FPS de media y 44 en el
  1 % más lento; la de la tabla se hizo con la carga en 4–6.

## 6. Pruebas

- `tests/ui`, 34 pruebas en verde; la del menú de pausa espera ahora `0.4-arte-objetivo`.
- El proyecto se importa y exporta sin errores.
- No se ha repetido la batería completa: el único cambio de código es la versión.

## 7. Lo que no se pudo verificar

- **El ejecutable exportado jugando,** en Linux y en Windows: es tu prueba.
- **Los 60 FPS con el ejecutable de lanzamiento** y con la máquina libre.
- **El tráiler,** visto entero y con sonido: revisé una hoja de fotogramas, no el vídeo.

## 8. Lo que tienes que hacer

1. **Jugar la apertura de Carmenca en la build exportada,** con el contador de FPS, y
   decir si se ve como quieres. Es el criterio de salida de F12.
2. **Ver el tráiler** y decir si vale o se recorta (es el primer recorte previsto).
3. **Decidir si las armas** entran en el arte objetivo ahora o después.

**Coste:** unas 1,3 horas de agente:

| Parte | Horas |
| --- | --- |
| Revisar la tarea, el chanca con porra y el plan | 0,3 |
| Versión y builds de Linux y Windows | 0,2 |
| Medidas (tres pasadas, con la máquina cargada) | 0,3 |
| Capturas, grabación y tráiler | 0,3 |
| Este documento | 0,2 |
