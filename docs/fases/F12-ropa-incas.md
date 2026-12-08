# F12 · La ropa de Cusi y Vicaquirao (semana 1, tarea 5)

**Fecha:** 2026-12-08 · **Estado:** hecha, pendiente de tu revisión. Va encima de las cabezas
(`F12-caras-incas.md`) y de la guía de estilo (`F12-guia-estilo.md`, §4 y §9).

**Qué se probó:** vestir a los dos incas de la muestra en Blender, con la misma tubería que el
chanca, y ver si así se distinguen en silueta.

## 1. Cómo se ven

De izquierda a derecha: Cusi hoy, Cusi vestido, Vicaquirao hoy y Vicaquirao vestido.

![De cerca](../img/f12/ropa-incas.png)

![De cuerpo entero](../img/f12/ropa-incas-cuerpo.png)

![De espaldas](../img/f12/ropa-incas-espalda.png)

**En pleno ataque** (`Sword_Attack`, a 0,6 s):
- la ropa nueva se dobla con el cuerpo, donde las piezas de hoy se parten en bloques;
- la manta no atraviesa los brazos en esta pose.

![En un ataque](../img/f12/ropa-incas-ataque.png)

## 2. Qué lleva cada uno

| | Cusi | Vicaquirao |
| --- | --- | --- |
| **Unku** | Rojo, más ajustado (24 lados), franja amarilla en el borde | Ocre (18 lados), franja roja en el borde |
| **Encima** | Una faja de tocapus en la cintura: cuatro filas de cuadros amarillos, negros y de lana clara, con geometría (guía, decisión 9.2) | Una manta marrón sobre los hombros y la espalda, hasta la rodilla, con franja roja en el borde y los dos picos anudados en el pecho |
| **Cabeza** | La de la tarea anterior, sin cambios | Ídem |
| **Triángulos** (con la cabeza) | 2444 | 2324 |

- **Dentro del presupuesto:** máximo 3100 por personaje (guía §5).
- **Los colores** están en `cusi_ropa.tres` y `vicaquirao_ropa.tres`. Los del unku son los de su
  aspecto de hoy.
- **Cada `.glb` lleva la ropa y la cabeza juntas,** como el del chanca. Por eso
  `cusi_cabeza` y `vicaquirao_cabeza` pasan a llamarse `cusi_ropa` y `vicaquirao_ropa`.

## 3. La silueta, a 15 m

De izquierda a derecha: el chanca, Cusi y Vicaquirao, vestidos.

![Silueta](../img/f12/silueta-ropa-incas.png)

**Todavía no basta.**
- **Que se distinga el chanca:** sí, por las trenzas.
- **Cusi y Vicaquirao:** casi iguales de frente. La manta queda detrás de los brazos, y de
  frente solo se ve el nudo.
- **Lo que los separaría de verdad** es el cuerpo más ancho y pesado de Vicaquirao (guía §4).
  Cambiarlo es otro trabajo: escalar los huesos o deformar el maniquí. Te lo pregunto en la
  sección 6.

## 4. Cómo está hecho

- **`tools/blender/clothes.py`** (nuevo): el unku, sacado del script del chanca y
  generalizado (lados, materiales por fila y columna), y la manta.
- **`inca_head.add()`:** añade la cabeza a una escena que ya tiene el maniquí, para que ropa y
  cabeza salgan en un solo `.glb`.
- **Los scripts de cada personaje:** `pieces/cusi_ropa.py` y `pieces/vicaquirao_ropa.py`.
- **El chanca sale igual** con el unku compartido: 2308 triángulos.
- **Pesos:** copiados del maniquí. El bajo del unku y el de la manta se acercan a la pelvis
  para que se muevan con la cadera y no se partan entre las piernas.
- **En el juego todavía no se ven.** Las capturas son de un script aparte. Integrarlos
  (cambiar `CharacterOutfit` por estas piezas en Cusi y Vicaquirao) es el siguiente paso.

**Coste:** unas 2 horas de agente, con una vuelta, la franja de la manta, que medía 30 cm.
Apunta tus horas de revisión para el informe de la tarea 10.

## 5. Para el registro (pendiente de ti)

No las he añadido a `HISTORICAL_REFERENCES.md`:

1. **La faja de tocapus en la cintura del unku de Cusi.**
   - Etiqueta propuesta: «Licencia del juego», sin fuente consultada para 1438.
   - Los tocapus son documentados en unkus incas; la posición y los colores, no.
2. **La manta de Vicaquirao, anudada en el pecho.**
   - Etiqueta propuesta: «Interpretación de diseño con prendas documentadas».
   - Es la misma etiqueta que la ropa de Apo Mayta (F9, tarea 5).

## 6. Lo que tienes que decidir

1. **La ropa:** si te vale así.
2. **Las filas del registro** de la sección 5.
3. **La silueta de Vicaquirao:**
   - **(a)** **un cuerpo más ancho y pesado.** Escalar sus huesos en Godot o deformar el
     maniquí, que es lo que pide la guía (§4). **Lo recomiendo.**
   - **(b)** **una manta más ancha** que asome por fuera de los brazos. Es más barata, pero
     puede chocar con los brazos al atacar.
   - **(c)** **dejarlo así** y fiarlo al color y al llautu.

**Lo flojo:**
- **El borde de arriba del unku** forma un escalón en los hombros.
- **El nudo de la manta,** de cerca, parece unas solapas.
- **Revisado en dos poses del ataque, no en el juego:** puede que la manta choque con los
  brazos en otras animaciones (esquiva, parry).
