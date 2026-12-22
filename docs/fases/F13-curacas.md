# F13 · Los tres curacas (tarea 8)

**Fecha:** 2026-12-22 · **Estado:** hechos y puestos en el centro; pendiente de tu revisión.
Conservan los colores y los tocados que elegiste en F9.

## 1. Cómo se ven

![Los curacas](../img/f13/curacas.jpg)

![Las caras](../img/f13/curacas-caras.jpg)

**La silueta, a 15 m:** Apo Mayta, el del valle, el de los quilescachis y el del camino.

![Silueta](../img/f13/curacas-silueta.jpg)

## 2. Qué lleva cada uno

| | Del valle | De los quilescachis | Del camino |
| --- | --- | --- | --- |
| **Tocado** | Turbante rojo de tres vueltas | Tocado alto con dos franjas y placa de plata | Llauto rojo con tres plumas |
| **Ropa** | Unku largo, manta anudada en el pecho y bolsa en bandolera | Unku rojo con faja negra | Unku verde con faja amarilla |
| **Cuerpo y cara** | Robusto, el mayor de los tres | Recto, de cara severa | Delgado, el más joven |
| **Triángulos** (máximo 3 100) | 2 436 | 1 396 | 1 836 |

Ninguno lleva orejeras ni el pelo tan corto como los incas. También salen así en la misión del
combate ante los curacas, que usa los mismos aspectos.

## 3. Lo que cuesta una variante

- **En el juego, nada medible.** Centro con los dos apoyos, escala 0,833, dos pasadas
  alternadas de cada uno:

| | Antes | Ahora |
| --- | --- | --- |
| FPS medios | 115 · 124 | 123 · 119 |
| 1 % más lento | 62 · 71 | 72 · 80 |
| Llamadas de dibujo, máximo (≤ 350) | 223 | 223 |
| Primitivas, máximo (≤ 1,2 M) | 0,84 M | 0,85 M |

- **En trabajo:** cada curaca es un archivo de unas 30 líneas con sus medidas y uno de colores.
  Lo común está en `curaca.py`; los tocados, en `headdress.py`; la bolsa, en `clothes.py`. Los
  tres llevaron 11 minutos de reloj del agente, con capturas, medidas y pruebas.
- **La tarea 9 (niveles de detalle) no hace falta** con estas cifras: quedan 127 llamadas de
  dibujo y 0,35 M primitivas de margen. Cerrada sin hacer, por decisión tuya (2026-12-22).

## 4. Para que lo mires

- **El tocado alto** salió primero como una chistera. Lo bajé, lo abrí hacia arriba y le puse
  una segunda franja, que no estaba en F9; aún puede recordar a un gorro militar. Sigue la
  fila de F9 del registro, que pide revisarlo con un especialista.
- **El rojo del curaca de los quilescachis** es parecido al de Cusi. Los separan el tocado y la
  faja. Es el color de F9 y no lo he cambiado.
- **Las puntas de las plumas,** claras, son un añadido para que se vean contra el cielo.

## 5. Lo que no se pudo verificar

- **Una partida:** vistos en capturas, hablando y andando, y en el centro. No los he visto en
  la misión del combate.
- **Los FPS en la build exportada:** medidos con el editor.

## 6. Tu revisión

Horas de revisión: _(apúntalas aquí)_
