# F12 · La prueba del reparto (tarea 3)

**Fecha:** 2026-12-07 · **Estado:** hecha y **decidida** por el desarrollador (2026-12-07):
el reparto vale, y para las caras se prueba el camino (a), una cabeza propia por script, en
la semana 1 (`DECISIONS/0020`). El aspecto se fija en la guía de estilo (tarea 4).
Base: `F12-backlog.md`, tarea 3; la tubería de la tarea 2 (`F12-tuberia-blender.md`) y el
canon de la tarea 1 (`F12-canon-ropa-chanca.md`).

**Qué se probó:** si el agente, con scripts de Blender sin ventana, saca piezas que mejoran
de forma clara lo de hoy sin romper el rendimiento. Las piezas son una casa con techo de
ichu y el guerrero chanca vestido según el canon aprobado. Las dos están junto a lo de hoy,
con la misma luz (paleta del amanecer).

## 1. Lo de hoy (izquierda) y la prueba (derecha)

![Casa y chancas de hoy a la izquierda; casa de ichu y chancas vestidos a la derecha](../img/f12/prueba-reparto-general.png)

| La casa de lado | El chanca, parado | El chanca, corriendo | La cabeza |
| --- | --- | --- | --- |
| ![casa](../img/f12/casa-ichu-lado.png) | ![chanca](../img/f12/chanca-de-hoy-y-vestido.png) | ![corriendo](../img/f12/chanca-corriendo.png) | ![cabeza](../img/f12/chanca-cabeza.png) |

## 2. La casa con techo de ichu

`tools/blender/pieces/casa_ichu.py` → `assets/environment/kit/casa_ichu.glb`.

- **Medidas:** las mismas que la casa del kit en código (4,5 × 3,6 m, muros de 2,2 m,
  caballete 1,7 m más arriba), así que encaja en los mismos solares.
- **Partes:**
  - zócalo de piedras en hiladas, en piedra clara y oscura;
  - muros de adobe un poco irregulares y un dintel de piedra sobre la puerta;
  - un techo de ichu grueso, de unos 34 cm, en tres capas que se solapan;
  - el borde del techo en mechones colgantes, y rollos de ichu en el caballete y en los
    bordes de los hastiales.
- **Coste:** 2764 triángulos, frente a unos 1100 de la casa en código. Una sola llamada de
  dibujo, con los colores de la paleta.

## 3. El chanca vestido

`tools/blender/pieces/chanca_ropa.py` → `assets/characters/f12/chanca_ropa.glb`, con sus
colores en `resources/characters/garments/chanca_ropa.tres` (`GarmentLook`).

- **Lo que lleva (canon aprobado):**
  - un unku de lana hasta encima de la rodilla, con una franja clara en el borde;
  - pelo negro sobre el cráneo, y siete trenzas finas: cuatro caen por delante, bajo la
    barbilla, y tres por la espalda, cada una atada con un cordón de lana;
  - una banda de cordones de lana en la frente, de dos colores.
  - La piel del cuerpo pasa del azul de hoy a un tono de piel.
- **Cómo se mueve:**
  - la ropa usa el mismo esqueleto de UAL1 y copia los pesos del cuerpo del maniquí, así
    que **las 43 animaciones siguen valiendo**;
  - debajo de la cadera, el unku se reparte entre las piernas y la pelvis, así que al
    correr no se abre entre las piernas;
  - una prueba comprueba que la ropa se ata a los huesos del maniquí en su pose de reposo.
- **Coste:** 1950 triángulos para la ropa y el pelo, en una sola llamada de dibujo, que se
  suma a las dos del cuerpo. El cuerpo sigue entero debajo de la ropa.
- **Código nuevo:**
  - `CharacterGarments` cuelga la ropa del esqueleto y la pinta con los colores del
    `GarmentLook`;
  - como `CharacterOutfit`, construye la malla una vez y la comparten todos los que la
    llevan.
- **Todavía no está en el juego:** el chanca de las misiones sigue siendo el de hoy. Eso es
  la semana 1, si el reparto vale.

## 4. Rendimiento (este equipo, sin vsync, 1280 × 720)

| Escena | FPS | Llamadas de dibujo | Primitivas |
| --- | --- | --- | --- |
| 24 chancas de hoy, corriendo | 246 | 50 | 162 000 |
| 24 chancas vestidos, corriendo | 167 | 98 | 267 000 |
| 25 casas de código | 246 | 52 | 53 000 |
| 25 casas de Blender | 210 | 52 | 138 000 |

- **Por unidad:** un chanca vestido cuesta unos 0,08 ms más por fotograma, y una casa de
  ichu unos 0,03 ms más.
- **En un combate de 3–8 chancas** son menos de 1 ms.
- **Es una escena de prueba, no un nivel.** La medida buena es la de la semana 2, con
  `scene_benchmark` en la apertura de Carmenca.
- **Si hace falta rendimiento:** ocultar las partes del cuerpo que tapa el unku ahorraría
  buena parte de lo que se añade.

## 5. Lo que sale bien y lo que no

**Bien:**
- La casa se lee como casa andina de ichu, no como bloque.
- El chanca se distingue por la silueta (trenzas, banda y unku) y no solo por el color, como
  pide el GDD §10.5.
- La ropa sigue al cuerpo en las animaciones probadas (parado, guardia de espada y
  carrera).
- Las piezas se regeneran con la misma geometría, y las pruebas vigilan medidas,
  presupuesto, colores y esqueleto.
  - La casa sale igual byte a byte.
  - En la ropa, el exportador de Blender escribe los triángulos del pelo en otro orden en
    cada generación. Son los mismos triángulos, comprobado, y no se ve en pantalla; solo
    cambia el archivo.

**Flojo:**
- **La cara.** El maniquí no tiene rasgos, y con ropa y pelo se nota más: el chanca parece
  un muñeco vestido. Es lo que la propuesta esperaba que saliera peor (§5.1), y vale para
  el chanca y, sobre todo, para Cusi y Vicaquirao.
- **Los hombros del unku** asoman un poco en punta cuando los brazos bajan.
- **El cuerpo del maniquí** se ve como maniquí en codos y rodillas (las juntas). Con un
  cuerpo propio desaparece, pero eso ya no es solo ropa.
- **El manto** no está: lo dejé para cuando se apruebe el aspecto.

## 6. Coste medido

- **Agente:** unas 3 horas en total. La casa, con dos vueltas, llevó cerca de 1 hora; el
  chanca, con dos vueltas, unas 2 horas, incluido el código para colgar la ropa y sus
  pruebas.
- **Tus horas de revisión:** apúntalas al revisar esto (propuesta §5.1); entran en el informe
  de coste de la tarea 10.

## 7. Lo que tienes que decidir

1. **Si el reparto vale** para el escenario y la ropa: el agente modela por script y tú
   diriges. Yo creo que sí.
2. **Las caras.** Hay tres caminos (propuesta §5.1):
   - **(a)** probar una cabeza propia por script: rasgos low poly sencillos (nariz, cejas,
     pómulos) y pintura facial plana. Es barato de probar y es lo que recomiendo intentar
     primero, en la semana 1;
   - **(b)** retoques a mano o un encargo;
   - **(c)** dejar las caras lisas, con mejor ropa y pelo.
3. **El aspecto,** para la guía de estilo (tarea 4): si este nivel de detalle te vale, o
   quieres más (o menos) en el techo, la ropa o los colores.
