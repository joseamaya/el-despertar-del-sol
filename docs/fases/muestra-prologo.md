# Muestra del prólogo nuevo

**Estado:** muestra, a la espera de que el desarrollador la juegue y decida (2026-12-24).

Una opinión externa: el prólogo era «una calle con 4 casas» y no enganchaba. El desarrollador pidió esta muestra.

![El camino, los patios, la respuesta de Cusi y la salida de la corte](../img/prologo/muestra.jpg)

## Qué pasa

1. Rótulo «Cusco, antes de Pachacútec». Cusi sube por el camino, entre patios, mientras las familias bajan cargadas.
2. En la explanada lo esperan Viracocha y Urco con su gente. Su padre le pide que se vaya con ellos.
3. El jugador elige cómo decir que se queda. Las dos respuestas llevan a lo mismo: solo cambia lo que contesta su padre.
4. La corte se va camino abajo y la explanada se queda casi vacía.
5. Cusi sale por el norte, donde Vicaquirao lo lleva al Carmenca, como antes.

## La ciudad: el Cusco antes de Pachacútec

La primera versión tenía calles rectas de 4,8 m entre muros. El desarrollador las vio angostas y pidió un Cusco
realista, con fuentes. Se rehízo el trazado (2026-12-24).

| Qué dicen las fuentes | Fuente | En la muestra |
| --- | --- | --- |
| Casas «pequeñas y pajizas é mal edificadas», «sin proporcion de arte de pueblo que calles tuviese» | Betanzos, cap. XI | Un camino de tierra que serpentea; 50 casas de tamaños distintos, sin alinear |
| El sitio era, en su mayor parte, ciénagas y manantiales; Pachacútec derribó las casas y repartió solares | Betanzos, caps. XI y XVI | Explanada irregular con tres charcos y totora, en vez de plaza cerrada |
| El Cusco llegó a unas 50 ha en el Intermedio Tardío, hasta diez veces más que la mayoría de los pueblos del valle | Bauer y Covey, 2002 | Techos en todo el fondo |
| Casas agrupadas sin orden junto a patios, con pasajes sinuosos, en un sitio cusqueño de origen preinca (Illarakay) | Fernández y Sánchez, *El Antoniano* 9(2), 2023 | Patios con fogón; cercos bajos detrás de las casas |
| Construcciones semicirculares y rectangulares en sitios de la región | Bauer y Covey, 2002 | 8 casas redondas |

Las calles rectas, empedradas y con canal al medio son del Cusco imperial (Pedro Sancho, 1534, cap. XVII).

- **Sin fuente:** ninguna de las leídas da medidas de calles o casas del Cusco de 1438. El ancho del camino, el tamaño
  de las casas, la totora y las casas redondas *dentro del Cusco* son licencia del juego.
- Pedro Sancho se leyó en la traducción inglesa de Means (1917).
- **El centro del capítulo no cambia.** Si la muestra convence, habrá que darle la misma forma.

Piezas nuevas: `KitRoundHouse` (casa redonda), `SectorWetland` (barro, agua y totora) y, en `SectorLayout`,
`house_sizes`, `round_houses`, `wetlands` y la variación de las casas lejanas.

## Provisional

- **Viracocha y Urco** llevan la ropa de Apo Mayta y de Cusi en otros colores. No son su arte final.
- **La comitiva** va a pie, con cuatro guerreros y tres cargadores. Sin andas: no hay fuente consultada ni modelo.
- **Los textos** (`DLG_FATHER_*`, `CHOICE_FATHER_*`). La partida está en Betanzos, caps. VI y VII. El encuentro en la
  plaza y lo que se dicen son licencia del juego, **sin aprobar ni registrar todavía**.
- **El pututu** de la partida es también licencia del juego.

## Comprobado

- 840 de 840 pruebas. Nuevas: una búsqueda por todo el suelo pisable confirma que no hay huecos por donde salirse y
  que nadie está dentro de una casa; Cusi no trepa los cercos; la corte espera su respuesta; los comentarios de la
  gente no pisan el diálogo.
- **Rendimiento,** build de Linux, 1080p con el 3D al 83 %, girando en la explanada llena: 118–119 FPS de media y
  82–85 en el 1 % peor, frente a 122–128 y 84–89 con las calles rectas. 0,88 M de primitivas y 245 llamadas de dibujo.
  Otra pasada dio 75, con otro proceso usando el equipo; no se repitió con el equipo libre.

## No verificado

- Jugarla de principio a fin: el recorrido se comprobó con un guion que coloca a Cusi en cada punto.
- La duración real y la build de Windows.
- `mision_esbozo` comparte este terreno y también cambia.
