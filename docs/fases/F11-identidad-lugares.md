# F11 · Un lugar distinto para cada misión

**Fecha:** 2026-12-04 · **Estado:** propuesta, pendiente del desarrollador.

**Por qué:** al jugar, el desarrollador ve que la misión A «es el escenario de Carmenca» y
que el capítulo salta de un sitio a otro y repite cosas. Pidió, de las opciones que le di,
la **1** (que cada misión sea un lugar propio) y la **2** (un rótulo con el lugar al llegar).
La **3** (que cada misión tenga un juego propio, no solo pelear por el camino) no cabe en
F11; se deja anotada como riesgo (§5).

## 1. Lo que pasa hoy

Todos los niveles salen del mismo generador y comparten casi todo:
- **La forma:** un pasillo entre dos laderas con un camino en medio.
- **La luz:** la misma luz de amanecer de Carmenca (`palette_amanecer_calido`), en todas
  las misiones.
- **El fondo:** el de Carmenca, con el Cusco abajo, en todas las misiones.
- **Lo construido:** las mismas casas.
- **La misión A** además repite las terrazas apiladas con escaleras de Carmenca. Así se
  diseñó en F10 («una variante del kit de Carmenca, de coste S»).

Solo la misión B, la quebrada con el río, se distingue.

![](../img/f11/lugares-carmenca.jpg)
*Carmenca, para comparar.*

## 2. Lo que propongo

Cada misión, un sitio y una hora. Solo con lo que el generador ya sabe hacer: paletas de
luz, fondo y forma del terreno. Las capturas son de prototipos que ya funcionan en el
juego (izquierda, hoy; derecha, la propuesta).

| Misión | Lugar | Hora | Qué cambia |
| --- | --- | --- | --- |
| A · Lo que se llevaron | Un ayllu en el fondo del valle | Mediodía | **Sin terrazas:** llano verde que sube suave; el río a un lado; el fondo, sin el Cusco |
| B · Los presos de Conchacalla | La quebrada | Mañana fría, en sombra | Solo la luz (paleta `altura_fria`, que ya existía) |
| C · Irse o quedarse | El pueblo del camino de Xaquixaguana | Tarde, con el sol bajo | Laderas más bajas, más abierto; el fondo, sin el Cusco |
| Ante los curacas | La ladera sobre el Cusco | Mañana alta | Solo la luz. Es la única que debe ver el Cusco cerca |

**Por qué estas horas:** en A, la mujer dice que se lo llevaron al alba, así que Cusi llega
más tarde. En C, la gente tiene los fardos atados para irse al acabar el día. Ante los
curacas y la quebrada son de mañana. Susurpuquio sigue siendo la noche. Así, cada vuelta al
centro se siente como otro momento.

### A · Lo que se llevaron

![](../img/f11/lugares-a-entrada.jpg)
*La llegada a las casas del ayllu.*

![](../img/f11/lugares-a-subida.jpg)
*Antes, las terrazas de Carmenca; ahora, el valle con el río.*

![](../img/f11/lugares-a-valle.jpg)
*Mirando valle abajo, hacia el ayllu.*

- **Los porteadores siguen «cuesta arriba»,** por el valle y no por terrazas.
- **Los pasos de la misión no cambian:** los mismos puntos, peleas y fardos.
- **Opcional, unos 1 día más: maizales.** Parcelas de cultivo con su pirca baja y plantas
  de maíz, alrededor del camino. Es una pieza nueva del generador: hoy los campos solo
  existen en el fondo lejano. Es lo que más diría «ayllu del valle».

### B · Los presos de Conchacalla

![](../img/f11/lugares-b.jpg)

### C · Irse o quedarse

![](../img/f11/lugares-c.jpg)

### Ante los curacas

![](../img/f11/lugares-curacas.jpg)

## 3. El rótulo del lugar (opción 2)

Al llegar a cada misión ya sale su título (P4, PR #148). Debajo, en pequeño, saldría el
lugar:

| Misión | Rótulo propuesto |
| --- | --- |
| Prólogo | La corte se va · *El Cusco* |
| A | Lo que se llevaron · *Un ayllu en el valle del Cusco* |
| B | Los presos de Conchacalla · *Una quebrada, camino del Cusco* |
| C | Irse o quedarse · *Un pueblo del camino de Xaquixaguana* |
| Ante los curacas | Ante los curacas · *La ladera, sobre el Cusco* |

Carmenca y Susurpuquio ya tienen su rótulo de llegada y no cambian.

### canon-check de los rótulos

| Rótulo | Afirmación | Estado | Etiqueta | Fila del registro |
| --- | --- | --- | --- | --- |
| A | El ayllu está en el valle del Cusco | Registrada | Licencia del juego | «Los problemas de los tres curacas…» («un ayllu del valle») y «Carmenca en la ladera noroeste… con el valle hacia el sureste» |
| B | Una quebrada, camino del Cusco | Registrada | Licencia del juego apoyada en Sarmiento, cap. XXVII | «Misión B» (los presos guían a los chancas hasta el Cusco; la quebrada es licencia) |
| C | Un pueblo del camino de Xaquixaguana, sin nombre | Registrada | Según los cronistas + Licencia | «Misión C» (sin nombre a propósito) |
| Ante los curacas | La ladera, sobre el Cusco | Registrada | Licencia del juego | «Exploradores chancas en la ladera cerca del Cusco» |
| Prólogo | El Cusco | Registrada | Según los cronistas | «Huida» |

- **Errores:** ninguno.
- **Entradas nuevas del registro:** ninguna. Las horas del día y el paisaje de cada misión
  son dirección artística; se anotarían como una licencia más si las apruebas.

## 4. Coste y qué se recorta

| Pieza | Coste |
| --- | --- |
| La luz de cada misión: cuatro paletas, ajuste y medición de FPS | ½ día |
| A sin terrazas, con río y fondo propio; repasar pruebas, peleas y bot | ½–1 día |
| C más abierta, con fondo propio | ½ día |
| El rótulo del lugar | ½ día |
| *Opcional:* maizales en A | 1 día |

**Total:** 2–3 días, o 3–4 con los maizales.

**Se paga con** lo que el backlog ya pone primero en la lista de recortes:
- **La tarea 7 (efectos nuevos):** se quedan los de hoy.
- **Lo que quede de la tarea 6 (música):** se queda la provisional (decisión 3 del backlog).

Susurpuquio, la build y la prueba del desarrollador no se tocan.

**Sin medir todavía:** los FPS de los prototipos. Las paletas no deberían costar nada y el
fondo sin ciudad cuesta menos, pero se mide en la GPU de referencia antes de cerrarlo.

## 5. Lo que no arregla: el juego de cada misión

Las misiones siguen siendo «andar por el camino y pelear con 2–3 chancas», con lo propio de
cada una (los fardos, escoltar a los presos, la decisión) en poco tiempo. Que cada misión
tenga una mecánica propia necesita diseño y no cabe en F11.

**Propuesta:** anotarlo como riesgo para la prueba con jugadores de F12, preguntando
directamente si las misiones se sienten repetidas, y para el diseño del Capítulo II.

## 6. Decisiones que se te piden

1. **El aspecto:** la hora y el lugar de cada misión (§2). Se pueden cambiar las paletas.
2. **Los maizales en A:** sí (1 día más) o no.
3. **Los rótulos del lugar** y sus textos (§3).
4. **Qué se recorta para pagarlo:** recomiendo las tareas 7 y lo que quede de la 6.
5. **El riesgo del juego de cada misión** (§5): anotarlo para F12, o no.
