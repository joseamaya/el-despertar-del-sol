# Rendimiento · «Ante los curacas» (F10, tareas 9a y 9b)

**Fecha:** 2026-11-29 · **Equipo:** la GPU de referencia (Intel RPL-S, Vulkan) ·
**Renderer:** Mobile · **3D:** 83 %.

**Qué es:** la zona del combate visible. Mide 120 × 170 m: una ladera abierta cerca del
Cusco que sube unos 25 m.
- **La llegada, abajo:** unas casas y un corral; Cusi sube desde aquí con Vicaquirao.
- **La ladera:** larga y despejada, con ichu, piedras y peñas a los lados. Aquí se pelea
  dos veces; la segunda, más arriba.
- **El rellano, arriba:** un llano al final de un talud con peñas, desde el que miran los
  curacas (puntos `Curaca_1` a `Curaca_3`). Detrás, una loma.

Datos en `resources/levels/combate_layout.tres`; escena `scenes/levels/mision_combate.tscn`,
que hereda de Carmenca. El catálogo ya manda aquí la misión.

**Por qué una zona nueva y no la ladera de Carmenca:** lo decidiste con el plan; repetir
Carmenca habría sido volver al mismo sitio.

## Capturas

A la altura de los ojos de Cusi, salvo las dos últimas.

| | |
| --- | --- |
| ![Llegada](../img/f10/combate-llegada.jpg) La llegada | ![Media](../img/f10/combate-media.jpg) Media ladera, donde se pelea primero |
| ![Subida](../img/f10/combate-subida.jpg) Hacia el rellano, donde se pelea después | ![Rellano](../img/f10/combate-rellano.jpg) Desde el rellano: lo que ven los curacas |
| ![Lado](../img/f10/combate-lado.jpg) El talud con peñas bajo el rellano, desde un lado | ![Plano](../img/f10/combate-alto.jpg) Plano desde lo alto |

**Un ajuste tras las primeras capturas:** la ladera parecía llana y el rellano no se
distinguía. Ahora sube más (de 17 a 25 m), tiene un talud con peñas bajo el rellano y una
loma detrás.

**Desde el rellano, al fondo,** el suelo acaba en la llanura gris del horizonte, como en
las misiones A y C.

## Medido

Benchmark: el recorrido entero del camino (`--walk`), dos pasadas.

| | Pasada 1 | Pasada 2 |
| --- | --- | --- |
| FPS medios | 161,6 | 167,5 |
| 1 % más lento | 98 FPS | 122 FPS |
| Frames de más de 16,7 ms | 1 (17,1 ms) | 0 |
| Primitivas máx. | 0,35 M | 0,35 M |
| Draw calls máx. | 100 | 100 |

**Lo que dice:** es la zona más barata del capítulo. Sobra margen para los dos combates,
los aliados y los curacas de la 9b.

## Pruebas

`tests/world/test_mision_combate.gd`:
- el catálogo carga esta escena para `combate_visible`;
- están los puntos de la misión;
- ninguna casa ni objeto pisa el camino;
- los curacas quedan por encima de los dos combates y lejos de ellos, y el segundo combate
  está más arriba que el primero;
- desde la llegada se alcanzan por el navmesh todos los puntos, los sitios de aparición y
  los de los refuerzos.

## La misión (9b)

**La secuencia** (`resources/slice/mision_combate.tres`):
1. **Cusi sube por la ladera.** Vicaquirao le dice que mire arriba: los curacas han venido a
   ver de qué están hechos, y ahí bajan los exploradores.
2. **Primer combate:** 3 exploradores (uno con lanza) bajan ya lanzados contra Cusi.
3. **Segundo combate,** más arriba: 4 exploradores (dos con lanza) y 2 de refuerzo (uno
   con lanza). Punto de control entre los dos.
4. **Cusi sube al rellano** y un curaca habla por todos:
   - el del camino, si en la misión C se eligió «Quedaos»;
   - si no, el del valle, si se hizo su misión;
   - si no, el de los quilescachis.
5. Se vuelve al centro. Ganar sube a Aliado a cada ayllu ya ganado (`support_all_won`):
   con eso aparecen en el centro los hombres armados y vuelven los que se fueron (tarea 8).

**Los curacas que miran** son solo los que ya apoyan a Cusi (Simpatizante o más), de pie en
el rellano. Se ven desde la ladera (hasta 150 m).

**Los aliados,** según el Apoyo, en los dos combates. Llegan por detrás de Cusi y cada uno
se lleva a un explorador; el más cercano sigue siendo de Cusi. El aviso «¡Los hombres de los
curacas pelean a tu lado!» sale solo la primera vez.

| Quién | Cuántos |
| --- | --- |
| Del valle, si apoya | 1 |
| Quilescachis, si apoyan | 1 |
| Pueblo del camino, «Quedaos» | 2 |
| Pueblo del camino, «Que se vaya quien quiera» | 1 |
| Carmenca, si se liberaron las llamas | 1 |

Los hombres de los curacas llevan la ropa y la porra de los del centro; el de Carmenca, la de
comunero.

**Nuevo en el código:**
- **`SupportAllies` por grupos** (`SupportAllyGroup`): cada grupo dice cuántos vienen y con
  qué condición (un flag del nivel, como las llamas de Carmenca, o el Apoyo de su ayllu y
  flags del capítulo). Pueden venir a varias zonas. Carmenca pasa a ser un grupo y se juega
  igual.
- **Los flags del capítulo llegan al nivel** (`SliceDirector.chapter_flags`): los suyos y
  `done_<misión>` por cada misión hecha. Al terminar, el nivel devuelve solo sus propios
  flags.
- **Un fallo arreglado:** las misiones A, B y C heredaban de Carmenca a los comuneros del
  paso. Dentro del capítulo, con las llamas liberadas, habrían aparecido en el tercer
  combate de A y en la emboscada de B. Ahora ningún nivel salvo Carmenca y esta ladera trae
  aliados, y una prueba lo vigila.

**canon-check de los textos:**

| Clave | Afirmación | Estado | Etiqueta | Fuente / fila |
| --- | --- | --- | --- | --- |
| DLG_SHOW_START_1/2 | Los curacas miran; Cusi echa a los exploradores | Registrada | Licencia apoyada en las crónicas | «Exploradores chancas en la ladera… a la vista de los curacas» (F9) |
| DLG_SHOW_END_ROAD_1 | Los hombres del pueblo del camino van con Cusi | Registrada | Según los cronistas + Licencia | Misión C |
| DLG_SHOW_END_VALLEY_1 | El valle está con Cusi | Registrada | Licencia del juego | Misión A; «Curacas vecinos» |
| DLG_SHOW_END_QUILES_1 | Los quilescachis no guiarán a los chancas | Registrada | Según los cronistas + Licencia | Misión B (Sarmiento, cap. XXVII) |
| DLG_SHOW_END_2 | Los curacas mandan a su gente | Registrada | Según los cronistas | «Curacas vecinos» (Betanzos, cap. VII) |
| NOTICE_ALLIES_CURACAS | Los hombres de los curacas pelean con Cusi | Registrada | Según los cronistas | «Curacas vecinos» |

Ninguna entrada nueva para el registro.

**La partida del bot** (`--playthrough`) en la GPU de referencia, dos veces, en el peor caso
de aliados: los tres curacas y Carmenca apoyan, y «Quedaos» (`--support=1
--chapter-flag=disputa_quedarse`): 5 aliados.

| | Partida 1 | Partida 2 |
| --- | --- | --- |
| Terminada | Sí | Sí |
| Tiempo de juego | 136 s | 128 s |
| FPS medios | 163,1 | 162,7 |
| 1 % más lento | 85 FPS | 88 FPS |
| Frames de más de 16,7 ms | 2 | 2 |
| Primitivas máx. | 0,56 M | 0,59 M |
| Draw calls máx. | 164 | 169 |

**Los dos frames lentos** son siempre los mismos, al empezar cada combate:
- unos 32 ms en el primero, cuando aparecen a la vez 3 exploradores y 5 aliados;
- unos 22 ms en el segundo.

No se compilan shaders en ellos: es crear los guerreros. Es el mismo tirón que en la misión
C, mayor por los aliados. No se ha investigado.

## Sin verificar

- **Jugarla a mano:**
  - si la ladera se siente como una subida;
  - si se ve a los curacas desde abajo mientras se pelea;
  - si los aliados ayudan sin quitarle a Cusi el protagonismo.
- **El tirón de 32 ms** al empezar el primer combate: se nota o no.
- **Dentro del capítulo entero,** desde el centro: lo cubren las pruebas, no una partida.
