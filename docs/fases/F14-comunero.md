# F14 · El comunero (tarea 2)

**Fecha:** 2026-12-22 · **Estado:** hecho y puesto en el juego con los colores B; pendiente de que
elijas la versión. **Sin tu visto bueno no empiezo con sus cuatro variantes.**

## 1. Cómo se ve

**Arriba:** el de antes, la versión A y la B; de frente, de espaldas y andando. **Abajo:** A y B en el
centro del Cusco.

![El comunero](../img/f14/comunero.jpg)

![La cara](../img/f14/comunero-cara.jpg)

## 2. Qué lleva

| | |
| --- | --- |
| **Unku** | Liso, por encima de la rodilla, con una franja discreta en el borde |
| **Manta** | De lana, sobre los hombros, anudada en el pecho |
| **Cabeza** | Pelo negro, recto a la altura de la boca y sobre las orejas; llautu negro de tres vueltas |
| **Triángulos** | 2 164 (máximo 3 100), en una sola llamada de dibujo |

Sale en Carmenca, el centro y la disputa, y son también los presos, los que escoltas y los aliados
del combate. Todo según el canon de la tarea 1 (`F14-canon-gente.md`). Cobo no dice que la manta se
anude en el pecho: es la misma que ya llevan Vicaquirao y un curaca.

## 3. Los colores: elige una

| | A · Marrones | B · Lana clara (recomendada) |
| --- | --- | --- |
| Unku | Marrón | Gris claro cálido, borde marrón |
| Manta | Marrón oscuro | Marrón oscuro, borde claro |

- **A** es casi el color de la tierra: de lejos, el comunero se pierde en el suelo.
- **B** se lee bien a distancia y contrasta con el azul verdoso de los chancas, que importa cuando
  peleas junto a ellos. Se acerca algo al unku claro de Apo Mayta, que se distingue por el granate y
  el largo.

**Una alternativa,** si te gustan las dos: B para el comunero y A para el refugiado (tarea 3).

## 4. Además, en esta rama

- **La manta de Apo Mayta** se anuda ya en el hombro izquierdo (`F14-canon-gente.md`, B1). Los
  triángulos son los mismos, 2 844.

  ![Apo Mayta](../img/f14/apo-mayta-manta.jpg)

- **El muslo ya no atraviesa el unku al andar,** porque el del comunero tiene más vuelo. **Cusi,
  Vicaquirao y el chanca tienen todavía ese defecto,** desde F12. No los he tocado: están fuera de
  F14.

## 5. Cómo está hecho

- `tools/blender/commoner.py`: lo común a los hombres del pueblo. Cada variante será su archivo de
  medidas y uno de colores, como con los curacas.
- `head.py` tiene un corte de pelo nuevo, `straight_cut`.
- Las pruebas de los personajes hechos de piezas usan ahora un aspecto fijo
  (`tests/characters/fixtures/piece_look.tres`), porque los del juego irán pasando a Blender.

## 6. Lo que no se pudo verificar

- **Una partida.** Lo he visto en capturas: hablando, andando y arrodillado en el centro, y en una prueba
  aparte sentado, corriendo, atacando y caído. No lo he visto en un combate ni en la misión de los presos.
- **Los FPS** se miden en la tarea 5, con toda la gente.

## 7. Tu revisión

Versión elegida: _(A o B)_ · Horas de revisión: _(apúntalas aquí)_
