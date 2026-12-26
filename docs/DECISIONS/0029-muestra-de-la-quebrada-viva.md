# 0029 · Muestra de geografía viva y gente distinta, en la quebrada de los presos

**Fecha:** 2026-12-26 · **Estado:** muestra aprobada para hacerse; su resultado, pendiente del desarrollador

## Contexto
- La `0.6-cusco` ya se jugó entera. Antes de cerrar F11, el desarrollador pidió revisar a fondo personajes y
  geografía, y aprobó empezar por los fallos y una muestra en la quebrada de los presos.
- La revisión señaló: corredores siempre rectos, ningún árbol, rocas facetadas repartidas por igual, un arroyo
  que parece una cinta, el mismo horizonte en varios niveles, caras casi iguales y un solo chanca.

## Decisión
- **Se amplía F15** con esta muestra (tareas 14 y 15 del backlog). El paisaje nuevo, solo en `mision_presos`.
- **Los sectores pueden serpentear** (`SectorLayout.bends`) y tener terreno silvestre (`wild`). Sin esos datos,
  un nivel queda como estaba.
- **Los personajes son compartidos**, así que rostros, parpadeo y variantes chancas se ven en todos los niveles.
- Extenderlo a los demás niveles se decide **después de jugar la muestra**.

## Consecuencias
- El camino de la quebrada pasa de 232 a 248 m (un 7 % más): apenas cambia el tiempo de la partida que falta
  cronometrar para F11.
- Árboles y peñones suman primitivas. El centro ya supera un poco su presupuesto: antes de llevarlos allí hay
  que ahorrar.
- Los árboles necesitan fila en `HISTORICAL_REFERENCES.md`. Propuestas en `docs/fases/F15-quebrada-viva.md`.
