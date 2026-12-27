# F15 · Fluidez y diálogos

**Pedida el 2026-12-27**, tras repasar el video de la partida completa buscando mejoras. Es el primer
bloque de la lista; el desarrollador lo aprobó aunque la cámara de diálogo se sale de «paisaje y
ambiente».

## Qué cambió

| Mejora | Antes | Ahora |
| --- | --- | --- |
| Cámara de diálogo | Se quedaba detrás de Cusi, que tapaba a quien hablaba | Cada línea corta a un plano de quien habla, con la ciudad o el cerro detrás; al terminar vuelve la cámara del jugador |
| Movimiento | Cusi y la cámara avanzaban a 60 pasos por segundo: a 75 FPS, el 20 % de los cuadros repetía posición; a 100, el 36 % | 0 % a 50, 75 y 100 FPS |
| Bordes | Sin suavizado | MSAA 4x |
| Polvo al correr | Discos claros que el suelo cortaba en línea recta | Volutas rasgadas y tenues, apoyadas en el suelo |
| Entrada a un nivel | Un tirón de 40 a 115 ms a la vista | La pantalla de carga cubre los 8 primeros cuadros: ningún cuadro de más de 34 ms en los 7 s siguientes, en seis niveles |

## La cámara de diálogo

- `DialogueFraming` (nodo de `carmenca.tscn`, que heredan los demás niveles) escucha a
  `DialoguePlayer.line_shown`. `DialogueShot` calcula el plano y `resources/tuning/dialogue_shot.tres`
  guarda sus valores: distancia, ángulo, lente, luz de relleno.
- **Quién habla:** cada `SectorNpc` y cada `SectorPerson` lleva su `speaker`, y `EscortParty` los de
  los presos. `cast` dice, por nivel, dónde buscar. Quien no está en el nivel no se filma.
- Si una pared o una persona tapa la cara, prueba el otro lado y dos ángulos más abiertos.
- Los dos se giran uno hacia el otro. Los presos ya libres se detienen mientras Cusi habla.
- **Los pasos que muestran un lugar lo siguen mostrando** (el mirador de los presos, el Cusco desde
  Carmenca): solo se filma si `look_at` está a menos de 4 m de quien habla.
- Una luz suave junto a la cámara, solo durante el plano, evita los rostros negros a contraluz.

## El movimiento

`physics/common/physics_interpolation` está activa. La cámara del jugador se mueve en cada cuadro
siguiendo a Cusi tal como se dibuja, y no se interpola ella misma, para no retrasar el ratón.
**Al teletransportar algo hay que llamar a `reset_physics_interpolation()`**, o se ve pasar por el
camino durante un paso.

## Coste

Mediana por cuadro en el equipo de referencia, 1080p con el 3D al 83 %, alternando los ajustes en la
misma partida (540 cuadros por ajuste):

| Escena | Antes | Con interpolación y MSAA 2x | Con interpolación y MSAA 4x |
| --- | --- | --- | --- |
| Prólogo | 9,3 ms | 10,3 ms | 10,9 ms (91 FPS) |
| Carmenca, paso | 9,7 ms | 10,7 ms | 11,1 ms (90 FPS) |
| Presos, tercera pelea | 9,0 ms | 9,5 ms | 9,4 ms (106 FPS) |

Una primera medición, con solo «antes» y 4x, dio entre 1,2 y 2,3 ms de diferencia. El suavizado y la
interpolación cuestan, por tanto, de 0,5 a 2,3 ms. El peor caso conocido (la pelea del paso, 78 FPS
de media antes) sigue por encima de 60 según esa cuenta, pero con menos margen: la vegetación que se
añada a las laderas hay que medirla.

`tools/scene_benchmark.gd` dio ese día parones de segundos, también con la versión anterior: era el
escritorio, no el juego, y por eso se usa la mediana.

## No verificado
- La sensación al jugar, sobre todo el ratón con la cámara nueva y los cortes de los diálogos.
- Windows y monitores de más de 60 Hz.
- Los tirones sueltos de 0,1–0,2 s vistos en Provisiones y Presos: no se han vuelto a buscar.
