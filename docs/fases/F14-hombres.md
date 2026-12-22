# F14 · Los otros cuatro hombres (tarea 3)

**Fecha:** 2026-12-22 · **Estado:** hechos y puestos en el juego; pendientes de tu revisión.

## 1. Cómo se ven

De izquierda a derecha: Cusi, el comunero, el **armado,** el **leal,** el **anciano,** el
**refugiado** y Vicaquirao. De frente, de espaldas y andando.

![Los cuatro hombres](../img/f14/hombres.jpg)

En el juego: los armados en el centro del Cusco; el refugiado y el anciano, en el prólogo, y los
leales, en Carmenca.

![En el juego](../img/f14/hombres-juego.jpg)

## 2. Qué los distingue

Los cuatro parten del comunero: mismo corte de unku, llautu negro y pelo recto. Todo según el canon
aprobado (`F14-canon-gente.md`, puntos 2, 5, 8, 9 y 10).

| | Qué lleva | Colores | Triángulos |
| --- | --- | --- | --- |
| **Comunero armado** | Sin manta. El champi de F13 en la mano. La banda verde ya no está | Lana tostada | 1 708 |
| **Guerrero leal** | Faja roja y rodela pequeña a la espalda, colgada de una correa | Lana oscura, borde rojo | 1 932 |
| **Anciano** | Manta cerrada sobre el pecho, pelo gris más largo, algo más delgado | Lana gris | 2 348 |
| **Refugiado** | El q'epi a la espalda, atado en el pecho, en lugar de la manta | Marrones; el q'epi, claro | 2 048 |

El máximo es 3 100. Cada uno va en una llamada de dibujo; el champi añade otra, como las demás armas.

**Tres detalles los elegí yo:** quitarle la manta al armado, para que se distinga del comunero; las
dos rayas rojas de la rodela, y el gris del anciano. El primero que probé, casi blanco, parecía un
paño en la cabeza.

## 3. Un fallo corregido: el aliado armado llevaba dos armas

En los combates, el comunero armado usa el cuerpo del guerrero chanca, que ya trae su porra en la
mano. Su propia maza se dibujaba encima. Ahora el aspecto dice qué arma se lleva
(`CharacterLook.weapon`) y **sustituye** a la de la escena. Alcance y daño no cambian.

**El comunero sin armar que combate en el paso sigue llevando la porra chanca,** como hasta ahora.

## 4. Cómo está hecho

- `tools/blender/commoner.py`: manta cerrada, q'epi, faja y rodela. Cada hombre es un archivo de
  medidas en `tools/blender/pieces/` y otro de colores en `resources/characters/garments/`.
- `tools/blender/clothes.py`: `closed_front`, `load` y `strap`. El q'epi servirá para la refugiada.
- Pruebas nuevas: los cuatro usan los huesos del maniquí y tienen todos sus colores; el aspecto
  pone y quita su arma, y en el cuerpo del guerrero queda una sola.

Pasan las 780 pruebas; lint y formato, limpios.

## 5. Lo que no se pudo verificar

- **Una partida.** Los he visto en capturas, no en un combate en marcha.
- **Los FPS** se miden en la tarea 5, con toda la gente.

## 6. Tu revisión

Cambios que quieres: _(apúntalos aquí)_ · Horas de revisión: _(apúntalas aquí)_
