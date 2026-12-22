# F13 · Apo Mayta (tarea 7)

**Fecha:** 2026-12-22 · **Estado:** hecho, pendiente de tu prueba en el juego. **Elegiste
los colores B, lana y granate** (2026-12-22). Las dos filas del registro (§3),
añadidas con tu visto bueno.

## 1. Cómo se ve

De frente, hablando, y de espaldas. A y B son el mismo modelo con otros colores:

![Apo Mayta](../img/f13/apo-mayta.jpg)

En la plaza, con la luz del centro (A a la izquierda, B a la derecha):

![En la plaza](../img/f13/apo-mayta-plaza.jpg)

**La silueta, a 15 m:** Cusi, Vicaquirao y, dos veces, Apo Mayta.

![Silueta](../img/f13/apo-mayta-silueta.jpg)

## 2. Qué lleva

| | |
| --- | --- |
| **Unku** | Más largo que los otros, por debajo de la rodilla, con dos franjas en la cintura |
| **Manta** | Pasa por debajo del brazo derecho y se anuda en el hombro izquierdo; el lado izquierdo queda abierto. Corregido en F14 según Cobo (`F14-canon-gente.md`); las capturas de esta nota son anteriores |
| **Cuerpo** | Tronco un 9 % más estrecho y menos hondo que el del maniquí: alto y delgado, frente a Cusi, atlético, y Vicaquirao, ancho |
| **Cabeza** | Cara mayor y afilada, pelo muy corto, llautu de cuatro vueltas y orejeras de oro |
| **Triángulos** | 2 844 (máximo 3 100), en una sola llamada de dibujo, como antes |

## 3. Los colores y el canon

**Las dos versiones.** Elegida: la B.

| | A · Los de F9 | B · La elegida |
| --- | --- | --- |
| Unku | Azul verdoso oscuro, franja amarilla | Lana clara, franja negra |
| Manta | Ocre, franja negra | Granate, franja amarilla |
| Llautu | Casi negro, de un color | De cuatro colores: granate, amarillo, negro y lana clara |

- **A** tiene dos pegas. El azul verdoso es el color que identifica a los chancas (guía de
  estilo, §3), y la manta ocre se confunde de frente con el unku de Vicaquirao.
- **B** se distingue de todos a distancia. La manta granate se acerca al rojo de Cusi.

**Es también canon: el llautu.** Según Garcilaso (I-XXII), el de muchos colores y el pelo muy
corto son del linaje del Inca, y el negro de un color, de los vasallos. El registro ya trata a
Apo Mayta de noble inca (las orejeras, F9), y eso encaja con B. Ninguna fuente leída describe
su ropa.

**Filas añadidas a `HISTORICAL_REFERENCES.md`** con tu visto bueno (2026-12-22):
1. «Apo Mayta, noble inca: pelo muy corto y llautu de cuatro colores (granate, amarillo,
   negro y lana clara)» — licencia del juego apoyada en Garcilaso, I-XXII, y en la fila de las orejeras.
2. «Manta de Apo Mayta: bajo el brazo izquierdo y anudada en el hombro derecho» —
   interpretación de diseño con prendas documentadas, sin fuente consultada; revisar con
   especialista.

## 4. Cómo está hecho

- `tools/blender/pieces/apo_mayta_ropa.py`, con una prenda nueva en `clothes.py` (`wrap`, la
  manta cruzada), que puede servir para algún curaca.
- **Los hombros ya no hacen puntas.** La tela del hombro seguía al brazo y saltaba hacia
  arriba al bajarlo. `keep_off_the_arms` le quita ese peso. **Cusi y Vicaquirao tienen el mismo
  defecto,** el «escalón en los hombros» de F12; con esto se puede arreglar, pero no los he
  tocado.
- Los colores están en `apo_mayta_ropa.tres`.

## 5. Lo que no se pudo verificar

- **Una partida:** visto en capturas, quieto, hablando y andando.
- **Los FPS:** no cambian las llamadas de dibujo; se mide con los curacas.

## 6. Tu revisión

Colores: B · Horas de revisión: _(apúntalas aquí)_
