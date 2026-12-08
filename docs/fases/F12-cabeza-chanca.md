# F12 · La cabeza del chanca (semana 1, primera prueba de las caras)

**Fecha:** 2026-12-07 · **Estado:** hecha. Pintura **decidida** por el desarrollador
(2026-12-07): (a), la franja oscura en los ojos, registrada en `HISTORICAL_REFERENCES.md`.
Queda pendiente si la cara convence para Cusi y Vicaquirao (sección 6).
Base: `DECISIONS/0020` (caras por el camino (a)) y la guía de estilo (`F12-guia-estilo.md`,
§5). Es el primer paso de la tarea 5 del backlog.

**Qué se probó:** si una cara hecha por script, sobre la cabeza lisa del maniquí, quita el
aspecto de «muñeco vestido» de la prueba del reparto, sin texturas y dentro del presupuesto.

## 1. Las tres pinturas, de cerca

De izquierda a derecha: (a) franja oscura a la altura de los ojos, (b) dos líneas en cada
mejilla, (c) sin pintura.

![Tres chancas con las tres opciones de pintura facial](../img/f12/cabeza-chanca-pinturas.png)

**Desde tres ángulos** (frente, perfil, espalda), en el mismo orden:

![La cabeza de frente, de perfil y de espaldas](../img/f12/cabeza-chanca-angulos.png)

**Corriendo,** la cara sigue a la cabeza:

![Los tres chancas en plena carrera](../img/f12/cabeza-chanca-corriendo.png)

## 2. A la distancia de combate y en silueta

| A unos 6 m, en guardia | La prueba de la silueta, a 15 m |
| --- | --- |
| ![combate](../img/f12/cabeza-chanca-combate.png) | ![silueta](../img/f12/silueta-chanca.png) |

- **En combate la cara apenas se ve:** al chanca lo identifican la silueta y el color. La
  pintura (a) se adivina como una franja oscura; la (b), casi nada.
- **La silueta:** de izquierda a derecha, el maniquí, el chanca vestido y Cusi tal como es
  hoy.
  - **El chanca pasa:** las trenzas junto a la cara, la banda y el unku largo no se
    confunden con el maniquí.
  - **Contra Cusi aún no dice mucho:** Cusi sigue con las piezas de hoy. Se repite cuando
    esté hecho.

## 3. Cómo está hecha

`tools/blender/head.py` (se llamaba `face.py` en esta tarea; ver `F12-caras-incas.md`), un módulo que sirve también para Cusi y Vicaquirao:

- **Una capa sobre la cara del maniquí:**
  - se lanzan rayos desde dentro de la cabeza, y cada vértice queda 4 mm por fuera, así que
    el maniquí no asoma;
  - solo se hace la parte delantera, porque el pelo tapa lo demás;
  - se abulta en las cejas, los pómulos y el mentón; para caras más pesadas, también en la
    mandíbula.
- **La nariz** es una cuña de caras planas.
- **Los ojos, las cejas, la boca y la pintura** son piezas finas pegadas a la capa, cada una
  con su color en el `GarmentLook`: detalles pintados sin texturas (guía §2).
- **Proporciones:** un `FaceShape` las ajusta (altura de ojos, nariz, boca, mandíbula), así
  que cada personaje usa la misma cara base con otras medidas.
- **Pesos:** se copian del maniquí, como el unku, así que la cara se mueve igual que su
  cabeza.
- **Sombreado:** suave (guía, decisión 9.5).

**Cambios en el pelo y la banda:**
- **El gorro de pelo** se ajusta ahora al cráneo, también con rayos, 9 mm por fuera, algo
  más lleno detrás. Antes era una esfera más ancha que la cabeza, que la hacía parecer una
  seta.
- **La banda** sube a la frente, con frente visible por encima de las cejas, y se ajusta al
  cráneo y al pelo: ya no flota ni parece el ala de un sombrero.

**Código del juego:**
- En `CharacterGarments`, el material `skin` de la cara toma el tono de piel del `GarmentLook`,
  el mismo que el cuerpo, así que nunca desentonan.
- En `chanca_ropa.tres` se añaden los colores de ojos, cejas y boca.
- La pintura de franja (a) va en casi negro, `#241c1a`; la de mejillas queda del color de la piel, es decir, oculta.

## 4. Coste

- **Triángulos:**
  - la cara, 324, con un presupuesto de 600 (guía §6);
  - la ropa, el pelo y la cara juntos, 2308, con un presupuesto de 3100.
- **Llamadas de dibujo:** las mismas; la cara va en la superficie de la ropa.
- **Horas de agente:** unas 2, con cuatro vueltas:
  1. la cara en la propia malla salía en bloques;
  2. los rasgos, como piezas aparte;
  3. la banda baja;
  4. el pelo, que dejaba asomar el maniquí.
- **Tus horas de revisión:** apúntalas para el informe de la tarea 10.

## 5. Lo que sale bien y lo que no

**Bien:**
- Ya no parece un muñeco: tiene mirada, nariz y boca, y sigue siendo low poly.
- No asoma el maniquí desde ningún ángulo de los probados, ni corriendo.
- La misma cara sirve para otros personajes cambiando el `FaceShape` y los colores.

**Flojo:**
- **La cara es larga:** la cabeza del maniquí es un huevo y la capa no puede quedar por
  dentro de él. Lo disimulan la frente, la banda y el mentón; para acortarla habría que
  cambiar la cabeza del maniquí, que ya no es solo ropa.
- **Las líneas de la pintura (b)** se ven como dos rectángulos.
- **Sin expresión:** la cara no se anima (guía §5).

## 6. Lo que tienes que decidir

1. **Si la cara convence** para seguir con Cusi y Vicaquirao por este camino. Si no, quedan
   (b), retoques a mano o un encargo, y (c), caras lisas (`0020`).
2. **La pintura facial chanca** (guía, decisión 9.3):
   - **(a)** franja oscura en los ojos. **La recomiendo:** es la única que se lee en combate;
   - **(b)** dos líneas en cada mejilla;
   - **(c)** sin pintura en el guerrero raso.

   La que elijas se registra en `HISTORICAL_REFERENCES.md` como licencia del juego, junto a
   la fila de la pintura facial chanca, que ya existe.
