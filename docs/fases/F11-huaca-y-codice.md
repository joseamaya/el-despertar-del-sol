# F11 · La piedra de la guerra y el códice (tareas 4 y 5)

**Fecha:** 2026-12-05 · **Base:** `F11-diseno-susurpuquio.md` §6 (la huaca) y §7 (el códice),
aprobado el 2026-12-01.

## La piedra de la guerra (tarea 4)

- **Dónde:** la piedra de la plaza del centro, decorativa desde F9, es ahora una huaca.
- **La ofrenda:** cerca de ella sale «Ofrendar hojas de coca en la piedra de la guerra».
  - Se hace una vez en toda la partida y da la misma mejora pequeña de resistencia que la
    huaca de Carmenca.
  - La guarda la partida, como las ofrendas de siempre.
  - Va en un nodo nuevo, `HubOffering`.
- **La visión** (`huaca_piedra_guerra.tres`): la niebla sube en la plaza y aparecen tres
  filas de cuatro siluetas con lanza larga, que avanzan hacia la piedra y se desvanecen.
  - `HuacaRite` sabe ahora poner las figuras en filas, darles forma de lancero, hacerlas
    avanzar y situarlas alrededor del punto de la ofrenda.
  - La huaca de Carmenca no cambia.
- **El códice:** al acabar la visión se desbloquea «La piedra de la guerra».

![](../img/f11/piedra-guerra-vision.jpg)
*La piedra de la guerra y su visión.*

**Cambio sobre el diseño:** el diseño decía que las figuras «bajan por una ladera». La plaza
es llana y no hay ladera a la vista desde la piedra, así que avanzan cruzando la plaza
hacia ella. Si prefieres otra dirección, es un valor (`direction_deg`) del `.tres`.

## El códice (tarea 5)

Pasa de una entrada a siete. Cada entrada nueva se desbloquea al hacer algo, en un paso por
el que pasa cualquier partida (`SliceStep.codex_entry`):

| Entrada | Se desbloquea |
| --- | --- |
| La piedra de la guerra | Al acabar la ofrenda en la piedra |
| Los depósitos de las casas | Misión A: al volver con los fardos |
| Quilescachi | Misión B: al sacar a los presos |
| Los que se fueron con el Inca | Misión C: al decidir |
| Los curacas vecinos | «Ante los curacas»: al subir hasta ellos |
| La visión de Susurpuquio | Al coger el cristal |

### canon-check de los textos

| Entrada | Afirmación | Estado | Etiqueta | Fila del registro |
| --- | --- | --- | --- | --- |
| La piedra de la guerra | La piedra en la plaza, de tiempos de Yahuar Huácac; Inca Yupanqui sale a ella antes del asalto | Registrada | Según los cronistas | «Piedra de la guerra…» (Cieza, caps. XXXVI y XLV) |
| La piedra de la guerra | Betanzos pone otra piedra, dorada, después de la guerra | Registrada | Según los cronistas | La misma fila (discrepancia) |
| Los depósitos | Depósitos de comida de las casas; los del Estado, después de la guerra | Registrada | Según los cronistas | «Misión A» (Betanzos, caps. IX y XII) |
| Los depósitos | Los chancas roban los campos camino del Cusco | Registrada | Según los cronistas | «Misión A» (Cieza, cap. XLIV) |
| Quilescachi | Preso en Conchacalla, guía y da la alarma | Registrada | Según los cronistas | «Misión B» (Sarmiento, cap. XXVII) |
| Quilescachi | Cieza: los chancas no querían cautivos | Registrada | Según los cronistas | «Misión B» (discrepancia) |
| Quilescachi | Quilescachi Urco Guaranga se queda con Cusi | Registrada | Según los cronistas | «Huida» (Betanzos, cap. VII) |
| Los que se fueron | Se van con Viracocha a Caquia Xaquixaguana los comarcanos que quieren | Registrada | Según los cronistas | «Huida» y «Misión C» (Betanzos, cap. VI) |
| Los que se fueron | Vuelven y Cusi los recibe sin reproche | Registrada | Según los cronistas | «Los que se fueron con Viracocha vuelven…» (Betanzos, cap. IX) |
| Los curacas vecinos | A menos de tres leguas; esperan a ver quién gana | Registrada | Según los cronistas | «Curacas vecinos» (Betanzos, cap. VII) |
| La visión | Las tres versiones (Molina, Sarmiento, Betanzos) | Registrada | Según los cronistas + Licencia | «Visión de Susurpuquio» |

- **Errores:** uno, corregido. El primer borrador decía que los depósitos de las casas
  guardaban «maíz y carne seca», pero en el registro el maíz y la carne seca salen de otro
  capítulo de Betanzos (VI), no del de los depósitos (IX). Se quitó.
- **Ninguna entrada dice quién es la figura de Susurpuquio** (GDD §3.3, `0017`).
- **Lo que es licencia** lo dice la nota de cada entrada: el ayllu y el chuño, los tres
  presos y la quebrada, el pueblo del camino, las misiones, la forma de la piedra, la
  ofrenda y la visión.
- **Entradas nuevas del registro:** ninguna.

## Sin verificar

- **Jugado a mano.**
- **Los textos en pantalla:** no hay captura del códice abierto; el aviso de entrada nueva
  sale como el de la huaca de Carmenca.
- **El aviso al final de una misión:** el de los depósitos y el de Quilescachi saltan junto
  al panel de «Misión cumplida». No está comprobado si se pisan.
