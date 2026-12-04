# 0018 · Dos de cada tres chancas llevan lanza

**Fecha:** 2026-12-04 · **Estado:** aceptada (decidida por el desarrollador)

## Contexto
`0017` fijó que los guerreros chancas llevan lanza larga desde el Capítulo I (Sarmiento,
cap. XXVIII), y el registro la da como su arma principal. En F9 (decisión 2 del backlog)
los lanceros entraron sustituyendo solo a parte de los de porra. Al jugar el capítulo, el
desarrollador vio que la mayoría seguía peleando con porra: 12 de 35 llevaban lanza.

Las opciones eran:
- **lanza como mayoría:** unos dos tercios;
- **todos con lanza:** lo más fiel a Sarmiento, pero todas las peleas se jugarían igual;
- **dejarlo como estaba.**

## Decisión
**Lanza como mayoría:** en cada nivel, al menos el 60 % de los chancas, y dos de cada tres
en el capítulo (24 de 35). La porra se queda como arma secundaria: Betanzos (cap. VI) da a
su ejército lanzas, pero también porras, hachas y hondas.

| Nivel | Con lanza | Con porra |
| --- | --- | --- |
| Carmenca | 7 de 10 | Los tres exploradores que hacen su ronda |
| A · Lo que se llevaron | 4 de 6 | El explorador de ronda y uno de los porteadores |
| B · Los presos | 5 de 7 | Uno del campamento y uno de la emboscada |
| C · Irse o quedarse | 2 de 3 | Uno |
| Ante los curacas | 6 de 9 | Uno en cada pelea y uno de los refuerzos |

## Consecuencias
- **Las peleas son más de mantener la distancia:** el lancero llega más lejos, prepara
  más el golpe y quita menos postura que la porra. Lo prueba el desarrollador.
- **La `0.2-slice` publicada no cambia.** Una build nueva de Carmenca suelta sí llevaría
  este reparto.
- **Una prueba lo vigila:** `tests/systems/test_chanca_weapons.gd`.

## Cuándo revisarla
- Si las peleas se vuelven demasiado difíciles o monótonas al probarlas.
- En la prueba con jugadores de F12.
