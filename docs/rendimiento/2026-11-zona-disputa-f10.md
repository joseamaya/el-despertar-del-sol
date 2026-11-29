# Rendimiento · la misión C, el pueblo del camino (F10, tareas 7a y 7b)

**Fecha:** 2026-11-28 · **Equipo:** la GPU de referencia (Intel RPL-S, Vulkan) ·
**Renderer:** Mobile · **3D:** 83 %.

**Qué es:** el pueblo del camino de «Irse o quedarse» (`F10-diseno-misiones.md` §5). Mide
140 × 140 m, en una ladera suave:
- **La llegada, abajo:** el camino sube desde el valle hasta el pueblo.
- **La plazuela:** rodeada de casas, con un fogón y asientos. Ahí estarán el anciano que
  quiere irse y la mujer que quiere quedarse (7b).
- **Una kancha con pirca y portada,** a un lado, y casas sueltas alrededor.
- **El camino de Xaquixaguana:** sale de la plazuela cuesta arriba y se pierde en un
  collado. A su lado, fardos y cestos ya atados para el viaje, y un corral arriba.

Reutiliza las casas, las pircas y las portadas del centro. Datos en
`resources/levels/disputa_layout.tres`; escena `scenes/levels/mision_disputa.tscn`, que
hereda de Carmenca. El catálogo ya manda aquí la misión. Hasta la 7b se juega con la
secuencia provisional.

## Capturas

A la altura de los ojos de Cusi, salvo la última.

| | |
| --- | --- |
| ![Llegada](../img/f10/disputa-llegada.jpg) La llegada | ![Plazuela](../img/f10/disputa-plazuela.jpg) La plazuela |
| ![Fardos](../img/f10/disputa-fardos.jpg) Los fardos atados junto al camino | ![Camino](../img/f10/disputa-camino.jpg) El camino de Xaquixaguana |
| ![Atrás](../img/f10/disputa-atras.jpg) Desde lo alto del camino, mirando atrás | ![Plano](../img/f10/disputa-alto.jpg) Plano desde lo alto |

**El plano desde lo alto** solo sirve para ver la forma: desde ahí se ve dónde acaba la
zona, algo que Cusi no ve. Desde el pueblo, el horizonte es el collado.

**Dos ajustes tras las primeras capturas:**
- La plazuela parecía un pastizal: menos ichu y menos piedras en lo llano, como en el centro.
- El borde de abajo se cerraba en dos losas grises. Ahora el suelo sigue abierto hacia el
  valle, como en la misión A.

## Medido

Benchmark: el recorrido entero del camino (`--walk`), dos pasadas.

| | Pasada 1 | Pasada 2 |
| --- | --- | --- |
| FPS medios | 150,0 | 141,4 |
| 1 % más lento | 98 FPS | 87 FPS |
| Frames de más de 16,7 ms | 0 | 0 |
| Peor frame | 12,2 ms | 15,0 ms |
| Primitivas máx. | 0,44 M | 0,44 M |
| Draw calls máx. | 111 | 111 |

**Lo que dice:** con 19 casas cuesta lo mismo que la quebrada. Sobra margen para los tres
exploradores y la gente del pueblo de la 7b.

## La misión (7b)

**La secuencia** (`resources/slice/mision_disputa.tres`), según el diseño (§5):
1. **Llegada a la plazuela.**
2. **El anciano:** el Inca se ha ido a Caquia Xaquixaguana con los más de los pueblos; el
   que se queda, muere.
3. **La mujer:** aquí están sus chacras y sus muertos; ella no se va.
4. **Bajan tres exploradores** (dos porras y un lancero), ya lanzados contra Cusi, desde lo
   alto del pueblo. **Punto de control** en la plazuela.
5. **El anciano pregunta qué hacen,** y Cusi elige:
   - **«Quedaos y luchad conmigo»:** responde la mujer: sus hombres tomarán las armas e irán
     con él. Nadie se va.
   - **«Que se vaya quien quiera, sin reproche»:** el anciano se despide («si algún día
     volvemos, será a tu lado») y echa a andar con dos de los suyos por el camino de
     Xaquixaguana. La cámara los mira irse unos segundos. La mujer cierra: los que se quedan
     están con Cusi.
6. Se vuelve al centro.

![Gente](../img/f10/disputa-gente.jpg)
Llegando a la plazuela: la mujer (a la derecha) mira a Cusi; el anciano y los suyos, a la
izquierda y junto a los fardos, esperan.

Así se aplican las dos decisiones de la propuesta: el curaca da las gracias solo en el centro,
y la marcha se ve ya en el pueblo.

**La decisión se guarda** como flag del capítulo: `disputa_quedarse` o `disputa_irse`.
Las tareas 8 y 9 lo leen para el centro y para «Ante los curacas».

**Nuevo en el código:** `SectorPeople.start_flag` y `wait_in_view`. La gente de un sector
puede echar a andar cuando la secuencia tiene un flag (no solo al empezar un combate) y
esperar a la vista hasta entonces. El anciano y los suyos son un grupo así (`Leavers`, en
`resources/levels/disputa_leavers.tres`). El resto del pueblo, sentado o de pie por la
plazuela y junto a los fardos, está en `disputa_people.tres`.

**canon-check de los textos:**

| Afirmación | Estado | Fuente / fila |
| --- | --- | --- |
| Viracocha se ha ido a Caquia Xaquixaguana | Registrada · Según los cronistas | «Huida» |
| Con él, los más de los pueblos de alrededor | Registrada · Según los cronistas | Betanzos, cap. VI; misión C del registro |
| Un pueblo partido entre irse y quedarse | Registrada · Según los cronistas + Licencia | Misión C del registro |
| Cusi deja irse sin reproche y promete la vuelta | Registrada · Según los cronistas | «Los que se fueron vuelven» (Betanzos, cap. IX) |
| Chacras y muertos que cuidar | Sin afirmación histórica concreta | — |

No hay entradas nuevas para el registro. La grafía (Caquia Xaquixaguana, Xaquixaguana)
es la del registro.

**La partida del bot** (`--playthrough`) en la GPU de referencia, dos veces. El bot elige
siempre la primera opción, «Quedaos»; la otra rama la cubren las pruebas.

| | Partida 1 | Partida 2 |
| --- | --- | --- |
| Terminada | Sí | Sí |
| Tiempo de juego | 60 s | 62 s |
| FPS medios | 149,6 | 147,6 |
| 1 % más lento | 101 FPS | 102 FPS |
| Frames de más de 16,7 ms | 1 | 1 |
| Primitivas máx. | 0,50 M | 0,50 M |

**El frame lento** es siempre el mismo: unos 22 ms, al aparecer los tres exploradores, sin
compilar shaders. Es un solo frame y no se ha investigado.

**Es una misión corta:** el bot la hace en un minuto, y una persona que lea tardará algo
más. Es la misión de hablar; las otras dos son de recorrido.

## Sin verificar

- **Jugarla a mano.** En especial:
  - si la decisión se entiende y pesa;
  - si la marcha del anciano se ve bien;
  - si un combate tan corto basta.
- **La rama «Que se vaya quien quiera» en la GPU:** solo la han recorrido las pruebas,
  sin ventana.
- **Las llamas** del diseño no están: el corral sigue vacío.
