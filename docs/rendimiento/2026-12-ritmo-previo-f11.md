# F11 · Ritmo del capítulo: medición previa (tarea 10)

**Fecha:** 2026-12-01 · **Estado:** medición previa, antes de la 3b. La tarea 10 se repite con
el capítulo completo y con la partida del desarrollador (tarea 12).

**Cómo:** el bot de `scene_benchmark --playthrough` juega cada nivel del capítulo por
separado y en orden, con los flags que tendría tras las misiones anteriores. Lee cada línea
de diálogo 2,5 s y no puede morir. Los tiempos son de juego (`act_times`,
`slice_play_time`), sin cargas.

## Tiempos del bot

| Nivel | Bot | Combate dentro | Previsto (`capitulo-1.md`) |
| --- | --- | --- | --- |
| Prólogo | 0:44 | — | 10 min |
| Carmenca (suelto, con sus rótulos) | 4:44 | 1:40 | 20 min |
| A · Lo que se llevaron | 2:34 | 1:15 | 15 min |
| B · Los presos de Conchacalla | 4:31 | 1:17 | 15 min |
| C · Irse o quedarse | 1:05 | 0:27 | 15 min |
| Ante los curacas (apoyo 1, `disputa_quedarse`) | 2:20 | 1:35 | 10 min |
| El centro (5 visitas, **estimado**) | ~4–5 min | — | — |
| Susurpuquio (aún no está; por diseño) | — | — | ~5 min |
| **Total** | **~20 min** | **~6 min** | **90–100 min** |

Por tramos (s): Carmenca 74 de apertura, 52 de exploración, 100 de combate, 16 de apoyo y
16 de cierre; B, 110 de exploración y 67 de cierre; A, 46 de cierre.

## Lo que dice

- **Una persona** tarda entre 1,1 y 1,5 veces lo del bot (F4: el bot hizo Carmenca en 3:00
  y el desarrollador en 4:28). Con muertes y exploración, el capítulo quedaría en **unos
  25–40 min**. Ni con Susurpuquio, las huacas nuevas y los puentes de la 3c llega a 90.
- **Lo más corto:** C (1 min) y A (2,5 min), frente a 15 min previstos cada una.
- **La regla de §5** (ninguna parte pasa de 20 min sin combate) se cumple de sobra: el
  combate es algo menos de la mitad del tiempo. El problema es el contrario: todo pasa muy
  deprisa.
- **Encaja con la falta de continuidad** que notó el desarrollador
  (`docs/fases/F11-hilo-narrativo.md`): niveles de 1–4 min separados por cortes en seco se
  sienten como episodios sueltos.

## Sin verificar

- **Ante los curacas:** la primera pasada del bot se atascó en la segunda pelea (>150 s);
  la repetición terminó en 140 s. La máquina estaba muy cargada (carga 16,7), así que no se
  da por fallo del juego, pero hay que vigilarlo.
- **El centro:** el bot no lo juega; sus minutos salen de las distancias y los diálogos.
- **Jugado a mano:** no. Falta la partida cronometrada del desarrollador (tarea 12).

## Pendiente de decidir (desarrollador)

Si el criterio de salida de 90–100 min se mantiene (y hay que añadir contenido o alargar
las misiones) o se ajusta a lo que mide el capítulo. Se decide en la tarea 10, con el dato
de la partida del desarrollador.
