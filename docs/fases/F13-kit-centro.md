# F13 · Las piezas del kit para el centro (tarea 4)

**Fecha:** 2026-12-22 · **Estado:** hechas, pendientes de tu revisión. **El centro sigue con
el kit de código:** el kit de Blender se enciende allí en la tarea 6, junto con su luz.

## 1. Cómo se ven

A la izquierda, la pieza de código; a la derecha, la de Blender. De arriba abajo: casa grande
y casa cerrada; casa de piedra y casa lejana; jamba y piedras de la orilla.

![Piezas](../img/f13/kit-centro-piezas.jpg)

El centro con el kit de hoy (izquierda) y con el de Blender (derecha), con la luz de ahora:

![Centro](../img/f13/kit-centro.jpg)

| Pieza | Variantes | Triángulos | La de código |
| --- | --- | --- | --- |
| `casa_grande`: 7 × 4,2 m, con la puerta y las piedras a su tamaño, sin estirar | 2 | 1 826–1 862 | 1 402 |
| `casa_piedra`: piedra de campo hasta el techo, normal y grande | 2 | 2 954 · 2 986 | 1 090 · 1 402 |
| `puerta_tapiada`: las piedras de una casa cerrada; vale para cualquier casa | 3 | 178–202 | 264 |
| `casa_lejana` | 3 | 96 | 66 |
| `jamba` de la entrada de una kancha | 3 | 308–352 | 48 |
| `orilla`: piedras sueltas del arroyo | 3 | 64–66 | 90 |

- **La casa de piedra** es piedra de campo sin labrar: en 1438 no hay cantería fina
  (GDD §10.2) y Cieza habla de «una pequeña casa de piedra cubierta de paja». No hay
  licencias nuevas: todas las piezas representan algo ya registrado.
- **El «canal» de la lista** son los dos arroyos del centro. Betanzos cuenta que las crecidas
  les comieron las orillas, así que llevan piedras sueltas y no un canal labrado. La acequia
  de Carmenca y de Provisiones sigue en código.

## 2. Coste

Triángulos del escenario que cambian con el kit, contados al construir el nivel:

| Centro | Código | Blender |
| --- | --- | --- |
| Muros de linde | 232 602 | 174 962 |
| Casas | 56 218 | 97 264 |
| Guijarros del camino | 17 820 | 3 168 |
| Casas lejanas | 7 986 | 11 616 |
| Arroyos | 7 026 | 5 174 |
| Jambas y piedra de la plaza | 5 512 | 8 728 |
| Rocas y peñones | 2 160 | 888 |
| **Total** | **329 324** | **301 800 (−8 %)** |

Cada pieza cumple la guía (casa ≤ 3 000, pieza pequeña ≤ 400). Los FPS se miden en la tarea 6.

## 3. Qué más cambia, también en Carmenca

- **Un fallo de F12:** la pirca de linde tenía piedras en una sola cara; por la otra se veía
  un muro liso y oscuro. Arreglado, con una prueba.
- **La casa de ichu** pierde caras interiores del techo que nunca se ven: de 2 764 a 2 246
  triángulos. Por fuera es igual. Sus partes están en `tools/blender/house.py`, que
  comparten las tres casas.
- **`KitWalls.merge`** perdía las piezas de código al fundirlas con las de Blender. En el
  centro desaparecían el agua y la piedra de la plaza. Arreglado, con una prueba.
- **`--target-art`** (`LookPreset`) enseña cualquier nivel con el kit de Blender en
  `level_capture` y `scene_benchmark`, sin tocar el nivel.

## 4. Lo que no se pudo verificar

- **El rendimiento** en FPS, y la build exportada.
- **Una partida** en el centro con el kit: solo capturas.
- **Las misiones** con casas de piedra (Combate, Disputa, Provisiones): siguen en código.

## 5. Tu revisión

Horas de revisión: _(apúntalas aquí)_
