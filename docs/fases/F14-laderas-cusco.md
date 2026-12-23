# F14 — El Cusco, en una ladera y no en un hoyo

Lo viste al jugar (2026-12-23): en el Cusco había casas sobre muros exageradamente altos.

![El norte y el sur desde el centro, antes (izquierda) y ahora (derecha)](../img/f14/laderas-cusco.jpg)

## La causa

No eran muros, sino el borde del nivel. Al norte y al sur, el terreno subía de golpe entre 7 y 14 m
para que Cusi no pudiera salir, y encima estaban las casas de fondo. Al este y al oeste, unos 6 m. No
encajaba con el diseño del centro («sin grandes muros»), ni con el valle, que se abre hacia abajo.

## El arreglo: laderas (elegido por ti, 2026-12-23)

| Lado | Antes | Ahora |
| --- | --- | --- |
| Norte, hacia Carmenca | Corte de 7–14 m | Ladera que sube 10 m en 60, con tres terrazas de pirca de 1,6 m |
| Sur, hacia el valle | Corte de 7–14 m | El terreno baja 5 m y se abre al valle, con casas dispersas |
| Este y oeste | Talud de 6 m | Orilla de 2,5 m tras cada canal y una pendiente suave |

- **Los caminos siguen** cuesta arriba y valle abajo, en vez de acabar contra la pared.
- **Las casas de fondo** son 130 (antes 121): 56 siguen en su sitio, a los lados, y 74 son nuevas.
- **El fondo es propio** (`centro_backdrop.tres`). El de Carmenca ponía otra ciudad de 420 casas en
  el valle; con el corte no se veía. Ahora hay 63 casas repartidas y campos.

## El límite del nivel

- **Norte:** la primera terraza. Se puede subir su escalera, pero no pasar de ella.
- **Sur:** un muro bajo de pirca, con una abertura para el camino.
- **Este y oeste:** la orilla de los canales, demasiado empinada para subirla.
- **Muros invisibles,** solo en cuatro sitios sin otro obstáculo: el final de la escalera, la abertura del
  sur y los dos canales. Son un campo nuevo de `SectorLayout` (`limits`); los caminos que solo se ven
  son otro (`roads`).

`tests/world/test_centro_edges.gd` comprueba que no hay cortes, que las casas no cuelgan de las terrazas
y que no se puede salir, ni por la malla de navegación ni por choque. Aparte, 1020 recorridos
con el cuerpo de Cusi empujando hacia fuera por todo el borde: ninguno sale.

## Histórico

La ciudad entre dos arroyos y Carmenca en la ladera ya están en el registro. El perfil de la ladera, el
número y la altura de las terrazas y las casas del valle no tienen fuente consultada: **licencia del
juego**. Aprobaste esta fila (2026-12-23) y ya está en `HISTORICAL_REFERENCES.md`:

> El Cusco de 1438 sube hacia Carmenca en una ladera con terrazas bajas de pirca y casas, y hacia el
> sureste se abre al valle, con casas dispersas y campos | Licencia del juego, sin fuente consultada:
> pendientes, terrazas y casas; apoyada en «Carmenca en la ladera noroeste sobre el Cusco». Revisar con
> especialista | F14 (`fases/F14-laderas-cusco.md`)

## Rendimiento

Build exportada, 3D al 83 %, recorrido del centro (2026-12-23):

| | Antes | Ahora | Ahora, con todo el Apoyo | Límite |
| --- | --- | --- | --- | --- |
| Draw calls | 178 | 187 | 227 | 350 |
| Primitivas | 0,83 M | 1,01 M | 1,08 M | 1,2 M |
| FPS medios | 131–133 (cierre de F14) | 135 | 62, con el equipo saturado | 60 |
| FPS, 1 % bajo | 64–85 (cierre de F14) | 57 | No fiable | — |

- **La medida es provisional:** el equipo estaba muy cargado con otros programas. Solo una pasada de las
  nuevas (135) tuvo pocos a la vez, y no hay un «antes» limpio de ese mismo rato.
- **Queda menos margen de primitivas** en el centro: 0,12 M en el peor caso.

Pasan las 792 pruebas (786 y las seis nuevas); lint y formato, limpios.

## Lo que no se pudo verificar

- **Una partida.**
- **Los FPS con el equipo libre,** sobre todo con todo el Apoyo.
- **El video promocional y las builds** (cierre de F14 y 0.4) son anteriores: muestran los cortes.
