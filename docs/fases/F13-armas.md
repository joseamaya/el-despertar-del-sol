# F13 · Las armas (tarea 10)

**Fecha:** 2026-12-22 · **Estado:** hechas y en el juego; pendiente de tu prueba. Siguen el
canon que aprobaste en la tarea 3 (`F13-canon-armas.md`).

## 1. Cómo se ven

![Las armas](../img/f13/armas.jpg)

En la mano, antes y ahora: Cusi, el guerrero y el lancero.

![En la mano](../img/f13/armas-mano.jpg)

En un combate de Carmenca, con el piloto automático:

![En combate](../img/f13/armas-combate.jpg)

## 2. Qué cambia

| Arma | Antes | Ahora | Triángulos |
| --- | --- | --- | --- |
| **Champi de Cusi** | Bola gris con seis puntas, 37 cm | Estrella de cobre de seis puntas, 24 cm, con el asta de madera y cordón rojo | 780 |
| **Porra chanca** | Bola gris de 26 cm | Piedra redonda y horadada, 18 cm, atada con cordón | 610 |
| **Lanza chanca** | Dos cilindros, 2,56 m | De una pieza, con la punta tostada; mide lo mismo | 538 |
| **Huallcanca de Cusi** | Disco con cuatro cuadros | Redonda, 50 cm: varas de palma detrás, borde de cuero y tela delante, con los mismos cuadros | 500 |

**El combate no cambia.** Las cajas de golpe siguen en su sitio y con su tamaño, y una prueba
nueva lo comprueba. No se ha tocado ningún valor de ataque.

## 3. Lo que cuestan

Combate del paso de Carmenca con los comuneros, escala 0,833, dos pasadas alternadas:

| | Antes | Ahora |
| --- | --- | --- |
| FPS medios | 130 · 130 | 130 · 129 |
| 1 % más lento | 81 · 81 | 78 · 81 |
| Llamadas de dibujo, máximo (≤ 350) | 213 | **184** |
| Primitivas, máximo (≤ 1,2 M) | 0,83 M | **0,77 M** |

Bajan las llamadas porque cada arma es ahora una sola malla: el champi eran ocho piezas y el
escudo, seis. Los FPS no varían. La tarea llevó 5 minutos de reloj del agente.

## 4. Para que lo pruebes

- **Las cabezas son más pequeñas y la zona de golpe es la misma** (20 cm de radio). Un golpe
  puede contar cuando la cabeza todavía no toca, algo más que antes: 8 cm de margen en el
  champi y 11 en la porra, frente a 1 y 7. Si al jugar se nota, se ajusta con
  `combat-tuning`; es decisión tuya.
- **El aviso rojo de la porra** (34 cm) tampoco cambia y ahora tapa toda la cabeza.
- **Añadidos míos, de diseño:** el cordón rojo del champi y las dos franjas rojas del escudo.

## 5. Cómo está hecho

- `tools/blender/weapon.py` y una pieza por arma en `pieces/`.
- `WeaponLook` (`.tres`, modelo y colores) y `WeaponModel` (la malla, compartida).
- `KitGlb.merged` sale de `mesh_from`, sin cambiar lo que hacía, para usarlo también aquí.
- `Shield` usa el modelo si su aspecto lo tiene; si no, las formas de antes.

## 6. Lo que falta o no se pudo verificar

- **La sensación al jugar:** la tienes que juzgar tú, con el mando.
- **Los FPS en la build exportada:** medidos con el editor.
- **El comunero armado y el guerrero leal** (personajes sin combate) siguen con sus armas de
  piezas simples; no entraban en la tarea.

## 7. Tu revisión

Horas de revisión: _(apúntalas aquí)_
