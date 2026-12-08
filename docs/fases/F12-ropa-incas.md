# F12 · La ropa de Cusi y Vicaquirao (semana 1, tarea 5)

**Fecha:** 2026-12-08 · **Estado:** hecha, pendiente de tu revisión. Va encima de las cabezas
(`F12-caras-incas.md`) y de la guía de estilo (`F12-guia-estilo.md`, §4 y §9).

**Qué se probó:** vestir a los dos incas de la muestra en Blender, con la misma tubería que el
chanca, y ver si así se distinguen en silueta.

**Decidido** (2026-12-08): Vicaquirao, con el cuerpo un 33 % más ancho (sección 3), y las dos
filas del registro (sección 5).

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
| **Cuerpo** | El del maniquí | Tronco un 33 % más ancho y un 29 % más hondo, hombros anchos; cabeza y brazos de su tamaño |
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

**Ya se distinguen los tres:**
- **El chanca:** por las trenzas.
- **Vicaquirao:** un 25–32 % más ancho de hombros que Cusi, medido en la captura.

**Sin el cuerpo ancho no se distinguían:** solo con la ropa, Cusi y Vicaquirao salían casi
iguales de frente. La manta queda detrás de los brazos, y de frente solo se ve el nudo.
Elegiste un cuerpo más ancho (guía §4) en vez de una manta más ancha, y entre un 19 % y un
33 %, el 33 %.

## 4. Cómo está hecho

- **`tools/blender/clothes.py`** (nuevo): el unku, sacado del script del chanca y
  generalizado (lados, materiales por fila y columna), y la manta.
- **`inca_head.add()`:** añade la cabeza a una escena que ya tiene el maniquí, para que ropa y
  cabeza salgan en un solo `.glb`.
- **Los scripts de cada personaje:** `pieces/cusi_ropa.py` y `pieces/vicaquirao_ropa.py`.
- **El chanca sale igual** con el unku compartido: 2308 triángulos.
- **Pesos:** copiados del maniquí. El bajo del unku y el de la manta se acercan a la pelvis
  para que se muevan con la cadera y no se partan entre las piernas.
- **El cuerpo de Vicaquirao:** no se toca el modelo.
  - **Qué hace:** `TrunkShaper` (`scripts/characters/trunk_shaper.gd`), un
    `SkeletonModifier3D`, agranda a lo ancho y en profundidad los tres huesos de la columna
    después de la animación.
  - **Qué no cambia:** el ensanche se deshace hueso a hueso en el cuello y en los brazos,
    así que la cabeza y el largo de los brazos se quedan igual. La clavícula sí se alarga:
    eso da los hombros anchos.
  - **Dónde están los valores:** en un `BodyShape` dentro de `vicaquirao_ropa.tres`, 1,10
    de ancho y 1,09 de fondo por hueso.
  - **Cómo se aplica:** lo añade `CharacterGarments.apply` si el aspecto lleva cuerpo.
  - **La ropa y la cabeza se ensanchan con él,** porque van atadas al mismo esqueleto.
  - **Las animaciones no lo pisan:** solo cambian el tamaño de dos huesos de los pulgares.
- **En el juego todavía no se ven.** Las capturas son de un script aparte. Integrarlos
  (cambiar `CharacterOutfit` por estas piezas en Cusi y Vicaquirao) es el siguiente paso.

**Coste:** unas 3,5 horas de agente, con tres vueltas.
- **La franja de la manta,** que medía 30 cm.
- **El largo de los brazos:** con el ensanche deshecho solo en el hombro, salían un 6 % más
  cortos; ahora se deshace hueso a hueso.
- **Los hombros:** al deshacer el ensanche en la clavícula, la silueta solo crecía un 4 %.
Apunta tus horas de revisión para el informe de la tarea 10.

## 5. En el registro

**Añadidas** a `HISTORICAL_REFERENCES.md` con tu OK (2026-12-08):

1. **La faja de tocapus en la cintura del unku de Cusi:** «Licencia del juego», sin fuente
   consultada. La faja, su posición y sus colores son del juego.
2. **La manta de Vicaquirao, anudada en el pecho:** «Interpretación de diseño con prendas
   documentadas», la misma etiqueta que la ropa de Apo Mayta (F9, tarea 5).

**canon-check:**
- **Ya registrado:** el pelo, el llautu y las orejeras (tarea anterior).
- **Sin contenido histórico:** el cuerpo ancho de Vicaquirao, que es dirección artística
  (guía §4).
- **Sin textos visibles nuevos.**

## 6. Lo que tienes que decidir

1. **La ropa:** si te vale así.

**Lo flojo:**
- **El borde de arriba del unku** forma un escalón en los hombros.
- **El nudo de la manta,** de cerca, parece unas solapas.
- **En el ataque,** con el cuerpo muy doblado, el unku asoma por la manta en el costado. Ya
  pasaba antes de ensanchar el cuerpo. Se arregla separando más la manta.
- **Revisado en dos poses del ataque, no en el juego:** puede haber cruces en otras
  animaciones (esquiva, parry).
