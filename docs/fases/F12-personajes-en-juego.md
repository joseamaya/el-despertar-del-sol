# F12 · Cusi, Vicaquirao y el chanca, en el juego (semana 1, tarea 5)

**Fecha:** 2026-12-08 · **Estado:** hecha, pendiente de tu prueba en el juego. Lleva al
juego la ropa y las cabezas de `F12-cabeza-chanca.md`, `F12-caras-incas.md` y
`F12-ropa-incas.md`.

## 1. Cómo se ven

**Carmenca, al empezar:** Cusi con su escudo, Vicaquirao a la derecha y los chancas al fondo.
El de la caja gris a la derecha es un comunero, que sigue con las piezas de hoy.

![Carmenca](../img/f12/juego-carmenca.jpg)

**Un chanca de cerca,** en la escena de prueba de enemigos.

![Chanca](../img/f12/juego-chanca.jpg)

**En movimiento:** la voltereta (dos momentos), la carrera, un golpe recibido y la muerte.
- **La voltereta:** el unku se comprime.
- **La carrera:** el bajo del unku se abre entre las piernas.
- **Nada atraviesa el cuerpo** de forma que se note a velocidad de juego.

![Poses](../img/f12/juego-poses.jpg)

## 2. Qué cambia

- **`CharacterLook` puede llevar la ropa de Blender:** dos campos nuevos, el `.glb` de la ropa
  (`clothes`) y sus colores (`garments`).
  - Si los lleva, `CharacterOutfit.apply` viste con `CharacterGarments`. El `TrunkShaper` de
    Vicaquirao va incluido.
  - Si no los lleva, quita la ropa de Blender que tuviera el modelo.
- **Los aliados y el Vicaquirao del entrenamiento** se crean sobre la escena del chanca.
  - **Ahora le dan su aspecto al nodo `Outfit` de esa escena** antes de que entre en el
    árbol. Antes se vestían ellos mismos.
  - **Por qué:** si no, el `Outfit` los vestía de chanca al entrar en el árbol, encima de su
    aspecto. Lo detectó la prueba de los aliados, y ahora hay otra para el entrenamiento.
- **Cusi y Vicaquirao:** `cusi_yupanqui.tres` y `vicaquirao.tres` ya no tienen piezas, solo su
  ropa. No cambia ninguna escena: los que los visten (el jugador, `SectorNpc` en siete
  escenas y el entrenamiento) siguen usando el mismo aspecto.
- **El chanca:**
  - **Aspecto nuevo:** `resources/characters/chanca.tres`.
  - **En la escena:** un nodo `Outfit` en `chanca_warrior.tscn`, y el cuerpo deja de estar
    teñido de azul; el azul pasa a la ropa.
  - **El lancero** lo hereda.
- **El destello al recibir un golpe** cambia también las mallas con esqueleto que cuelgan del
  mismo esqueleto que el cuerpo (la ropa), no solo el cuerpo.
- **Sin cambios:** Apo Mayta, los curacas, los comuneros y los refugiados siguen con las
  piezas de hoy.

## 3. Rendimiento

`scene_benchmark` en el equipo de referencia (Intel RPL-S, Mobile, 3D al 83 %), 20 s.

| | `main` | Esta rama |
| --- | --- | --- |
| **Arena, 6 chancas peleando:** draw calls máx. | 125 | 136 |
| Primitivas máx. | 0,51 M | 0,59 M |
| FPS medios / 1 % más lento | 131 / 36 | 190 / 103 |
| **Carmenca, zona 3 con los comuneros:** draw calls máx. | 190 | 203 |
| Primitivas máx. | 0,94 M | 0,99 M |
| FPS medios / 1 % más lento | 105 / 6 | 118 / 71 |

- **Lo comparable** son los draw calls y las primitivas: unos 2 draw calls más por chanca (su
  ropa, con su sombra) y hasta 0,09 M primitivas más. La ropa no tiene niveles de detalle,
  como sí tiene el maniquí.
- **Dentro del presupuesto:** ≤ 350 draw calls y ≤ 1,2 M primitivas (guía §5). Carmenca queda
  a 0,2 M del tope de primitivas.
- **Los FPS no son comparables:** las pasadas de `main` fueron las primeras tras reimportar
  y compilaron sombreadores por el camino (un fotograma de 125 ms en Carmenca). En esta
  rama, por encima de 60 FPS en las dos escenas y casi sin fotogramas de más de 16,7 ms.

## 4. Pruebas

- **`test_character_outfit`:**
  - un aspecto con ropa la pone, con su `TrunkShaper`;
  - vestir después con un aspecto sin ropa la quita;
  - en Carmenca, Cusi y Vicaquirao llevan su ropa y el comunero sus piezas;
  - las pruebas de las piezas usan ahora a Apo Mayta.
- **`test_centro_characters`:**
  - siguen distinguiéndose por algo más que el color;
  - las orejeras de Cusi se buscan en su cabeza;
  - Vicaquirao sigue sin ellas.
- **`test_warrior_combat`:** al recibir un golpe, la ropa del chanca destella con el cuerpo.
- **`test_training_drill`:** Vicaquirao entrena con su ropa y su cuerpo ancho, no con los del
  chanca. Sin el arreglo, esta prueba falla.
- **`test_support_allies`,** sin tocar: los comuneros siguen con sus piezas.
- **Toda la suite:** en verde salvo dos pruebas de resistencia de combate
  (`test_sprinting_spends_stamina_at_tuned_rate` y `test_holding_block_blocks_and_costs_stamina`),
  que fallan a veces con la suite entera y pasan solas. No usan nada de esto.

## 5. Lo que no se pudo verificar

- **Una partida entera:** solo la apertura de Carmenca, la escena de prueba de enemigos y la
  arena.
- **Las misiones y el centro:** Vicaquirao sale en ellas con la misma pieza de código, pero no
  las he mirado una a una.
- **En Windows:** nada medido.

## 6. Lo que tienes que hacer

**Probarlo en el juego.** Fíjate sobre todo en:
- **el destello** al golpear a un chanca;
- **los aliados** de la zona 3 con las llamas liberadas: deben seguir con sus piezas;
- **Vicaquirao en el entrenamiento.**

**Coste:** unas 2,5 horas de agente, con una vuelta: los aliados y el entrenamiento.
