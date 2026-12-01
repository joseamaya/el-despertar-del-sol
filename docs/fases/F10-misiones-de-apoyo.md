# F10 · Las misiones de Apoyo — nota de cierre

**Fechas:** 2026-11-27 – 2026-11-30 · **Estado:** cerrada

El desarrollador la dio por cumplida el 2026-12-01.

## Criterio de salida (GDD §15, `docs/capitulo-1.md` §8)

«Las 3 misiones se juegan en cualquier orden; el Apoyo cambia el centro y el combate
visible», y lo prueba el desarrollador:

- **El desarrollador jugó el capítulo entero** el 2026-11-30: «ya jugué todo bien».
- **En cualquier orden:** lo cubre además una prueba que juega los 6 órdenes, con
  «Continuar» entre misiones (#134), y una partida con los niveles reales (provisiones →
  presos → combate → disputa).
- **El Apoyo cambia el centro:** vuelve gente a cada kancha, aparecen hombres armados con
  Aliado y el pueblo del camino sigue la decisión de la misión C (#131).
- **El Apoyo cambia el combate visible:** los curacas que apoyan miran desde el rellano y
  sus hombres pelean junto a Cusi (#133).
- **Duración:** 4 días de las 3 semanas estimadas. No hubo que recortar.

## Qué se hizo

| Tarea | PR | Resultado |
| --- | --- | --- |
| Backlog | #120 | `F10-backlog.md` |
| 1 · Sitio en el centro | #121 | De 1,18 M a 0,85 M primitivas y de 293 a 203 draw calls: maniquí con LOD, casas de fondo baratas y ropa en una malla |
| 2 · Diseño de las misiones | #122 | `F10-diseno-misiones.md`: nombres definitivos y la decisión de la misión C; 4 entradas en el registro |
| 3 · Ida y vuelta | #123 | Del centro a cada misión y de vuelta junto al curaca, con el Apoyo sumado y guardado; «Volver al centro» en la pausa; avisos que no se pisan |
| 4 · Misión A, «Lo que se llevaron» | #124, #125 | Ladera con depósitos, la mujer y el anciano, tres combates y los fardos (`PickupProps`) |
| 5 · Paso `ESCORT` | #126 | `EscortParty` y `Prisoner`: siguen a Cusi, se agachan en combate y, si cae uno, se repite |
| 6 · Misión B, «Los presos de Conchacalla» | #127, #128 | Quebrada con campamento, tres presos, dos escoltas y una emboscada. De paso, el navmesh cubre el largo entero de todos los niveles |
| 7 · Misión C, «Irse o quedarse» | #129, #130 | Pueblo del camino, la disputa y la decisión, guardada como flag del capítulo |
| 8 · El Apoyo en el centro | #131 | Gente según el Apoyo y la decisión (`SectorPerson` condicionado); hombres armados con porra |
| 9 · «Ante los curacas» | #132, #133 | Ladera nueva, dos combates, curacas que miran y aliados por grupos (`SupportAllyGroup`). Arreglado: A–C heredaban a los comuneros de Carmenca |
| 10 · Orden libre y guardado | #134 | Los 6 órdenes con «Continuar»; ningún fallo encontrado |
| 11 · Deudas pequeñas de F9 | #135 | Quien camina rodea a Cusi tras 1,5 s; fuera las 7 aserciones de `LockOnController` |
| 12 · Prueba del desarrollador | — | Capítulo entero jugado y bien (2026-11-30) |
| 13 · Prueba de la `0.2-slice` | — | **No ha empezado:** pasa a F11 por decisión del desarrollador |
| 14 · Cierre | este PR | Esta nota |

## Verificación

En la rama `docs/cierre-f10` sobre `main` `1093c11`, el 2026-11-30:
- **Importación** en headless: correcta.
- **Pruebas:** 653 de 653 en verde (en F9 eran 552). La salida ya no tiene aserciones de
  `LockOnController`.
- **Lint y formato:** sin problemas en los archivos versionados.
- **Builds:** Linux y Windows exportados. El de Linux arranca en headless sin errores.
- **CI de `main`:** en verde en el merge de #135.

## Rendimiento

Detalle en `docs/rendimiento/2026-11-cierre-f10.md`.

| Escena | FPS medio | Primitivas máx. | Draw calls máx. |
| --- | --- | --- | --- |
| Centro, peor caso del Apoyo, girando | 113,2 | 0,87 M | 230 |
| Centro, peor caso del Apoyo, camino | 115,2 | 0,84 M | 220 |
| Prólogo | 149,4 | 0,31 M | 87 |
| Carmenca, partida completa | 121–126 | 0,96 M | 174 |
| A · «Lo que se llevaron» | 122,5 | 0,82 M | 163 |
| B · «Los presos de Conchacalla» | 135,8 | 0,54 M | 129 |
| C · «Irse o quedarse» | 141,2 | 0,50 M | 160 |
| «Ante los curacas», 5 aliados | 153,5 | 0,59 M | 169 |

- **Todo pasa de 60 FPS con margen** y nada pasa de 1,2 M primitivas.
- **El centro con toda la gente del Apoyo va mejor que al cerrar F9 sin ella** (92,5 FPS y
  1,19 M entonces).
- **La carga del centro dentro del capítulo,** medida en la tarea 3: unos 2,5 s.
- **Con la máquina cargada salen tirones de 90–176 ms** que en reposo no aparecen.

## Decisiones de la fase

Ninguna nueva en `docs/DECISIONS/`. Las del backlog y las del diseño:
- **Del backlog:**
  - F10 empezó sin la prueba de la 0.2;
  - la misión A es de provisiones, no de llamas;
  - primero se hizo sitio en el centro.
- **Del diseño:**
  - los nombres de las misiones, los ayllus y los curacas;
  - las dos opciones de la misión C, sin opción mala;
  - el punto de control de la misión B.
- **Por el camino:**
  - zona nueva para el combate visible, no la ladera de Carmenca;
  - los aliados: 1 del valle, 1 quilescachi, 2 o 1 del camino según la decisión, 1 de
    Carmenca;
  - el curaca que habla al final;
  - los hombres de los curacas llevan porra, no lanza (`canon-check`);
  - la tercera misión hecha después del combate deja a su ayllu en Simpatizante, como hoy.
- **Registro histórico:** 4 entradas nuevas (tarea 2). Los textos de las tareas 4–9 pasaron
  `canon-check` sin entradas nuevas.

## Lo aprendido

- **Diseñar antes de construir ahorró la fase.** El documento de la tarea 2, con guion,
  enemigos y textos, dejó cada misión en dos PR (zona y misión) sin vueltas.
- **Hacer sitio primero funcionó.** La tarea 1 bajó el centro a 0,85 M, y la gente del
  Apoyo cupo después con 0,02 M de coste.
- **Las pruebas que juegan encuentran fallos de diseño, no solo de código.** Los comuneros
  heredados de Carmenca en las misiones A–C y el caminante que iba de un lado a otro al
  rodear a Cusi los destaparon pruebas, no la lectura del código.
- **Medir con la máquina en reposo.** La tanda del cierre, justo después de las pruebas y los
  builds, dio tirones de hasta 176 ms que en reposo no están. Hay que esperar o repetir.
- **Un bot que no puede morir no dice si una misión es justa.** Las sensaciones (la
  emboscada, la escolta, los aliados) solo las juzga el desarrollador jugando.

## No verificado

- **Windows y mando:** las misiones no se han jugado así.
- **Si el desarrollador jugó la build exportada** o el editor.
- **Todas las ramas jugando:** el desarrollador jugó una partida; las otras (los demás
  órdenes, la otra decisión de C, sin liberar las llamas) solo las cubren las pruebas.
- **La vista del centro con las tres kanchas a la vez** no se ha medido.
- **El rodeo de los caminantes junto a paredes:** no tiene en cuenta las pircas.

## Pasa a F11 · Susurpuquio y cierre

1. **La prueba de la `0.2-slice`:** falta el enlace de la encuesta y la difusión. La
   cláusula de `0016` sigue sin revisar, por decisión del desarrollador.
2. **El tirón al empezar los combates:** unos 32 ms en el primero del combate visible (8
   guerreros a la vez) y 20–30 ms en otros. Es crear los guerreros; no se ha investigado.
3. **La tercera misión después del combate visible** deja a su ayllu en Simpatizante. Si se
   quiere que suba a Aliado, es un cambio del Apoyo.
4. **Las llamas del corral** de la misión C no están: el corral sigue vacío.
5. **El rodeo de los caminantes** atraviesa paredes si el paso es muy estrecho.
6. **Las misiones A, B y el combate, 6–10 % más lentas** que en sus tareas en la tanda
   cargada del cierre: repetir en reposo al empezar F11.
7. **Canon pendiente,** de F9 sin cambios:
   - lo de F7: Betanzos en la edición de Martín Rubio, Bauer y otros (2010), Guamán Poma y el
     nombre del quipucamayoc;
   - lo que no se pudo leer en F9: la segunda parte de Betanzos, Molina, Pedro Pizarro y Polo
     de Ondegardo;
   - revisar con especialista las citas OCR de F9 y las de la tarea 2.
8. **Lo de F11 que ya estaba fuera del alcance de F10:** Susurpuquio, el quipucamayoc, las
   huacas nuevas, el códice nuevo, la música y los ambientes.
9. **Deudas de F6 y anteriores**, sin cambios: «Pasa a F7» de `F6-ajuste-del-combate.md`.
