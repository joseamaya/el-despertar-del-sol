# F12 · Guía de estilo del arte objetivo (tarea 4)

**Fecha:** 2026-12-07 · **Estado:** **aceptada** por el desarrollador (2026-12-07), con las
recomendaciones de la sección 9. La pintura facial chanca (9.3) se decidió el mismo día:
la franja en los ojos. Queda abierta la de las orejeras de Vicaquirao (9.4).
Base: GDD §10, la prueba del reparto (`F12-prueba-reparto.md`), el canon de la ropa chanca
(`F12-canon-ropa-chanca.md`) y `DECISIONS/0020` (caras por el camino (a)).

**Qué es:** las reglas de todo lo que se modele en F12. Si una pieza las incumple, se corrige
la pieza; si una regla no sirve, se cambia aquí con tu visto bueno.

**Qué no repite:** la guía visual de F3 (`docs/guia-visual.md`) sigue valiendo para el
paisaje: la paleta del escenario, la escala, las formas de pirca, adobe e ichu, la luz y la
lista de «qué evitar». Esta guía añade lo que allí no está: los personajes, las caras, los
presupuestos y cómo se hacen las piezas de Blender.

## 1. Referencias

- **El nivel de detalle:** el de la prueba del reparto. La casa de ichu y el chanca vestido
  son la muestra de «así se ve el arte objetivo».

  ![Lo de hoy (izquierda) y la prueba (derecha)](../img/f12/prueba-reparto-general.png)

- **Los principios del GDD §10.1:** siluetas claras, colores planos, y la luz hace el
  trabajo.
- **Sin conceptos generados por IA en este borrador.** Si hacen falta para Cusi o
  Vicaquirao, solo como referencia (GDD §10.5), y se dice en la PR.

## 2. Materiales: colores planos, sin texturas

- **Un color por cara, guardado en el vértice.** No hay texturas ni mapas UV.
- **Los detalles pintados se hacen con geometría y su propio color,** no con una textura: la
  franja del borde del unku, los cordones, el dintel o los mechones del techo.
- **Las piezas del escenario** se funden en una malla con colores de vértice (`KitGlb`), es
  decir, una llamada de dibujo por pieza.
- **La ropa de un personaje,** incluidos pelo, cabeza y accesorios, va en una sola
  superficie, con sus colores en un `GarmentLook` (`.tres`).
- **Los nombres de material** son los campos de la paleta (`PaletteTuning`) en el escenario
  y las claves del `GarmentLook` en los personajes. Un nombre que no está sale magenta y lo
  detectan las pruebas.
- **El sombreado:**
  - facetado (plano) en el escenario, como el terreno;
  - facetado también en la ropa y el pelo, como en la prueba;
  - suave en el cuerpo del maniquí, que no cambia;
  - en la cabeza propia, ver la decisión 9.5.

## 3. Paleta

- **El escenario:** la de `docs/guia-visual.md` (`palette_amanecer_calido.tres`), sin
  cambios.
- **Los personajes:** solo las facciones llevan colores saturados, para que se distingan de
  un vistazo en combate (GDD §10.4).

| Quién | Prenda | Color | Origen |
| --- | --- | --- | --- |
| **Cusi** | Unku | Rojo `#9e1a14` | Su `CharacterLook` de hoy |
| | Franja del unku | Amarillo `#dba829` | Ídem |
| | Llauto | Granate oscuro `#330d0a` | Ídem |
| | Orejeras | Oro `#d9a82e` | Ídem |
| **Vicaquirao** | Unku | Ocre `#996b2e` | Su `CharacterLook` de hoy |
| | Franja | Rojo `#8c1f14` | Ídem |
| | Llauto | Casi negro `#1f140f` | Ídem |
| **Chanca** | Unku | Azul verdoso `#296b85` | Paleta, campo `chanca` |
| | Franja del unku y cordones de la banda | Lana clara `#c9b38a` y azul oscuro `#1c4f63` | `chanca_ropa.tres` |
| | Cordones de las trenzas | Azul claro `#408fa8` | Ídem |
| **Todos** | Piel | `#8c5c3d` | `CharacterLook` y `GarmentLook` |
| | Pelo | Negro `#1c1817` | `chanca_ropa.tres` |

- **Variación entre chancas:** la propongo con dos o tres tonos de piel y de franja, nunca
  cambiando el azul verdoso del unku, que es el que los identifica.

## 4. Siluetas por facción

La regla del GDD §10.5: las facciones se distinguen **por la forma**, no solo por el color.

**La prueba de la silueta:** el personaje pintado de negro contra el cielo, a unos 15 m, la
distancia de un combate. Si no se sabe quién es, la pieza no pasa. Se hace con una captura
por personaje y se guarda en `docs/img/f12/`.

| Quién | Qué lo distingue | Canon |
| --- | --- | --- |
| **Cusi** | Unku de élite con franja, pelo muy corto, llautu de cuatro colores en cuatro vueltas, orejeras de oro y champi al cinto; sin borla. La rodela redonda (huallcanca) | GDD §5.1; `HISTORICAL_REFERENCES.md`, filas de la huallcanca y de las orejeras |
| **Vicaquirao** | Más ancho y pesado que Cusi: un veterano. Llautu negro de un color, pelo hasta media oreja con canas, unku ocre | GDD §5.2; las canas, propuesta mía (sin canon) |
| **Guerrero chanca** | Siete trenzas finas con cordones, la banda de cordones en la frente y el unku azul verdoso hasta encima de la rodilla. Sin llauto ni orejeras | `F12-canon-ropa-chanca.md`, puntos 1, 2 y 5 |
| **Capitán chanca** (fuera de F12) | La piel de puma, como licencia | Punto 6 del canon |
| **Uscovilca** (fuera de F12) | Ropa de plumas y plumajes | Punto 4 del canon |

**Ni cascos ni corazas.** La protección es la rodela y la ropa (`DECISIONS/0017`).

## 5. Las caras (camino (a), `0020`)

**Cómo se hacen:**
- **La cabeza es una pieza nueva, hecha por script,** que tapa la del maniquí y se ata al
  hueso `Head`, como el pelo de la prueba.
- **Los rasgos son low poly y sencillos:**
  - una nariz en cuña, el arco de las cejas, los pómulos, el mentón y las orejas;
  - los ojos como caras planas oscuras, sin globo ocular;
  - la boca como una línea.
- **Las caras no se animan:** sin blendshapes ni parpadeo. Los diálogos son en caja de texto
  y la cámara no se acerca tanto.
- **Una cabeza base sirve para todos.** Cada personaje cambia proporciones, como la nariz,
  el mentón o las cejas, y sus colores. Vicaquirao tiene la cara más ancha y marcada, y Cusi
  la más joven.

**La pintura facial chanca:**
- El canon la quiere «inventada pero coherente» y **discreta** (punto 8), porque las trenzas
  y la banda ya separan la silueta.
- **Se pinta con caras de otro color en la malla,** no con una textura.
- La forma la decides tú (decisión 9.3), y se registra en `HISTORICAL_REFERENCES.md` como
  licencia.

**Los incas, sin pintura.**

**La prueba de la semana 1:**
- primero la cabeza del chanca, con capturas de cerca y a la distancia de combate;
- después, la de Cusi.

Si no convence, quedan los caminos (b) y (c) de `0020`.

## 6. Presupuestos

**Por personaje.** El cuerpo del maniquí tiene 13 743 triángulos y dos llamadas de dibujo, y
se queda como está.

| Qué se añade | Triángulos | Llamadas |
| --- | --- | --- |
| Ropa, pelo y tocado | ≤ 2500 (el chanca de la prueba: 1950) | Todo en 1 |
| Cabeza propia | ≤ 600 | Va en la misma superficie |
| Accesorios (orejeras, champi) | ≤ 300 cada uno | Va en la misma superficie |
| **Total añadido** | **≤ 3500** | **+1** |

**Por pieza de escenario.** Cada pieza es una llamada de dibujo, y `SectorBuilder` puede
fundirlas.

| Pieza | Triángulos | Referencia |
| --- | --- | --- |
| Pequeña: pirca de 2 m, roca, mata de ichu | ≤ 400 | Pirca de prueba: 312 |
| Mediana: terraza, escalera | ≤ 1500 | — |
| Casa | ≤ 3000 | Casa de ichu: 2764 |
| Apu de fondo | ≤ 2000 | Va sin niebla, con el tinte en el color (guía visual) |

**Por escena:**
- **El presupuesto de Carmenca (F3):** ≤ 350 llamadas de dibujo y ≤ 1,2 M primitivas por
  fotograma, a 60 FPS en build exportada en el equipo de referencia
  (`docs/rendimiento/2026-11-carmenca-proxy.md`).
- **Cómo se mide:** cada pieza nueva con `scene_benchmark` antes de darla por buena.
- **Si no cabe:** antes de quitar detalle, se ocultan las partes del cuerpo que tapa la ropa.

## 7. Cómo se hacen las piezas de Blender

Las reglas de la tubería (`F12-tuberia-blender.md`) siguen igual:
- **Un script por pieza** en `tools/blender/pieces/`, que la genera sin ventana. El `.glb`
  se guarda con Git LFS.
- **Cada pieza se puede volver a generar,** con semilla fija.
- **Cada pieza tiene pruebas:**
  - las medidas;
  - el presupuesto;
  - que los colores existen;
  - en los personajes, que la ropa se ata a los huesos del maniquí en su pose de reposo.
- **Los personajes usan el esqueleto de UAL1,** y las 43 animaciones siguen valiendo. No se
  reanima.
- **Las medidas** siguen la escala de la guía visual: una persona mide 1,8 m.

## 8. Qué evitar en los personajes

- **El aspecto «inca de postal»:** grandes tocados de oro y lujo imperial. En 1438 Cusi es
  un príncipe con pocos leales, y el Cusco es modesto (GDD §10.2).
- **Cascos, corazas y armas de metal** (`0017`).
- **Las caras:** de rasgos exagerados o caricaturescos, de estilo anime, o que hagan de los
  chancas monstruos (GDD §3.5: los chancas son un pueblo, no monstruos).
- **Los colores:** azul verdoso en los incas, y rojo o amarillo en los chancas, porque
  confunden las facciones.

## 9. Decisiones

1. **El nivel de detalle:**
   - como la prueba del reparto (**recomiendo este**);
   - más detalle, por ejemplo un techo con más capas o una ropa con pliegues;
   - menos detalle.
2. **Los tocapus de la franja del unku de Cusi:**
   - **(a)** hechos con geometría, con caras de colores. **Lo recomiendo:** mantiene «sin
     texturas»;
   - **(b)** una textura pequeña, solo para esa franja. Rompe la regla de la sección 2 y
     añade mapas UV a la tubería.
3. **La pintura facial chanca.** Te la enseño en capturas en la semana 1, y luego eliges:
   - **(a)** una franja oscura horizontal a la altura de los ojos;
   - **(b)** dos líneas verticales en cada mejilla;
   - **(c)** sin pintura en el guerrero raso; solo en capitanes, más adelante.
4. **Las orejeras de Vicaquirao.**
   - El registro dice que solo las llevan los nobles incas, Cusi y Apo Mayta (fila de la
     ropa de Apo Mayta, F9), y hoy Vicaquirao no las lleva.
   - Si es noble, podría llevarlas; mientras no lo decidas, sigue sin ellas.
5. **El sombreado de la cabeza propia:**
   - **(a)** suave, como el cuerpo del maniquí (**recomiendo este**): casa con el cuello y
     los rasgos se leen mejor con pocos triángulos;
   - **(b)** facetado, como la ropa y el escenario: más «low poly», pero con pocos
     triángulos la cara se rompe en planos.
6. **La prueba de la silueta** de la sección 4, como criterio para aceptar cada personaje.

**Decidido (2026-12-07):**
- **9.1:** el nivel de detalle de la prueba del reparto.
- **9.2:** los tocapus, con geometría (a).
- **9.5:** la cabeza, con sombreado suave (a).
- **9.6:** la prueba de la silueta es criterio para aceptar cada personaje.

**Abierto:**
- **9.3:** decidido el 2026-12-07, con las capturas de la semana 1: (a), la franja oscura a la altura de los ojos (`F12-cabeza-chanca.md`).
- **9.4:** Vicaquirao sigue sin orejeras mientras no se decida.
