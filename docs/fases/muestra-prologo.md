# Muestra del prólogo nuevo

**Estado:** muestra, a la espera de que el desarrollador la juegue y decida (2026-12-24).

Una opinión externa: el prólogo era «una calle con 4 casas» y no enganchaba. El desarrollador pidió esta muestra.

![El camino, los patios, la respuesta de Cusi y la salida de la corte](../img/prologo/muestra.jpg)

## Qué pasa

1. Rótulo «Cusco, antes de Pachacútec». Cusi sube por el camino, entre patios, mientras las familias bajan cargadas.
2. En la explanada lo esperan Viracocha y Urco con su gente. Su padre le pide que se vaya con ellos.
3. El jugador elige cómo decir que se queda. Las dos respuestas llevan a lo mismo: solo cambia lo que contesta su padre.
4. La corte se va camino abajo y la explanada se queda casi vacía.
5. En la salida norte espera Vicaquirao. Suben juntos cuatro terrazas, entre las últimas casas.
6. Arriba se detienen a mirar el Cusco. Carmenca empieza con esa misma vista, a la mañana siguiente.

## Un solo lugar

El desarrollador notó que el prólogo y Carmenca parecían sitios distintos (2026-12-24). Siguen siendo dos niveles,
por rendimiento y guardado, y porque el GDD descarta el mundo abierto en el MVP; ahora se tocan.

![La subida, la mirada al Cusco y la misma ciudad desde Carmenca](../img/prologo/subida.jpg)

| Antes | Ahora |
| --- | --- |
| Desde Carmenca, un óvalo de tierra a 620 m con filas de casas | Las mismas casas, camino, charcos y canales del prólogo, a 500 m, y 800 casas más alrededor |
| El camino terminaba en el muro | Baja serpenteando desde el muro hasta la ciudad, con casas a los lados |
| El prólogo se cortaba en la última casa | Subida a pie y mirada atrás |
| Vicaquirao no se movía | Va delante y espera arriba |

- `BackdropTown` dibuja la ciudad lejana a partir de `prologo_layout.tres`: si cambia una, cambia la otra.
- El fondo de Carmenca está más cerca y menos hondo (72 m en vez de 110). Es licencia del juego.
- Los cercos se unen en pocas mallas (`SectorLayout.boundary_chunk`).

### La luz

El prólogo pasa al atardecer y Carmenca sigue al amanecer: entre los dos niveles se nota la noche. Lo aprobó el
desarrollador con esta comparación (2026-12-24). Sustituye a la primera luz que eligió en F15. Izquierda, la de antes;
derecha, la nueva (`palette_prologo_atardecer.tres`).

![Amanecer y atardecer](../img/prologo/luz_amanecer_atardecer.jpg)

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
- **La subida** (`DLG_CLIMB_*`): textos nuevos, licencia del juego, **sin aprobar**.
- **El pututu** de la partida es también licencia del juego.

## Comprobado

- 848 de 848 pruebas. Nuevas: una búsqueda por todo el suelo pisable confirma que no hay huecos por donde salirse y
  que nadie está dentro de una casa; Cusi no trepa los cercos; la corte espera su respuesta; los comentarios de la
  gente no pisan el diálogo.
- El jugador real sube las cuatro terrazas a pie; la ciudad lejana es la del prólogo y su camino llega a Carmenca.
- **Rendimiento,** build de Linux, 1080p con el 3D al 83 %, girando sobre el sitio. El equipo estaba en uso por otros
  procesos, así que se alternaron la versión anterior y la nueva; las cifras de FPS son orientativas.

| Lugar | Antes | Ahora |
| --- | --- | --- |
| Explanada llena | 77–130 FPS, 0,88 M, 246 llamadas | 104–121 FPS, 1,00 M, 173 llamadas |
| Alto de la subida | — | 105–162 FPS, 0,82 M, 135 llamadas |
| Inicio de Carmenca | 102 FPS, 0,85 M, 132 llamadas | 111 FPS, 0,86 M, 132 llamadas |
La tabla se midió con la luz de amanecer. Con la de atardecer, cinco parejas alternadas en la explanada llena dan la
misma mediana: 111 FPS frente a 110.


## No verificado

- Jugarla de principio a fin: el recorrido se comprobó con un guion que coloca a Cusi en cada punto.
- La duración real y la build de Windows.
- `mision_esbozo` comparte este terreno y también cambia.
