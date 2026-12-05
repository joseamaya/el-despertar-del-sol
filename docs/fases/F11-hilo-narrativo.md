# F11 · El hilo de la historia del Capítulo I

**Fecha:** 2026-12-01 · **Estado:** aprobado por el desarrollador el 2026-12-01: entran todos
los puentes (P1–P6), con sus textos, **después de la tarea 3b**.

**Por qué:** al jugar el capítulo entero, el desarrollador siente que no hay continuidad.
Este documento recorre el capítulo nivel por nivel con lo que el jugador **ve y lee** al
empezar y al acabar cada uno, señala los huecos y propone puentes baratos.

**De dónde sale:** de los datos del juego (secuencias `resources/slice/*.tres`, diálogos
`resources/dialogue/`, el centro y `localization/ui.csv`). No está jugado de nuevo: las
sensaciones las pone el desarrollador.

## 1. El recorrido hoy

```mermaid
flowchart TD
  P["Prólogo · La corte se va"] -->|corte en seco| C["Carmenca"]
  C -->|«Misión cumplida»| H(("Centro · el Cusco"))
  H --> A["A · Lo que se llevaron"] --> H
  H --> B["B · Los presos de Conchacalla"] --> H
  H --> D["C · Irse o quedarse"] --> H
  H -->|2 de 3| V["Ante los curacas"] --> H
  H -.->|«ve esta noche a la fuente»| S["Susurpuquio<br/>(aún no está en el juego)"]
```

| Nivel | Al empezar | Al acabar | Paso al siguiente |
| --- | --- | --- | --- |
| **Prólogo** | Tres rótulos: «Cusco, hacia 1438. Uscovilca acampa en Vilcaconga…», «El Inca Viracocha deja la ciudad…», «Muchos se van con él. Cusi Yupanqui se queda.» Objetivo: reúnete con Vicaquirao | Al llegar junto a Vicaquirao, el nivel termina. **Él no dice nada** | Carga Carmenca directamente |
| **Carmenca** | En el capítulo se saltan sus tres rótulos (repetían los del prólogo). Empieza con el diálogo de Vicaquirao en la ladera: «Mira abajo, Cusi. El Cusco despierta sin su Inca…» | Pututus: «Ya no son exploradores: es el ejército de Uscovilca.» «Mi padre dejó el Cusco. Yo no lo dejaré.» | Panel «Misión cumplida» y el centro |
| **Centro, la primera vez** | Apo Mayta: los curacas no han huido pero esperan a ver quién gana; «Habla con ellos». **Nadie presenta a Apo Mayta** | — | Cada curaca ofrece su misión en 2 frases |
| **A · Lo que se llevaron** | Solo el objetivo «Sigue el camino hasta las casas del ayllu». **El título de la misión no se ve nunca** | «Vuelve con nuestro curaca. Sabrá lo que has hecho.» | Panel y el centro: aviso de Apoyo; el curaca da las gracias si vas a hablarle |
| **B · Los presos de Conchacalla** | Solo el objetivo «Entra en la quebrada» | «Ve con nuestro curaca. Le diremos lo que has hecho.» | Igual |
| **C · Irse o quedarse** | Solo el objetivo «Sube a la plazuela del pueblo» | Según la decisión, «Nuestros hombres tomarán las armas…» o «Si algún día volvemos, será a tu lado» | Igual |
| **Centro, entre misiones** | Vicaquirao repite «Todavía son pocos los que confían en ti. Habla con los curacas», **haya 0 o 1 misiones hechas** | — | — |
| **Ante los curacas** | Objetivo y Vicaquirao: «Mira arriba. Los curacas han venido a ver de qué estamos hechos.» | Un curaca: «Vuelve al Cusco. Mandaremos a nuestra gente.» | Panel y el centro |
| **Centro, tras el combate** | Vicaquirao, si vas a hablarle: «Antes de lo que viene, ve esta noche a la fuente de Susurpuquio.» | — | **No pasa nada más:** Susurpuquio es la tarea 3b |

## 2. Los huecos

Ordenados de más a menos grave.

1. **No hay final.** El capítulo se para en el centro con una frase que manda a un sitio que
   no existe. Lo cierra la tarea 3b (Susurpuquio y el final), ya prevista.
2. **No se sabe qué pasa con el ejército chanca.** Carmenca acaba con «es el ejército de
   Uscovilca», y en la escena siguiente nadie lo menciona: el jugador hace recados durante
   tres misiones con el enemigo a las puertas. Falta una frase que diga dónde está y por qué
   aún no ataca.
3. **Las misiones empiezan sin decir dónde ni para qué.** El título («Los presos de
   Conchacalla») existe pero no se muestra nunca. Lo que la explica es lo que dijo el curaca
   en el centro, una carga antes.
4. **Del prólogo a Carmenca, corte en seco.** Vicaquirao no dice nada al encontrarle, y
   Carmenca empieza sin decir que es otro sitio.
5. **El centro no reacciona a lo que haces.** Vicaquirao dice lo mismo con 0 o con 1 misión
   hecha, y al volver del combate nadie celebra que los curacas mandan a su gente. Solo hay
   avisos de Apoyo («Apoyo: …, simpatizante»).
6. **Apo Mayta aparece sin presentación.** Es el que explica el centro, y el jugador no sabe
   quién es.
7. **No hay sensación de tiempo:** no se sabe si todo pasa en un día o en una semana. La
   estructura A tenía «Día 1, 2, 3»; la B lo perdió. El registro tampoco fija cuánto duró.
8. **La música es la misma provisional en todo el capítulo:** no marca los cambios de
   momento. Es de la tarea 6.

## 3. Puentes propuestos

Todos son textos cortos que van por `tr()` y las mismas piezas que ya existen (diálogos,
rótulos, `HubTalk`). **No se toca el texto de la `0.2-slice`** publicada: Carmenca se queda
como está.

| # | Hueco | Dónde | Texto propuesto | Coste |
| --- | --- | --- | --- | --- |
| P1 | 4 | Fin del prólogo: Vicaquirao, al encontrarle | «Ven conmigo a Carmenca. Si los chancas bajan al Cusco, bajarán por ahí.» | Bajo: un diálogo |
| P2 | 4 | Carmenca en el capítulo: un rótulo en lugar de los tres que se saltan | «Esa misma mañana, en Carmenca» | Bajo: un paso con rótulo, solo en el capítulo |
| P3 | 2, 6 | Centro, la primera vez: Vicaquirao antes de Apo Mayta | «Han acampado en los cerros, sobre Carmenca. Mientras no bajen, tenemos tiempo de buscar gente.» «Apo Mayta también se ha quedado. Escúchale.» | Bajo: dos frases en la llegada |
| P4 | 3 | Al empezar cada misión: el título como rótulo | «Lo que se llevaron», «Los presos de Conchacalla», «Irse o quedarse», «Ante los curacas» (ya existen) | Bajo-medio: mostrar el título del catálogo al empezar |
| P5 | 5 | Centro: Vicaquirao según las misiones hechas | 0: la de hoy. 1: «Uno de los curacas ya está contigo. Los otros todavía miran.» | Medio: `HubTalk` con frases según el progreso |
| P6 | 5 | Centro, al volver del combate: Apo Mayta | «Los curacas cumplen: su gente ya llega al Cusco.» | Medio: una llegada al centro tras una misión concreta |
| P7 | 1 | Susurpuquio y el final | Lo de la tarea 3b, ya aprobado | Tarea 3b |

**Lo que no propongo:**
- **Días o fechas (hueco 7):** pedirían fijar una duración que el registro no tiene. Basta
  con P3 («mientras no bajen») y con el «esta noche» que ya dice Vicaquirao.
- **Recuperar al quipucamayoc narrador:** se dejó fuera en el backlog. P1–P6 hacen su
  trabajo con personajes que ya están.

**Estimación:** P1–P4, medio día; P5 y P6, medio día más, con pruebas. Cabe en F11 como
parte de la tarea 10 («Ritmo del capítulo») o como tarea nueva antes de ella. Lo decides tú.

## 4. canon-check de los puentes

| # | Afirmación | Estado | Etiqueta | Fila del registro |
| --- | --- | --- | --- | --- |
| P1 | Vicaquirao está con Cusi | Registrada | Según los cronistas | «Huida», «Aliados» |
| P1 | Los chancas atacan el Cusco por Carmenca | Registrada | Según los cronistas | «Defensa del Cusco» (Betanzos, cap. VIII) |
| P2 | Carmenca la misma mañana del prólogo | Sin registrar | Licencia del juego | Nueva: condensa el tiempo; sin fuente |
| P3 | Los chancas acampan en los cerros sobre Carmenca **desde que llegan** | Amplía una fila | Licencia del juego apoyada en Cieza | «Fuegos de los chancas…» (Cieza, cap. XLV) habla de la víspera; esta la extiende a todo el capítulo |
| P3 | Buscar gente mientras tanto | Registrada | Licencia del juego | «Los curacas… acuden al Cusco» (Betanzos, cap. VII, mensajeros) |
| P3 | Apo Mayta se queda con Cusi | Registrada | Según los cronistas | «Huida» |
| P4 | Títulos de las misiones | Ya aprobados | Licencia del juego | Nombres fijados en `F10-diseno-misiones.md` §6 |
| P5 | Los curacas esperan a ver quién gana | Registrada | Licencia del juego | Base del Apoyo |
| P6 | Los curacas mandan gente al Cusco | Registrada | Licencia del juego | Base del Apoyo, GDD §8.2 |

- **Errores:** ninguno. No hay contradicciones ni nada que rompa §3.5.
- **Entradas propuestas** para `HISTORICAL_REFERENCES.md`, pendientes de tu OK:
  1. «Carmenca, la misma mañana del prólogo: el capítulo condensa el tiempo» (Licencia del
     juego, sin fuente).
  2. Ampliar «Fuegos de los chancas…» con «acampan en los cerros sobre Carmenca desde el
     final de Carmenca hasta el asalto» (Licencia del juego apoyada en Cieza, cap. XLV).

## 5. Decisiones

**Tomadas (2026-12-01):** todos los puentes, después de la 3b, como tarea 3c del backlog.
Las dos entradas nuevas del registro se añaden al implementarlos.

**P0 · La introducción del prólogo como cine** (decidido el 2026-12-01; hecho en la 3b, PR 2: `F11-final-capitulo.md`).

> **Cambio (2026-12-02):** al probarla, la intro sobre la ciudad se solapaba con el juego. El
> desarrollador decidió sacarla del nivel: ahora es una pantalla negra con las tres frases
> que sale al pulsar «Nueva partida», antes del prólogo. Lo que sigue es el plan original.
Hoy los tres rótulos del prólogo salen en la franja baja, la misma del diálogo, y se leen
como si alguien hablara. Pasan a ser una introducción:
1. **Pantalla negra** con «Cusco, hacia 1438» en grande y centrado, unos 3 s.
2. **Fundido a la ciudad con franjas de cine** (arriba y abajo). La cámara se mueve despacio
   y las otras dos frases salen centradas, con otra letra y sin la franja del diálogo.
3. **Fundido de vuelta a Cusi:** se van las franjas y aparece el objetivo.

- **Se mantiene:** el texto (sin `canon-check` nuevo) y que se pueda saltar.
- **Cómo:** un modo de rótulo nuevo en `SliceCaption`, centrado y con franjas, que elige cada
  paso. La `0.2-slice` publicada (Carmenca suelta) conserva la franja de siempre.
- **El mismo estilo** lo usan los rótulos del final de Susurpuquio (3b): el capítulo empieza
  y acaba igual.

Las preguntas eran:

1. **Qué puentes entran:** todos (P1–P6) o una parte. **Recomiendo todos:** son baratos,
   y P3 y P4 son los que más cambian la sensación.
2. **Los textos:** cámbialos como quieras. Las dos entradas nuevas del registro las
   decides tú.
3. **Cuándo:** antes de la 3b, después o como parte de la tarea 10. **Recomiendo después
   de la 3b:** el final es el hueco mayor, y con él en el juego se juzga mejor el resto.

## 6. Hecho

### Primera parte: el prólogo y Carmenca (2026-12-02)

**El camino hasta Vicaquirao** (petición del desarrollador: «recorre varios metros sin hacer
nada»; opción B). El paseo, de unos 135 m, ahora cuenta lo que dice la intro. Es solo contenido
(`resources/levels/prologo_people.tres`): `SectorPerson` ya sabía decir una frase al cruzarse con Cusi.
- **Tres de los que se van con la corte hablan al cruzarse con Cusi:**
  - «Se va el Inca y se va la corte. ¿Qué hacemos aquí sin él?»
  - «Nos vamos con el Inca a Caquia Xaquixaguana. Dicen que los chancas son muchos.»
  - «¿Tú no vienes, joven señor?»
- **Un anciano sentado a su puerta:** «Yo ya he visto muchas guerras. No me muevo de mi casa.»
- **Un guerrero, a unos 20 m de Vicaquirao:** «Vicaquirao te espera más adelante, señor.»
- **El ritmo de las frases:** los que se van salen repartidos por la calle, no todos junto a
  Vicaquirao. Así hay una frase cada 4–5 s, de los 2 a los 24 s, sin solaparse con el diálogo
  final. Cada frase dura 4 s (`line_time`).
- **Corregido tras la prueba del desarrollador** («no llega a encontrarse con la gente que viene
  bajando, van muy lentos»): andaban a 1,25 m/s y la frase saltaba a 12 m, antes del cruce.
  Ahora andan a 1,7 m/s (huyen) y hablan a 7 m, justo al pasar junto a Cusi. (La queja era
  de Carmenca, no del prólogo, pero este cambio también mejora el prólogo y se queda.)

**Carmenca: la familia que huye** (prueba del desarrollador: al subir por las terrazas, Cusi
no se cruzaba con los que bajaban). Salían al empezar la pelea de las terrazas desde un lado
(x = −35), a 31 m del camino y a 1,25 m/s; cuando llegaban, Cusi ya estaba arriba y nunca
los veía. Ahora (`carmenca_people.tres`):
- **Salen del camino que sube Cusi,** en la terraza que hay bajo los chancas, y bajan por él
  hasta la salida. Siguen sin estar antes de la primera pelea, como se decidió en F4.
- **Andan a 1,7 m/s.**
- **Siguen hablando a 12 m,** para que también se oiga quien espera en el mirador.
- **Con el bot:** «¡Hay chancas en las terrazas de arriba!…» sale unos 4 s después de empezar
  a subir, se cruzan con Cusi en las escaleras y después sale la segunda frase.
- **Afecta también a Carmenca suelta** en las builds futuras de la `0.2-slice`; la publicada no
  cambia. Los textos son los de siempre.

**P1:** al llegar, Vicaquirao dice «Ven conmigo a Carmenca. Si los chancas bajan al Cusco,
bajarán por ahí.» (`resources/dialogue/prologo/encuentro.tres`). Después se carga Carmenca.

**P2:** dentro del capítulo, Carmenca abre con «Al día siguiente, en Carmenca» en estilo cine
(4 s, mirando al Cusco). Es un paso con `only_if = done_prologo`: la `0.2-slice` (Carmenca
suelta) no lo ve. La entrada nueva del registro está en `HISTORICAL_REFERENCES.md`.
- **Corregido tras la prueba del desarrollador:** encima del rótulo salía el de acto, «Amanecer en
  Carmenca», también centrado, y no se leía ninguno. Ahora, si el paso que abre un acto ya
  lleva un rótulo centrado (cine o negro), ese rótulo hace de título y el de acto no sale
  (`Hud`). Carmenca suelta conserva su rótulo de acto: allí el texto va en la franja de abajo.
  `level_capture --at` deja ahora el HUD en las capturas, para que se vea lo mismo que ve
  el jugador; antes lo ocultaba y por eso el solape no salió en mis capturas.

**P2, de «la misma mañana» a «al día siguiente»** (decidido por el desarrollador, 2026-12-03).
Al ordenar el tiempo del prólogo y de Carmenca salía esto: al amanecer el ejército está en
Vilcaconga, a siete leguas (unos 35–40 km), y esa misma mañana ya suenan sus pututus en
Carmenca. Con un día entre medias:
- **Día 1, al amanecer:** la corte se va (el prólogo).
- **Día 2:** Carmenca. «El Cusco despierta sin su Inca» es la primera mañana sin él; llegan
  primero los exploradores y después el ejército.
- **Después:** el ejército acampa en los cerros (P3), las misiones (días sin fijar), la víspera
  en Susurpuquio y el asalto al amanecer siguiente.

La entrada del registro se cambió en el mismo sentido. El original de §3 y §4 queda como estaba.

**Medido con el bot, en reposo:** el prólogo pasa de 26 a 29 s; los 3 s son el diálogo de
Vicaquirao. Va a 157 FPS de media. Una persona que camina y lee tardará más.

| | |
| --- | --- |
| ![](../img/f11/prologo-camino-anciano.jpg) El anciano a su puerta | ![](../img/f11/prologo-camino-comunero.jpg) Los que se van, con su carga |
| ![](../img/f11/prologo-vicaquirao.jpg) Vicaquirao, al encontrarle | ![](../img/f11/carmenca-dia-siguiente.jpg) Carmenca en el capítulo |

**Sin verificar:**
- jugado a mano;
- si el ritmo de las frases funciona cuando la persona camina, se para o corre en sentido
  contrario: las frases salen a 12 m, en el orden en que se cruza con cada uno;
- **las partidas guardadas a mitad de Carmenca:** el paso nuevo desplaza en uno el índice de los
  pasos, así que esas partidas retoman un paso antes.

**P4 y el rótulo de los actos** (prueba del desarrollador: «Las terrazas» en el prólogo hacía
que pareciera un sitio desvinculado de Carmenca). Los rótulos de acto («Las terrazas», «El
ayllu», «El paso», «El Cusco») son los actos de Carmenca, y salían en todos los niveles.
- **Carmenca los conserva** (`SliceSequence.act_banners`).
- **Los demás niveles, dentro del capítulo,** muestran al empezar el título de su misión
  en el catálogo (P4) y después ningún rótulo de acto: «La corte se va» en el prólogo, «Lo
  que se llevaron» en la misión A, etc. Fuera del capítulo (herramientas, pruebas) no
  muestran nada.
- **Susurpuquio** ya abre con su título en estilo cine, que hace de rótulo.
- **Sin captura:** el título solo sale dentro del juego completo, y las herramientas de
  captura cargan el nivel suelto. Lo cubre una prueba (`test_chapter_route`).

### Segunda parte: el centro (2026-12-05)

- **P3:** la primera vez que Cusi llega al centro, antes de Apo Mayta, habla Vicaquirao:
  «Han acampado en los cerros, sobre Carmenca. Mientras no bajen, tenemos tiempo de buscar
  gente.» y «Apo Mayta también se ha quedado. Escúchale.» (`llegada.tres`). La ampliación
  de «Fuegos de los chancas…» queda en el registro.
- **P5:** Vicaquirao según las misiones hechas (`HubTalk.waiting_after`):
  - con ninguna, la frase de siempre;
  - con una: «Uno de los curacas ya está contigo. Los otros todavía miran.»;
  - con dos, ofrece «Ante los curacas».
- **P6:** al volver de «Ante los curacas», Apo Mayta dice una vez: «Los curacas cumplen: su
  gente ya llega al Cusco.» (`HubTalks.after_missions`).
- **Sin captura:** solo sale dentro del juego completo. Lo cubren pruebas
  (`test_hub_talks`).

**La 3c queda hecha.**
