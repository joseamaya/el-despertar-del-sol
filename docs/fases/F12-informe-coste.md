# F12 · El informe de coste del arte objetivo (semana 3, tarea 10)

**Fecha:** 2026-12-21 · **Estado:** decidido (2026-12-21): **las zonas clave,** la opción
B (`DECISIONS/0023`). Faltan tus horas de revisión (§2) y lo de las armas (§6).

**Revisado en F13:** la estimación del §4 queda sustituida por `F13-estimacion.md`, con
tiempos de reloj.

**Para qué sirve:** con las horas que costó la muestra, estimar lo que costaría llevar el
arte objetivo al resto del Capítulo I, y decidir si se hace entero, solo en las zonas
clave o se sigue con el resto del plan.

## 1. Lo que costó la muestra

Horas de agente, tal como se apuntaron en la nota de cada tarea. **Son estimaciones hechas
al terminar cada una, no tiempos de reloj.**

| Tarea | Pieza | Horas | Vueltas |
| --- | --- | --- | --- |
| 1 | El canon de la ropa chanca | sin apuntar | — |
| 2 | La tubería de Blender | sin apuntar | — |
| 3 | La casa de ichu | 1,0 | 2 |
| 3 | La ropa del chanca, con el código para colgarla | 2,0 | 2 |
| 4 | La guía de estilo | sin apuntar | — |
| 5 | La cabeza del chanca | 2,0 | 4 |
| 5 | Las cabezas de Cusi y Vicaquirao | 1,5 | 2 |
| 5 | La ropa de Cusi y Vicaquirao | 3,5 | 3 |
| 5 | Los tres personajes en el juego | 2,5 | 1 |
| 6 | El kit del escenario: seis piezas y su montaje | 4,0 | 4 |
| 7 | La luz del amanecer: tres versiones y la elegida | 2,3 | 2 |
| 8 | La interfaz con tocapus | 1,6 | 0 |
| 9 | La build, las capturas y el tráiler | 1,3 | 0 |
| | **Total apuntado** | **21,7** | |

- **Sin apuntar:** las tareas 1, 2 y 4, y este informe. El total real es mayor; no lo
  invento.
- **En días:** el trabajo se hizo en tres días de sesiones (7, 8 y 21 de diciembre), frente
  a las tres semanas y pico estimadas. No hizo falta ningún recorte.

**Por tipo de pieza:**

| Tipo | Horas | Qué enseña |
| --- | --- | --- |
| Personajes (ropa, cabezas e integración) | 11,5 | Más de la mitad de lo apuntado |
| Escenario (casa y kit) | 5,0 | |
| Luz | 2,3 | |
| Interfaz | 1,6 | |
| Integración y muestra | 1,3 | |

## 2. Tus horas de revisión

**No las tengo.** Las notas de las tareas 3 y 5 te pedían apuntarlas, y en el repositorio no
hay ninguna. La propuesta (§5.1) mide el coste con las dos cifras, así que este informe
está incompleto sin ellas.

Lo que sí consta son **las decisiones que tomaste,** que es donde se fue tu tiempo:

- el canon de la ropa chanca y la guía de estilo;
- si el reparto valía, y el camino de las caras;
- la pintura facial, el pelo y el llautu, y el ancho de Vicaquirao;
- el kit solo en Carmenca, y la luz A entre tres;
- la variante del tocapu y su fila en el canon.

Dime una cifra, aunque sea aproximada, y la añado.

## 3. Lo que cuesta cada cosa

Sacado de la tabla del §1:

| Pieza | La primera | Las siguientes | Por qué baja |
| --- | --- | --- | --- |
| **Personaje** con ropa y cabeza | 4,0 (el chanca) | 2,5 (Cusi y Vicaquirao, cada uno) | La tubería, `CharacterGarments` y la cabeza base ya existen |
| **Pieza de escenario** | 1,5 (el muro de terraza) | 0,2–0,4 | `stone.py` y `KitGlb` ya existen |
| **Luz de un nivel** | 2,3, con tres versiones | sin medir | Los campos de la paleta ya existen |

**Dónde se fueron las vueltas:** en lo que se juzga a ojo. La cara del chanca (cuatro), el
muro de piedra (tres) y la silueta de Vicaquirao (tres). Lo que tenía una medida que
cumplir salió a la primera.

## 4. Lo que queda en el capítulo

**Inventario,** contado en el repositorio:

- **Niveles sin el arte objetivo:** 7 de 8. El prólogo, el centro, las cuatro misiones
  (provisiones, presos, disputa y combate) y Susurpuquio. Solo Carmenca lo tiene.
- **Personajes con las piezas de antes:** 10 aspectos. Apo Mayta, tres curacas, el
  comunero y el comunero armado, el anciano, el guerrero leal, y el refugiado y la
  refugiada.
- **Piezas del kit que siguen en código:** unas 10. La casa lejana, la huaca y la huaca
  de pie, el remate de muro, el canal, el corral, el ichu, el arbusto, el maíz y la llama;
  más las casas cerradas o de piedra, que Carmenca no tiene.
- **Armas:** la porra y la lanza, en blockout (`F12-muestra.md`, §3).

**Estimación, en horas de agente:**

| Parte | Cuenta | Horas |
| --- | --- | --- |
| **Nobles incas:** Apo Mayta y tres curacas como variantes | 2,5 + 3 × 0,5 | 4 |
| **Comuneros:** uno base y cuatro variantes | 2,5 + 4 × 0,5 | 4,5 |
| **La refugiada:** ropa de mujer, silueta nueva y canon | una pieza nueva | 3,5 |
| **Piezas del kit** que faltan | 10 × 0,3–0,6 | 5 |
| **Encender el kit en 7 niveles,** con capturas y medidas | 7 × 1 | 7 |
| **Lo propio de cada nivel** (la plaza del centro, el manantial) | sin inventariar | 4 |
| **La luz** de 7 niveles | 7 × 0,7 | 5 |
| **Las armas** | porra, lanza y las de Cusi | 2 |
| **Total** | | **35** |

**Horquilla: de 30 a 50 horas de agente,** entre 1,4 y 2,3 veces la muestra.

**De qué depende:**

- **Las variantes son una suposición.** Cuento media hora por personaje que solo cambia de
  color o de accesorio. No hay ninguna hecha todavía; si cada curaca pide su propia ropa,
  los personajes suben a unas 20 horas.
- **«Lo propio de cada nivel» no está inventariado.** No he abierto cada nivel para ver qué
  tiene que no sale del kit. Es la partida más incierta.
- **La luz de un segundo nivel no está medida.** Las 0,7 horas son mi cálculo.
- **El canon:** la ropa de mujer y la forma de la porra piden fuentes y tu decisión, como
  la ropa chanca. Ese tiempo es tuyo y no está en la tabla.
- **El rendimiento:** Carmenca queda cerca de los 60 FPS en algunos tramos
  (`F12-muestra.md`, §5). El centro, con más gente, puede pedir niveles de detalle para la
  ropa, que hoy no tiene.

**Tu parte es el cuello de botella, no la mía.** La muestra pidió unas diez decisiones
tuyas. El capítulo entero pedirá al menos otras tantas, y cada pieza espera tu prueba en
el juego.

## 5. Las tres opciones

| | **A · Todo el capítulo** | **B · Las zonas clave** | **C · Seguir con el resto** |
| --- | --- | --- | --- |
| **Qué entra** | Todo el §4 | El centro, los nobles incas, las armas y la luz de esos niveles | Nada más: se queda la muestra |
| **Horas de agente** | 30–50 | 12–18 | 0 |
| **Qué ve un jugador nuevo** | Un capítulo con un solo estilo | El arte final donde más tiempo pasa; las misiones, con el de antes | Carmenca con el arte final y el resto con el de antes |
| **Riesgo** | Tu tiempo de revisión, y retrasar la prueba con jugadores | El salto de estilo al entrar en una misión | Que la prueba de F13 juzgue el arte provisional, que es lo que `0020` quería evitar |

**La cuenta de B:** nobles incas (4), piezas del kit que pide el centro (3), encender el
centro y lo propio de él (3), su luz (1) y las armas (2), con margen.

**Recomiendo la B,** y es solo mi opinión: el alcance y las prioridades los decides tú.
- El centro es donde el jugador vuelve entre misiones, y los nobles son con quienes habla.
- Deja medido lo que hoy es suposición (una variante, un segundo nivel y su luz) antes de
  comprometer las 30–50 horas de la A.

## 6. Lo que decides tú

1. **A, B o C:** decidido, la B (2026-12-21, `DECISIONS/0023`).
2. **Tus horas de revisión** de la muestra, para completar el §2.
3. **Si las armas** entran ahora (están en A y en B) o se quedan fuera.

## 7. Lo que este informe no verifica

- Las horas del §1 son las apuntadas en cada nota, no cronometradas.
- La estimación del §4 es una extrapolación: ninguna de sus partidas está medida en un
  segundo nivel ni en una variante.
- No he abierto los siete niveles uno a uno.
