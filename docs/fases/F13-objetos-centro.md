# F13 · Los objetos sueltos y el adoratorio (tarea 5)

**Fecha:** 2026-12-22 · **Estado:** hechos, pendientes de tu revisión. La piedra de la
guerra nueva, aprobada (§2). **En Carmenca ya se ven,** porque tiene el kit de Blender encendido.
En el centro se encienden en la tarea 6.

## 1. Cómo se ven

A la izquierda, la pieza de código; a la derecha, la de Blender. De arriba abajo: fogón y
olla; fardo y cesto; asiento, y las segundas variantes de olla y fardo; el adoratorio, todavía con la piedra de código (la nueva, en §2).

![Objetos](../img/f13/objetos-piezas.jpg)

La plaza del centro, con el kit de código y con el de Blender:

![Plaza](../img/f13/objetos-centro.jpg)

| Pieza | Variantes | Triángulos | La de código |
| --- | --- | --- | --- |
| Fogón: tres piedras, ceniza, brasas y palos quemados | 1 | 187 | 330 |
| Olla de cuello corto y dos asas: volcada con un tiesto, y de pie con el borde roto | 2 | ≤ 296 | 108 |
| Fardo: manta con una banda tejida, anudada arriba | 2 | 134 | 36 |
| Cesto volcado con mazorcas | 1 | 390 | 116 |
| Asiento: piedra plana | 2 | 34 | 90 |
| Adoratorio: la piedra de la guerra, el cerco de pirca y las ofrendas | 1 | 1 852 | 4 822 |

Miden lo mismo que las de código y la abertura del cerco sigue donde está su colisión. Los
fardos que se recogen en la misión también cambian donde el kit esté encendido.

## 2. La piedra de la guerra

El único adoratorio del centro **es** la piedra de la guerra. **El desarrollador aprobó la
forma nueva el 2026-12-22.** A la izquierda, la piedra de código; a la derecha, la nueva:

![Piedra](../img/f13/piedra-guerra-propuesta.jpg)

- Es de una pieza, sin las dos puntas de arriba ni las caras hundidas, y casi igual de alta
  (unos 3 m). La piedra menor sigue apoyada en ella.
- Cambia solo la forma: siguen igual la ofrenda, la visión, el sitio y la colisión. Cieza no
  describe la piedra; su forma ya está registrada como licencia del juego.

## 3. Canon

- Son enseres de casa sencillos. La olla no imita el aríbalo, que es de la cerámica imperial.
- **Falta en el registro:** el fogón, la olla, el cesto y el asiento, que están en el juego
  desde F4, no tienen fila propia en `HISTORICAL_REFERENCES.md`. Fila propuesta: «Enseres que
  deja la gente que huye: fogón, olla de barro, cesto con maíz, fardo y asiento de piedra» —
  licencia del juego, sin fuente consultada, apoyada en «Carmenca a medio vaciar». La añades
  tú.

## 4. Coste

Triángulos del escenario del centro que cambian con el kit: 331 010 → 301 865 (−9 %).
Los objetos sueltos pasan de 1 686 a 2 941 y la piedra de la plaza con las jambas, de 5 512 a
5 680. No se añaden draw calls: los objetos se funden en una malla, como antes.

## 5. Un fallo del kit, arreglado

Con las casas de Blender, por debajo del alero del hastial se veía el cielo a través del
tejado. Les faltaba la cara de abajo y los rollos de paja no llegaban a la cumbrera. Afectaba
a las tres casas, también en Carmenca.

## 6. Lo que no se pudo verificar

- **Los FPS** y la build exportada: se miden en la tarea 6.
- **Una partida:** ni la misión de los fardos ni la ofrenda se han jugado con estas piezas.

## 7. Tu revisión

Horas de revisión: _(apúntalas aquí)_
