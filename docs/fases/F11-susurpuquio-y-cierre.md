# F11 · Susurpuquio y cierre — nota de cierre

**Fechas:** 2026-12-01 – (abierta) · **Estado:** preparada; **F11 sigue abierta** por decisión del desarrollador
(2026-12-26)

## Criterio de salida (GDD §15, `DECISIONS/0019`)

«El Capítulo I se juega completo en build exportada, Windows y Linux, con su duración medida.»

| Parte | Evidencia | Estado |
| --- | --- | --- |
| Completo en Windows | El desarrollador jugó la `0.6-cusco` publicada, de «Nueva partida» a los créditos (lo dijo el 2026-12-26), con «detalles menores» | Hecho |
| Completo en Linux | El bot termina los siete niveles que juega, uno por uno, en la build. En Presos se atasca en dos de cuatro intentos | Hecho con el bot; el centro no lo juega |
| Con su duración medida | El bot: ~22–23 min. La partida de Windows **no se cronometró** | **Falta** el tiempo de una persona |

**Para cerrarla falta:** una partida cronometrada, como pide `0022`, o que el desarrollador dé por buena la medida
del bot. Y apuntar aquí los detalles menores que encontró.

**Duración:** las tareas 1–10 se hicieron entre el 1 y el 6 de diciembre, dentro de las 2 semanas estimadas. Desde
el 7 solo esperaba esa partida, en paralelo con F12–F15 (`0022`).

## Qué se hizo

| Tarea | PR | Resultado |
| --- | --- | --- |
| Backlog | #137 | `F11-backlog.md` |
| 1 · Diseño de Susurpuquio y del final | #138 | Aprobado, con cinco entradas en el registro histórico |
| 2 · La noche en el renderer Mobile | #139 | Tres paletas; elegida la clara |
| 3a · La zona de Susurpuquio | #140 | El sendero, la fuente y los fuegos chancas |
| 3b · La visión y el final | #145, #146 | El cristal, la figura de luz, rótulos, créditos y «Continuar» |
| 3c · El hilo de la historia | #141, #143, #147, #148, #150, #152 | La intro como cine y los puentes entre misiones |
| 3d · Un lugar para cada misión | #149 | Luz, hora y forma propias; maizales en el valle |
| 4 y 5 · Huaca y códice | #153 | La piedra de la guerra y siete entradas en total |
| 6 y 7 · Música y efectos nuevos | — | **Recortadas** para pagar la 3d |
| 8 · El tirón de los guerreros | #154 | De 33–40 ms a 26–30 ms |
| 9 · Deudas de F10 | #157 | Llamas en el corral y rodeo junto a paredes |
| 10 · Ritmo | #142, #155 | ~22–23 min de bot; el criterio se ajustó (`0019`) |
| 11 · Builds y mando | #155, #160 | Exportan las dos; el mando, solo revisado por código |
| 12 · Partida del desarrollador | — | Hecha en Windows; sin cronometrar |
| 13 y 13b · Pruebas con jugadores | #156, #161 | La `0.3-capitulo-1`, publicada. Sin respuestas registradas |
| Lanza para la mayoría de los chancas | #151 | `0018` |

## Verificación

En una copia limpia de `main` (`16cf114`, el juego de la `0.6-cusco`), el 2026-12-26:

- **Pruebas: 863 de 863.**
- **Lint y formato:** sin problemas en los 394 archivos versionados.
- **Importación y builds:** sin errores. Linux (126 MB) y Windows (161 MB). La de Linux arranca en headless
  sin errores.
- **CI:** en verde en #222, que es ese mismo contenido.

## Duración

Tiempos del bot en la build de la `0.6-cusco`, sin cargas:

| Parte | 0.6-cusco | F11 (05-12) |
| --- | --- | --- |
| Prólogo | 1:18 | 0:29 |
| Carmenca | 4:45 | 4:50 |
| A · Lo que se llevaron | 2:32 | 2:36 |
| B · Los presos de Conchacalla | 4:37–4:44 | 4:44 |
| C · Irse o quedarse | 1:13 | 1:09 |
| Ante los curacas | 2:04 | 2:26 |
| Susurpuquio | 1:12 | 1:26, con rótulos y créditos |
| Intro y centro (estimados) | ~4–5 min | ~4–5 min |
| **Total** | **~22–23 min** | **~22–23 min** |

Para una persona se estiman unos 28–40 min (`../rendimiento/2026-12-ritmo-f11.md`). Es un cálculo, no una medida.

## Rendimiento

Detalle en `../rendimiento/2026-12-cierre-f11.md`. De media, los ocho niveles van entre 85 y 115 FPS. En los peores
momentos, cinco bajan de 60. El centro llega a 1,22 M de primitivas, algo por encima del límite de 1,2 M.

## Decisiones de la fase

`0018` (la lanza), `0019` (la duración deja de ser requisito), `0020` (la fase de arte), `0021` (la vista previa) y
`0022` (F12 en paralelo).

## Lo aprendido

- **Un criterio que depende de una sola partida puede dejar una fase abierta semanas.** Conviene pedirla con
  fecha y con el reloj en marcha.
- **Medir pronto el ritmo sirvió:** a mitad de fase ya se vio que 90–100 min no eran posibles, y se decidió con el
  dato en vez de estirar el capítulo.
- **Que exporte no basta:** los lanceros exportados no hicieron daño desde la `0.3` hasta la `0.6` (#212).

## No verificado

- **La duración para una persona.**
- **Los detalles menores** de la partida de Windows: falta que el desarrollador los cuente.
- **El mando físico** en el capítulo entero.
- **Una partida humana entera en Linux:** solo la del bot.
- **Los FPS en Windows:** no hay ninguno apuntado.

## Pasa a la siguiente fase

- **Presos:** el bot se queda empujando a un preso. Desde ese punto se puede salir por el otro lado.
- **El centro,** a recortar un poco para volver a 1,2 M de primitivas.
- **La música provisional** y los efectos de las tareas 6 y 7.
- **La encuesta de la `0.2-slice`** (tarea 13), sin enlace ni difusión.
- **El quipucamayoc,** fuera del Capítulo I por decisión.
