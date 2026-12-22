# F13 · La estimación revisada del arte del capítulo (tarea 11)

**Fecha:** 2026-12-22 · **Estado:** hecha. **Elegiste la B, gente y kit** (`DECISIONS/0024`).
Faltan la fase en que va y tus horas de revisión (§3). Revisa la de `F12-informe-coste.md` (§4), como pedía `DECISIONS/0023`.

**En corto:** el trabajo del agente cuesta mucho menos de lo estimado. Lo que marca el ritmo
son tus decisiones y tus partidas.

## 1. Lo que ha costado F13

Esta vez son **minutos de reloj,** sacados de las horas de los mensajes de la sesión. No
cuentan las pausas de más de 15 minutos ni el tiempo entre tu respuesta y mi turno anterior.

| Tarea | Minutos |
| --- | --- |
| 1 · Las pruebas de resistencia | 37 |
| 2 y 3 · La base de rendimiento y el canon de las armas | 39 |
| Arreglo de la luz del centro y del sol que sube (no previsto) | 47 |
| 4 · Las piezas del kit | 17 |
| 5 · Los objetos sueltos, el adoratorio y la piedra | 19 |
| 6 · El kit encendido y la luz, con tres versiones | 19 |
| 7 · Apo Mayta | 12 |
| 8 · Los tres curacas | 12 |
| 10 · Las cuatro armas | 11 |
| **Total** | **213 (unas 3 h 30 min)** |

- **Estaba estimado en 12–18 horas de agente.** Aquellas horas eran apuntes hechos a ojo al
  acabar cada tarea. Dos tareas de F12 lo confirman: la interfaz se apuntó como 1,6 h y fueron
  37 minutos; la build y el tráiler, 1,3 h y fueron 24. **No compares las cifras de F12 con
  estas.**
- **Modelar fue menos de la mitad:** 90 minutos de 213. El resto fue medir, buscar canon y
  arreglar lo que apareció.

## 2. Lo que era suposición y ya está medido

| Duda de F12 | Lo medido |
| --- | --- |
| Cuánto cuesta una variante de personaje | Unos 4 minutos por curaca, con su tocado; Apo Mayta, con una prenda nueva, 12 |
| Encender el kit en un segundo nivel, con su luz | 19 minutos en el centro, con tres versiones |
| Si haría falta detalle por distancia en la ropa | No: 223 llamadas de dibujo de 350 en el centro |
| Qué tiene cada nivel que no salga del kit | Inventariado abajo |

**Los seis niveles que faltan ya funcionan con el kit de Blender.** Lo encendí en cada uno solo
para las capturas; en el juego siguen como estaban.

![Los niveles con el kit](../img/f13/estimacion-niveles.jpg)

El decorado, contado en triángulos, sale más barato que el de código en todos:

| Nivel | Código | Blender |
| --- | --- | --- |
| Prólogo | 191 000 | 165 000 |
| Provisiones | 322 000 | 285 000 |
| Presos | 262 000 | 209 000 |
| Disputa | 180 000 | 165 000 |
| Combate | 179 000 | 157 000 |
| Susurpuquio | 157 000 | 122 000 |

**Lo que se sigue viendo del arte antiguo,** aun con el kit encendido:
- **La gente,** que es lo que más canta: cinco aspectos de hombre (comunero, comunero armado,
  guerrero leal, anciano y refugiado) y uno de mujer (la refugiada).
- **Piezas en código:** el canal, el corral y la poza del manantial, la huaca, el maíz, el
  ichu, el arbusto y la llama.

## 3. Tus horas

**No las tengo:** los huecos de las notas de F13 siguen vacíos. No las deduzco de los
mensajes, porque ese tiempo incluye ratos en que no estabas con esto.

Lo que sí consta es que F13 te pidió unas ocho decisiones, y que **la luz, Apo Mayta, los
curacas y las armas están sin jugar,** en cuatro PR abiertos. Es el trabajo que queda de
verdad en esta fase.

## 4. La estimación nueva

Minutos de reloj del agente, con los ritmos del §1:

| Parte | Cuenta | Minutos |
| --- | --- | --- |
| **Los hombres:** uno base y cuatro variantes | 12 + 4 × 4 | 28 |
| **La refugiada:** ropa de mujer, con su canon | 12 + 10 | 22 |
| **Encender y medir el kit** en seis niveles, con la luz de hoy | 6 × 5 | 30 |
| **La luz** de seis niveles, con versiones a elegir | 6 × 12 | 72 |
| **Las piezas del kit** que faltan, y la llama | 6 × 3 + 10 | 28 |
| **Lo propio de cada nivel** (manantial, presos) | sin medir | 30 |
| **Total, sin imprevistos** | | **210** |

En F13, lo que no era modelar sumó más que lo modelado. Por eso multiplico por entre 1,5 y 2,3.

## 5. Las opciones

| | **A · Todo** | **B · Gente y kit** | **C · Parar aquí** |
| --- | --- | --- | --- |
| **Qué entra** | Todo el §4 | Los seis aspectos de gente y el kit encendido en los seis niveles, con la luz de hoy | Nada más |
| **Agente** | 5–8 h | 2–3 h | 0 |
| **Decisiones tuyas** | Unas 12: seis luces, la ropa de mujer, la gente y las piezas | Unas 4: la ropa de mujer, los hombres y el visto bueno de los niveles | Ninguna |
| **Partidas tuyas** | Los seis niveles | Los seis niveles | Solo las de cerrar F13 |
| **Qué ve el jugador** | Un solo estilo, con cada luz elegida | Un solo estilo en casas, muros y gente; plantas y llamas, las de antes | El salto de estilo entre el centro y las misiones |

**Recomiendo la B, antes de la prueba de la demo (F14).** Quita casi todo el salto de estilo por
la parte más barata, y evita que los probadores juzguen gente hecha de cajas. La luz de cada
nivel puede esperar a lo que digan ellos.

**Pero primero, tu partida.** Seguir sumando arte sobre cuatro PR sin jugar encarece cualquier
corrección. Propongo este orden: juegas el centro y un combate, cerramos F13, y entonces la B.

**Decidido (2026-12-22):** la B, en `DECISIONS/0024`. **Falta decidir** si va como fase propia o
dentro de F14; con eso se cambia el GDD al cerrar F13.

## 6. Lo que no está verificado

- **Los FPS de los seis niveles con el kit:** solo he contado triángulos del decorado.
- **La ropa de mujer** no tiene ninguna pieza parecida hecha; es la partida más incierta junto
  con «lo propio de cada nivel».
- **Los ritmos** salen de una sola fase, con la tubería ya montada y personajes que comparten
  casi todo.

## 7. Un defecto encontrado de paso

**En el prólogo, el cerro del fondo flota:** entre su base y el horizonte se ve una franja de
cielo. Pasa también con el arte de hoy, no lo causa el kit. No lo he tocado, porque el prólogo
está fuera de F13; es un arreglo pequeño para cuando se entre en él.
