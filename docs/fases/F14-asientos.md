# F14 — Los que se sentaban en el aire

Lo viste en los presos (2026-12-23): parecían sentados en el aire. Lo estaban.

![Un preso y el anciano del prólogo, antes (arriba) y ahora (abajo)](../img/f14/asientos.jpg)

## La causa

La pose `Sitting_Idle` es la de sentarse en una silla: la cadera queda a 54 cm del suelo y 33 cm
por detrás de los pies. Los tres presos y el anciano del prólogo no tenían nada debajo. En el centro
la piedra medía 22 cm y las personas estaban subidas 25 cm, con los pies sobre ella. En la disputa,
la piedra estaba a un metro. En Carmenca la piedra era igual de baja.

## El arreglo: con piedras (elegido por ti, 2026-12-23)

- La piedra de asiento mide ahora unos 42 cm, la altura de la pose. Cambia en todos los niveles,
  también donde no se sienta nadie.
- Las ocho personas sentadas del juego tienen la suya justo debajo, con los pies en el suelo.
- Los presos miran valle abajo, por donde llega Cusi; antes miraban 45° a un lado.
- La piedra no tiene choque, como los demás objetos sueltos: al liberarlos, los presos no tropiezan.
- Se quita `lift` de `SectorPerson`: solo servía para subirlos y ya no lo usa nadie.
- `tests/world/test_seats.gd` recorre todos los niveles y falla si alguien se sienta sin su piedra,
  o si la piedra no tiene la altura de la pose.

## Lo que no se pudo verificar

- **Una partida:** cómo se ven al levantarse y echar a andar junto a la piedra.
- **Los FPS:** no se han vuelto a medir; son cuatro piedras más, dentro de la malla de objetos.

Pasan las 786 pruebas (784 y las dos nuevas); lint y formato, limpios.
