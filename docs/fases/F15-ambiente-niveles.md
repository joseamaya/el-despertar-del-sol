# F15 — Paisaje y ambiente en todos los niveles

Tarea 6 del backlog. Lo que se aprobó en la quebrada (`F15-muestra-quebrada.md`), llevado a los otros
siete niveles del Capítulo I.

![Prólogo, Carmenca y centro; el valle, el maíz y el pueblo; la ladera, Susurpuquio y las llamas](../img/f15/ambiente-niveles.jpg)

## Un ambiente por lugar

Cada nivel tiene su recurso en `resources/ambience/`: viento, nubes, suelo, polvo.

| Nivel | Carácter |
| --- | --- |
| Prólogo | Amanecer con nubes rosadas y viento suave |
| Carmenca | Nubes doradas, viento de ladera |
| Centro | Viento bajo entre las casas, pocas briznas; el ichu, tan escaso como antes |
| Ayllu del valle | Mediodía con más nubes, pasto más verde |
| Pueblo del camino | Tarde con nubes anaranjadas y más polvo |
| Combate visible | El viento más fuerte |
| Susurpuquio | Noche casi quieta, nubes tenues |

## Piezas nuevas

- **El maíz,** en Blender: hojas que se doblan, mazorca y penacho, movido por el viento.
- **La llama,** en Blender, con la lana de cada una. Sustituye a la de cajas en Carmenca y el pueblo.
- **El agua de los arroyos** corre, con algo de espuma. No estaba en la tarea: era lo que más
  desentonaba en la muestra. El canal de riego de Carmenca sigue como antes.

## Corregido de paso

- **El camino salía casi negro** con el sol bajo de Carmenca, y se doblaba contra las terrazas.
- **El ichu se apagaba** con el sol bajo: ahora recibe algo de luz de lado.

## Rendimiento

Equipo de referencia, 3D al 83 %, recorrido entero de cada nivel (2026-12-23). Presupuesto: 350 draw
calls y 1,2 M primitivas.

| Nivel | FPS medio | 1 % más lento | Draw calls máx. | Primitivas máx. | Equipo |
| --- | --- | --- | --- | --- | --- |
| Centro | 128 | 82 | 190 | 1,05 M | Libre |
| Centro, con todo el Apoyo | 127 | 90 | 230 | 1,11 M | Libre |
| Carmenca | 92 | 69 | 122 | 0,88 M | Cargado |
| Prólogo | 124 | 55 | 69 | 0,56 M | Algo cargado |
| Ayllu del valle | 115 | 63 | 105 | 0,59 M | Algo cargado |
| Pueblo del camino | 106 | 36 | 107 | 0,49 M | Cargado |
| Combate visible | 96 | 35 | 85 | 0,45 M | Cargado |
| Susurpuquio | 101 | 32 | 74 | 0,45 M | Cargado |

- **La media queda muy por encima de 60** en todos, y todos dentro del presupuesto.
- **Los tres últimos** no tienen una medición limpia: otros programas cargaban el equipo en las dos
  pasadas, y entre un 2 y un 9 % de los fotogramas pasó de 16,7 ms. Pintan menos que la quebrada, que
  con el equipo libre no bajó de 60. **Hay que repetirlos con el equipo libre** antes de cerrar F15.
- **Las peleas** de estos niveles no se midieron con el ambiente nuevo.
- Todas son de la primera build, salvo Carmenca y los tres últimos, de la final. Entre una y otra
  cambió la luz del camino y del ichu y el borde del camino junto a las terrazas.

## No verificado

- **La sensación al jugar** y la build de Windows.
- **En Susurpuquio,** el camino se distingue poco del suelo en la noche: míralo al jugar.
- Siguen igual que en la muestra: la sombra de las nubes no oscurece a los personajes ni las casas, y
  solo Cusi levanta polvo.
