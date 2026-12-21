# F12 · La interfaz con tocapus (semana 3, tarea 8)

**Fecha:** 2026-12-21 · **Estado:** hecha, pendiente de tu prueba en el juego y de la
fila del canon (§5). **Elegiste cuadros** (2026-12-21); anidado y escalonado se conservan
como alternativas en `UiStyle`.

## 1. Qué cambia

El GDD §12 pide una «interfaz mínima con motivos textiles (tocapus) en vez de marcos de
fantasía medieval». Hasta hoy la interfaz era funcional, sin motivos.

- **La banda de tocapus** (`TocapuBand`): una tira de dibujos cuadrados hechos con
  rectángulos de color, sin texturas, como la faja del unku de Cusi (guía de estilo, 9.2).
- **La caja de diálogo y la de opciones:** panel oscuro de esquinas rectas con marco de
  piedra, la banda en el borde superior y el nombre de quien habla sobre una placa. La
  placa se esconde si la línea no la dice nadie (la visión de Susurpuquio).
- **Las barras:** un marco de piedra en las cuatro (vida, resistencia, y postura y vida del
  enemigo fijado) y un tocapu a la izquierda de las del jugador. El aviso de resistencia
  de F6 no cambia.
- **El título:** una banda encima del nombre y otra debajo del subtítulo.
- **Los menús** (título, pausa y ajustes): el panel lleva la banda, y los botones son
  rectos, con marco de piedra y marco dorado cuando tienen el foco.

![Título](../img/f12/interfaz-cuadros-titulo.jpg)

![Diálogo](../img/f12/interfaz-cuadros-dialogo.jpg)

![Barras](../img/f12/interfaz-cuadros-hud.jpg)

![Pausa](../img/f12/interfaz-cuadros-pausa.jpg)

Las capturas del diálogo, las barras y la pausa son de la arena de pruebas, no de Carmenca.

## 2. Las tres variantes del dibujo

De arriba abajo: **cuadros, anidado y escalonado.** A la derecha, el tocapu de las barras.

![Variantes](../img/f12/interfaz-variantes.jpg)

| | Cuadros | Anidado | Escalonado |
| --- | --- | --- | --- |
| **El dibujo** | Cuadros pequeños en diagonales de amarillo, negro y lana clara | Un cuadro dentro de otro, con un punto oscuro | Escaleras que encajan, una hacia arriba y otra vuelta |
| **De dónde sale** | De la faja del unku de Cusi, ya registrada | Forma geométrica propia | Forma geométrica propia |
| **A favor** | Repite lo que el jugador ve en Cusi | El que mejor se lee como un solo tocapu junto a las barras | El más reconocible como andino |
| **En contra** | De lejos se vuelve un punteado | El más neutro | El escalonado tiene un sentido propio en lo andino; usarlo de adorno pide más cuidado con el canon |

**Recomiendo cuadros:** no añade ningún motivo nuevo al canon, solo repite la faja de Cusi.

Cambiar de variante es un campo (`motif`) de `resources/ui/ui_style.tres`.

## 3. Cómo está hecho

| Archivo | Qué hace |
| --- | --- |
| `resources/ui/ui_style.tres` (`UiStyle`) | La variante, los colores de la banda, los de paneles y botones y las medidas |
| `scripts/ui/tocapu_motif.gd` | La geometría de cada dibujo, sin nodos; es lo que se prueba |
| `scripts/ui/tocapu_band.gd` | El control que pinta la banda con `_draw()` |
| `scripts/ui/tocapu_parts.gd` | Las piezas comunes: panel con banda, placa, marco y tocapu de las barras, botones |
| `tools/ui_capture.gd` | Las capturas de esta nota y la cuenta de draw calls |

- **Los colores** son los de Cusi en la guía de estilo (§3): rojo `#9e1a14`, amarillo
  `#dba829` y lana clara `#c9b38a`, con el negro del pelo `#1c1817`.
- **`scenes/ui/hud.tscn`:** un solo cambio a mano, el margen izquierdo de las barras
  (de 24 a 72 px), para dejar sitio al tocapu.
- **`scripts/ui/hud.gd`** queda en 326 líneas, por encima de las ~300 de AGENTS.md y por
  debajo del corte de `gdlint` (400). Ya tenía 315; partirlo es otra tarea.
- **La caja de diálogo** crece de 170 a 190 px de alto, por la banda.

## 4. Pruebas y medidas

- **Pruebas nuevas:** `tests/ui/test_tocapu_motif.gd` (4) y `tests/ui/test_tocapu_parts.gd`
  (4).
- **Batería completa:** 746 pruebas, 744 en verde a la primera. Fallaron dos de tiempos de resistencia del jugador (`test_player_defense` y `test_player_vitals`), que no tocan la interfaz; repetidas solas, sus 17 pruebas pasan. Las doy por inestables con la máquina cargada, pero no lo he comprobado en `main`.
- **`gdlint` y `gdformat --check`:** sin errores.
- **Draw calls:** 4 más con la caja de diálogo y las barras en pantalla (129 frente a 125
  en la arena), igual en las tres variantes.
- **FPS:** en la arena con 4 enemigos peleando, al 83 % de resolución en el equipo de referencia: 201 FPS de media, 99 FPS en el 1 % peor y ningún fotograma por encima de 16,7 ms. Sin medida de antes en esta tarea.

**No verificado:**

- La interfaz dentro de Carmenca y del capítulo, jugando. Las capturas son de la arena.
- La build exportada de Linux y la de Windows.
- Resoluciones distintas de 1920×1080 y el ajuste de tamaño de subtítulos, que aún no
  existe.

## 5. Lo que decides tú

1. **La variante del dibujo:** decidido, cuadros (2026-12-21).
2. **El registro en el canon.** Propongo esta fila en `HISTORICAL_REFERENCES.md`; no la he
   añadido:

   | Elemento | Etiqueta | Origen |
   | --- | --- | --- |
   | Bandas de tocapus en la interfaz (diálogos, barras, menús y título), con los colores del unku de Cusi | **Licencia del juego:** adorno de la interfaz que repite la faja del unku de Cusi; no reproduce tocapus de piezas reales. Revisar con especialista | F12, tarea 8 (`fases/F12-interfaz.md`) |

3. **Probarlo en el juego:** si la banda de la caja de diálogo distrae del texto y si el
   tocapu junto a las barras estorba en combate.

**Coste:** unas 1,6 horas de agente:

| Parte | Horas |
| --- | --- |
| Revisar la interfaz de hoy y el plan | 0,3 |
| El estilo, la banda y las piezas comunes | 0,3 |
| Aplicarla a diálogo, barras, menús y título | 0,2 |
| Pruebas, capturas de las tres variantes y medidas | 0,6 |
| Este documento | 0,2 |
