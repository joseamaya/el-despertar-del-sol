# F15 · El hilo de los diálogos

**Fecha:** 2026-12-28 (tarea 20). **Estado:** textos aprobados por el desarrollador; falta jugarlos.

Al jugar el capítulo, el desarrollador vio que en Carmenca Vicaquirao le cuenta a Cusi que el Inca se fue, cuando Cusi
acaba de despedirse de él en el prólogo. Ese diálogo es anterior a la despedida. Se revisaron todos los del capítulo en
el orden en que se juegan, con dos preguntas: ¿Cusi ya lo sabe?, ¿contradice lo que se ha visto o dicho?

| Clave | Antes | Problema | Ahora |
| --- | --- | --- | --- |
| `DLG_OPENING_2` | «Viracocha se ha ido a Xaquixaguana con Urco y su corte. Dicen que el Cusco ya está perdido.» | Cusi lo vio irse | «Los que se quedaron preguntan quién los va a defender.» |
| `DLG_OPENING_3` | «Esos humos son los chancas. Uscovilca viene desde Andahuaylas.» | Presenta a los chancas desde cero | «Y esos humos son los chancas. Uscovilca ya viene.» |
| `DLG_OPENING_4` | «Entonces nos quedamos nosotros.» | Ya lo decidió ante su padre | «Los defenderemos nosotros.» |
| `DLG_DISP_GO_1` | «El Inca se ha ido a Caquia Xaquixaguana, y con él los más de los pueblos de alrededor.» | Cusi lo sabe, y Apo Mayta dice que los curacas no huyeron | «El Inca ya se puso a salvo. Si él no espera a los chancas, ¿por qué vamos a esperarlos nosotros?» |
| `HUB_PRISONERS_2`, `DLG_PRES_FREED_1` | Los chancas quieren «el camino al Cusco» | Acampan sobre Carmenca, con la ciudad a la vista | Quieren «otra entrada al Cusco» (el curaca), «otro camino» (el preso) |
| `HUB_PEOPLE_WARRIOR` | «Si vuelven los chancas, bajarán por Carmenca.» | No se han ido | «Cuando bajen los chancas, será por Carmenca.» |
| `HUB_PEOPLE_CURACAS` | «Los curacas no vendrán hasta ver quién gana.» | Están en la plaza | «Los curacas han venido, pero solo a mirar.» |
| `HUB_SUPPORT_VALLE` | «Hemos vuelto a casa. Lo que dejaron los chancas, lo guardamos para tus hombres.» | No se fueron | «Los depósitos están llenos otra vez. Guardamos una parte para tus hombres.» |
| `HUB_SUPPORT_CAMINO_STAY` | «Aquí siguen nuestras chacras, y aquí seguimos nosotros.» | Lo dicen en el Cusco | «Allá siguen nuestras chacras, y allá sigue nuestra gente.» |

`DLG_OPENING_3` va ahora antes que `DLG_OPENING_2`, para que «Los defenderemos nosotros» responda a la gente que se quedó
y no a los chancas.

La versión en inglés cambia igual. Solo la «otra entrada al Cusco» es nueva para el canon: está en
`HISTORICAL_REFERENCES.md` como licencia del juego.

**Queda como estaba:** la introducción dice «Cusi Yupanqui se queda» antes de que el jugador lo elija ante su padre.
