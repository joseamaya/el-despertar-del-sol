# F11 · Diseño de Susurpuquio y del final (tarea 1)

**Estado:** aprobado por el desarrollador el 2026-12-01, con las siete recomendaciones: la figura como silueta de luz (A), las tres frases, Cusi solo, «Continuar» al centro, la piedra de la guerra, las seis entradas del códice y los cambios del registro, ya hechos.

**Para qué sirve:** fijar, antes de construir, cómo termina el Capítulo I:
- la zona de Susurpuquio y el guion de la noche;
- la figura, qué dice y cómo se ve;
- qué pasa al terminar;
- la huaca nueva;
- las entradas nuevas del códice.

**Base:** GDD §9 (el cierre del capítulo), §8.4 (huacas) y §3.3 (lo sobrenatural, ambiguo);
`capitulo-1.md` §6.2 y §7; el registro («Visión de Susurpuquio», «Vicaquirao le dice a Cusi
que vaya de noche…», «Piedra de la guerra»); la lectura de esta tarea (sección 1).

## 1. Lo que dicen las crónicas

Se leyeron los textos, no resúmenes, en archive.org:
- **Molina,** *Relación de las fábulas y ritos*: edición de Jiménez del Campo y la traducción
  de Markham (1873).
- **Sarmiento,** cap. XXVII: Markham (1907) y una reedición digital en español.
- **Betanzos,** caps. VII–VIII: edición de 1880, transcrita.
- **Cieza** (*Señorío*, cap. XLV) y **Garcilaso** (cap. XXI), solo para ver las
  discrepancias.

| | Molina | Sarmiento | Betanzos |
| --- | --- | --- | --- |
| **Lugar** | «una fuente llamada Susurpuquio», camino de Sacsahuana (Xaquixaguana) | «en Susurpuquio», sin más | Un sitio sin nombre, «dos tiros de honda de la ciudad» |
| **Cuándo** | No lo dice; antes de ser señor, de viaje | «un día», con los chancas acercándose | **De noche**, varias noches; la última, la víspera del asalto |
| **Solo o acompañado** | No lo dice | No lo dice | **Solo, a propósito:** «que ninguno saliese con él» |
| **Lo que cae** | «una tabla de cristal en la misma fuente», que luego llama «espejo» | Le muestran «un espejo» con las provincias que sujetará | Nada |
| **La figura** | Muy detallada: tres rayos del colodrillo, culebras en los brazos, pumas, llauto, orejeras, traje de Inca | «una persona como Sol», en el aire | «en figura de hombre», sin más |
| **Quién dice ser** | «yo soy el Sol vuestro padre» | No lo dice (el Sol, implícito) | Viracocha Pachayachachic, el Hacedor |
| **Qué dice** | «no tengáis temor»; sujetará muchas naciones | «tornase al pueblo, porque vencería a los Chancas» | «mañana te vernán los enemigos á dar batalla, y yo te socorreré con gente» |
| **Después** | Guarda el espejo | Lleva siempre el espejo; vuelve y anima a los suyos | Vuelve y les dice que estén alegres, «no les quiso decir más» |

- **Cieza** no tiene visión: Inca Yupanqui sale a la plaza, a la piedra de la guerra, antes
  del asalto.
- **Garcilaso** cuenta otra visión, de otro príncipe (Viracocha, hijo de Yáhuar Huácac), en
  Chita y a mediodía.

**Lo que se saca de aquí:**
- **La escena del juego combina tres tradiciones:**
  - el lugar y el cristal, de Molina y Sarmiento;
  - la noche y la víspera, de Betanzos.

  El registro ya lo da como «Según los cronistas + Licencia». Está bien, pero hay que
  precisarlo (sección 8).
- **La ambigüedad Sol/Viracocha no es un invento:** Molina y Sarmiento dicen el Sol, y
  Betanzos dice Viracocha. El juego puede no decidir con las fuentes en la mano.
- **«Yo te socorreré con gente»** (Betanzos) anuncia los escuadrones desconocidos del día
  siguiente: los Pururaucas del Capítulo II. La visión de la huaca de Carmenca ya los
  anticipa.

## 2. La zona

**Susurpuquio, de noche.** Unos 60 × 90 m, la zona más pequeña del capítulo. Es la última,
sin combate y contemplativa (GDD §9).

```mermaid
flowchart LR
  E["Entrada<br/>camino desde el Cusco"] --> S["Sendero entre ichu<br/>y piedras (~1 min)"]
  S --> F["La fuente<br/>pozo de piedra bajo una peña,<br/>agua quieta"]
  F -.vista.-> C["Atrás y abajo:<br/>pocas luces del Cusco"]
  F -.vista.-> K["Al frente, en los cerros:<br/>fuegos de los chancas"]
```

- **El sendero** serpentea unos 150 m: un minuto andando, medio corriendo. El diseño decía
  2–3 min, que no cabían en 60 × 90 m. **Decidido por el desarrollador (2026-12-01):** ~1 min.
- **Dónde:** a poca distancia del Cusco, junto al camino de Xaquixaguana. Molina la pone en
  ese camino y Betanzos a «dos tiros de honda». La distancia exacta es licencia.
- **La fuente:**
  - un manantial que brota bajo una peña, en un pozo de piedra;
  - agua quieta que refleja la luna;
  - ichu y alguna queñua.

  Se reutiliza el kit: peñas, pirca e ichu. Lo nuevo es el agua (tarea 3a).
- **Lo que se ve:** atrás, abajo, unas pocas luces del Cusco medio vacío. Al frente, en los
  cerros, puntos de fuego de los chancas. Cieza, cap. XLV, los hace acampar junto a
  Carmenca; la vista es licencia.
- **La noche:** luna, cielo oscuro y niebla de distancia. Su aspecto se decide en la tarea 2.

## 3. El guion

Unos 5 minutos. Cusi va **solo**, como en Betanzos. Vicaquirao se queda en el centro: su
frase «Antes de lo que viene, ve esta noche a la fuente de Susurpuquio» ya existe (F9).

| # | Paso | Control | Qué pasa |
| --- | --- | --- | --- |
| 1 | Llegada | Sí | Rótulo «Susurpuquio». Cusi sube por el sendero; objetivo «Ve a la fuente». Viento, insectos y agua cada vez más cerca |
| 2 | La fuente | Sí (INTERACT) | Al llegar, «Rezar». Cusi se arrodilla junto al agua, como en Betanzos (reza llorando) y Sarmiento (ayuna, «en gran aflicción»). Sin palabras |
| 3 | El cristal | No (unos 40 s) | La cámara baja al agua. Cae algo brillante y el agua se ilumina por dentro. La figura aparece, de luz, de pie sobre la fuente. Habla (sección 4). Se apaga despacio |
| 4 | Coger el cristal | Sí (INTERACT) | En el fondo queda una tabla de cristal que brilla poco. «Coger el cristal». Molina: «el Ynca le tomó y guardó». Se desbloquea la entrada del códice |
| 5 | El final | No | Cusi se levanta y mira los fuegos de los chancas. Fundido a negro. Rótulos, con el estilo de cine de la intro del prólogo (`F11-hilo-narrativo.md`, P0): «Al amanecer, Uscovilca bajó por Carmenca.» y «Fin del Capítulo I». Créditos |

- **Si el jugador se aleja,** no pasa nada: no hay combate ni forma de fallar.
- **El cristal** se guarda en el códice, no en el inventario (no hay inventario). En el
  Capítulo II puede volver: Sarmiento dice que «siempre trajo consigo» el espejo.
- **El espejo que muestra las provincias** (Sarmiento) no se enseña: anticiparía el imperio,
  de capítulos futuros. Lo cuenta el códice.

## 4. La figura

**Qué dice.** Nunca dice quién es. Tres frases, cada una con su fuente:

| Frase | Fuente |
| --- | --- |
| «No temas, Cusi Yupanqui.» | Molina: lo llama por su nombre y «no tengáis temor» |
| «Mañana vendrán tus enemigos a dar batalla. Yo te socorreré con gente.» | Betanzos, cap. VIII |
| «Vuelve al Cusco. Vencerás a los chancas.» | Sarmiento, cap. XXVII |

Cusi no contesta. **Alternativa:** añadir de Molina «Sujetarás muchas naciones». No la
recomiendo, porque mira al imperio, que no es la historia de este capítulo.

**Cómo se ve.** El plan de F7 (`capitulo-1.md` §7.1) era una silueta luminosa sin rasgos.
Molina la describe con detalle, pero esos detalles (rayos, culebras, pumas) la identifican
con el Sol y rompen la ambigüedad.

| Opción | Cómo es | Lo que pasa |
| --- | --- | --- |
| **A · Silueta de luz** (recomendada) | El maniquí con material que brilla, sin rasgos ni ropa; un halo suave | Ambigua del todo. Barata: un material, sin modelo nuevo |
| B · Silueta con llauto y orejeras | Como A, con el tocado y las orejeras de un Inca | Más concreta, y sigue sin ser el Sol. Los rasgos de Inca la acercan al «yo soy el Sol vuestro padre» |
| C · La figura de Molina | Tres rayos, culebras y pumas de luz | La más fiel a una fuente, pero dice «el Sol». Pide piezas nuevas |

> **F15 (2026-12-29):** el desarrollador pidió una figura realista en lugar de la silueta de la
> opción A. Sigue sin nombre ni emblema, y la aprobó ese día; ver `F15-vision-susurpuquio.md`.

## 5. Al terminar

- **El capítulo queda hecho** en la partida guardada.
- **Después de los créditos,** se vuelve al título.
- **«Continuar» lleva al centro,** de día, con lo que quede por hacer: la tercera misión, si
  el combate se hizo antes, y la huaca. Susurpuquio ya no se ofrece.
  - **Alternativa:** que «Continuar» muestre solo «Capítulo I completado» y vuelva al título.
    Es más limpio en el tiempo de la historia, pero deja sin poder terminar lo pendiente.
- **Los créditos:** el título del juego, quién lo hace y los recursos de terceros con su
  licencia, sacados de `ASSET_SOURCES.md`. El pututu, que es CC BY, obliga a citarlo.

## 6. La huaca nueva: la piedra de la guerra

**Dónde:** en la plaza del centro, donde ya está la piedra desde F9 (#116), hoy decorativa.

- **Por qué allí:**
  - **Tiene fuente:** Cieza, cap. XLV, hace salir a Inca Yupanqui «a la plaza donde estaba
    la piedra de la guerra» antes del asalto.
  - **Se pasa por ella siempre:** cualquier orden de misiones cruza la plaza.
  - **Cuesta poco:** no hace falta escenario nuevo.
- **La ofrenda:** como la de Carmenca (coca), con la misma mejora pequeña de resistencia.
- **La visión,** en vez de las piedras de Carmenca:
  - la niebla sube en la plaza;
  - se ven filas de siluetas de guerreros con lanza larga, que bajan por una ladera;
  - se desvanecen.

  Es un presagio del asalto por Carmenca (Betanzos, cap. VIII). La lanza es la de los chancas
  (`0017`).
- **Lo que pide al código:** `HuacaRite` hoy solo sabe poner piedras. Hay que darle a la
  visión otra figura (guerrero con lanza) y otra disposición. Es un cambio pequeño, con sus
  valores en `.tres`.

## 7. El códice

Hoy tiene una sola entrada, la huaca de Carmenca, y solo se desbloquea en una huaca. La
propuesta es una entrada por cada cosa que se hace, desbloqueada al terminarla:

| Entrada | Se desbloquea | Fuente principal |
| --- | --- | --- |
| La piedra de la guerra | Ofrenda en la piedra | Cieza, *Señorío*, caps. XXXVI y XLV |
| Los depósitos de las casas | Misión A hecha | Betanzos, caps. IX y XII |
| Quilescachi | Misión B hecha | Sarmiento, cap. XXVII |
| Los que se fueron con el Inca | Misión C hecha | Betanzos, caps. VI y IX |
| Los curacas vecinos | «Ante los curacas» hecha | Betanzos, cap. VII |
| La visión de Susurpuquio | Al coger el cristal | Molina; Sarmiento, cap. XXVII; Betanzos, cap. VIII. Cuenta las tres versiones |

- **Seis entradas nuevas,** siete en total.
- **Los textos se escriben en la tarea 5,** con `canon-check`. Aquí solo se fija qué entradas
  hay y de dónde salen.
- **Lo que pide al código:** que una misión desbloquee una entrada al terminar (un campo en
  la misión). Es pequeño.

## 8. canon-check del diseño

| Afirmación | Estado | Etiqueta | Fuente / fila |
| --- | --- | --- | --- |
| De noche, la víspera del asalto | Registrada | Según los cronistas | Betanzos, cap. VIII |
| En la fuente de Susurpuquio, junto al camino de Xaquixaguana | Registrada | Según los cronistas | Molina; Sarmiento, cap. XXVII |
| Cusi va solo | **Nueva** | Según los cronistas | Betanzos, cap. VII («que ninguno saliese con él») |
| Cae una tabla de cristal en la fuente y Cusi la guarda | Registrada (precisar) | Según los cronistas | Molina («tabla de cristal», «le tomó y guardó») |
| La figura no dice quién es | Registrada | Licencia del juego | La ambigüedad (F7), ahora con fuentes: Sol en Molina, Viracocha en Betanzos |
| Las tres frases de la figura | **Nueva** | Según los cronistas | Molina, Betanzos (cap. VIII) y Sarmiento (cap. XXVII) |
| La figura, una silueta de luz | Registrada | Licencia del juego | `capitulo-1.md` §7.1 |
| Fuegos de los chancas en los cerros | **Nueva** | Licencia del juego | Apoyada en Cieza, cap. XLV (acampan junto a Carmenca) |
| La piedra de la guerra como huaca con ofrenda | **Nueva** | Licencia del juego | Apoyada en «Piedra de la guerra» (Cieza, cap. XLV) |
| La visión de la piedra: guerreros con lanza bajando una ladera | **Nueva** | Licencia del juego | Apoyada en «Defensa del Cusco» y «Armas de los chancas» |
| «Al amanecer, Uscovilca bajó por Carmenca» | Registrada | Según los cronistas | «Defensa del Cusco» (Betanzos, cap. VIII). Sarmiento lo da ya muerto («Muerte de Uscovilca»): se usa la versión de Betanzos, como en el registro |

**Resultado del `canon-check`:**
- **Errores:** ninguno.
- **Ninguna frase dice quién es la figura** (GDD §3.3, `0017`).
- **«Yo te socorreré con gente»** anuncia la ayuda sin explicarla. Sirve igual para las dos
  lecturas de los Pururaucas que el GDD deja abiertas: dioses o curacas que llegan a tiempo.
- **Los chancas** son un ejército que acampa, no monstruos (§3.5).
- **Grafías:** las del registro (Cusi Yupanqui, Uscovilca, Carmenca, Xaquixaguana).

**Corrección del registro, fila «Visión de Susurpuquio»:**
- **Lo que dice hoy:** «Viracocha como niño resplandeciente en Betanzos».
- **Lo que dice Betanzos:** «en figura de hombre». Lo del niño no está en el texto.
- **Además, conviene dejar escrito:**
  - Sarmiento pone la visión de día («un día»);
  - Molina, antes de ser señor y sin hora;
  - el espejo de Sarmiento se lo muestran, no cae al agua.

Propongo reescribir la fila así: «Lugar y cristal: Molina; lugar y espejo: Sarmiento,
cap. XXVII (de día); noche y víspera: Betanzos, cap. VIII (sin lugar ni cristal; habla
Viracocha "en figura de hombre"). Quién habla: el Sol en Molina, Viracocha en Betanzos; la
ambigüedad es licencia (F7)».

## 9. Lo que pide al código (para las tareas 3, 4 y 5)

- **Un paso de visión** en el director (o un modo del paso `RITE`):
  - la cámara fija;
  - el cristal que cae;
  - la figura que aparece, habla y se apaga.
- **La figura:** el maniquí con un material que brilla, sin sombras.
- **El agua:** un shader sencillo compatible con Mobile.
- **El final del capítulo:**
  - los rótulos;
  - los créditos;
  - el capítulo hecho en la partida;
  - «Continuar» lleva al centro.
- **`HuacaRite`** con otra figura de visión (sección 6).
- **Una entrada del códice por misión** (sección 7).
- **La noche:** la tarea 2.

Todo cabe en la semana 1 que prevé el backlog, salvo el códice y la huaca, que van en la
semana 2.

## 10. Decisiones que se te piden

1. **La figura:** A, silueta de luz (recomendada); B, con llauto y orejeras; o C, la de
   Molina.
2. **Las tres frases de la figura** (sección 4), sin «Sujetarás muchas naciones».
   Recomendadas así.
3. **Cusi va solo,** como en Betanzos. Recomendado.
4. **Después del final,** «Continuar» lleva al centro para terminar lo pendiente
   (recomendado), o solo muestra «Capítulo I completado».
5. **La huaca nueva es la piedra de la guerra,** en la plaza, con una visión de guerreros con
   lanza. Recomendado.
6. **Las seis entradas del códice** de la sección 7, una por cosa hecha. Recomendado.
7. **La corrección del registro** de la sección 8, y las cinco entradas nuevas de esa tabla.
   Recomendado.
