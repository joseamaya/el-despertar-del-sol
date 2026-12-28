# Auditoría visual · hacia un realismo cinematográfico

**Fecha:** 2026-12-27 · **Estado:** propuesta, pendiente de decisión del desarrollador · **Base:** `main` en `4aa1dfc`

Referencias pedidas: *God of War* (2018), *A Plague Tale: Requiem* y *Hellblade II*. No se ha cambiado nada del juego.

## Conclusión
1. **Lo que más separa al juego de las referencias es el contenido, no los efectos.** Con todos los efectos encendidos, la misma escena se ve casi igual: hierba de triángulos anchos, laderas lisas, piedras facetadas y caras a oscuras.
2. **Los efectos de la lista no caben en el equipo de referencia.** Todos juntos, el juego baja a 15 FPS.
3. **Igualar esas referencias no es realista** para una persona con una GPU integrada: dependen de escaneos, captura de movimiento y equipos grandes. Sí es alcanzable una imagen coherente y cinematográfica, con materiales creíbles, luz dirigida y primeros planos que aguanten.
4. **Se propone empezar por una muestra** en la apertura de Carmenca, medida y jugada, antes de extender nada.

## 1. Estado actual
![Prólogo, centro, Carmenca, Combate, Vicaquirao e ichu de cerca](img/auditoria/estado-actual.jpg)

| Área | Qué hay | Valoración |
| --- | --- | --- |
| Render | Godot 4.7.2, Mobile, MSAA 4x, 3D al 83 %, niebla de altura, glow, AgX o Filmic por nivel | Bien ajustado a la GPU |
| Luz | Un sol con sombras y una paleta por nivel; luz ambiente de color casi plano | Buenos cielos; sombras sin volumen |
| Materiales | Nueve superficies generadas, de 1024 px, con relieve; rugosidad fija en piedra, tierra y paja | Correctos de lejos, pobres de cerca |
| Terreno | Generado por datos, con erosión en los cerros | Buena silueta lejana; laderas cercanas lisas |
| Vegetación | Ichu, hierba corta, maíz, matas y dos árboles, con viento | Hojas anchas, sin textura |
| Arquitectura | Kit propio de pirca, adobe e ichu | Coherente con 1438; aleros en dientes de sierra |
| Personajes | 17 modelos de 11 700 a 18 200 triángulos, tela simulada en Blender, piel de 2048 px | Buenas proporciones; piel y pelo flojos |
| Animación | Clips CC0 de UAL, mezcla por velocidad | Funcional; sin peso ni contacto con el suelo |
| Cámara | Tercera persona, fijado, planos de diálogo con corte | Buena base; todo enfocado por igual |

## 2. Principales deficiencias, por impacto
1. **Vegetación.** Cada hoja es un triángulo ancho de color casi plano. Ocupa gran parte de la pantalla y es lo que más delata el low poly.
2. **Lado en sombra.** Las caras a contraluz quedan casi negras (Cusi en Carmenca, el curaca en Combate) y las laderas en sombra son un azul uniforme. Falta luz de rebote.
3. **Contacto con el suelo.** Casas, muros y piedras parecen apoyados encima: sin oscurecimiento, tierra acumulada ni hierba al pie.
4. **Rocas y laderas.** En prólogo, centro y Carmenca siguen las piedras facetadas. Los peñones son blandos y las paredes de cerca, lisas. En Disputa, un peñón muestra puntos blancos en el borde.
5. **Personajes en primer plano.** Pelo en casco, piel sin relieve propio, telas de color puro sin desgaste, polvo ni sudor. La única expresión facial es el parpadeo.
6. **Animación.** Sin pies que se adapten a la pendiente, mirada, arranques ni frenadas; los golpes tienen poco peso.
7. **Color.** Carmenca se tiñe entera de naranja y el rojo de los unkus se satura: se pierde la separación entre figura y fondo.
8. **Humo.** De cerca y de lejos se ven bandas en zigzag.
9. **Composición.** Caminos rectos y grandes planos de suelo vacío en Carmenca, Combate y el centro; pocos elementos en primer término.

### Distancia con las referencias
| Tema | Referencias | Aquí | ¿Se puede acortar? |
| --- | --- | --- | --- |
| Materiales | Escaneos con muchas capas | Texturas generadas | Mucho, con materiales fotográficos CC0 |
| Vegetación | Densa y variada | Triángulos | Mucho |
| Luz indirecta | Calculada u horneada | Color ambiente | En parte, con aproximaciones baratas |
| Rostros y actuación | Captura de actores | Parpadeo | Poco: gestos sencillos |
| Animación | Captura propia, cientos de clips | 86 clips genéricos | En parte |
| Cámara y color | Dirección plano a plano | Ajustes por nivel | Mucho, y barato |

## 3. Limitaciones técnicas
**La GPU.** Intel UHD 770, 1080p con el 3D al 83 %, cámara girando, sin vsync, en el editor. Mediana de 120 cuadros; el límite para 60 FPS es 16,7 ms.

| Configuración | Quebrada de los presos | Centro |
| --- | --- | --- |
| **Mobile, como hoy** | **12,2 ms (82 FPS)** | **9,6 ms (105 FPS)** |
| Mobile + profundidad de campo | 16,0 ms (63) | 14,0 ms (71) |
| Forward+ sin efectos | 15,0 ms (66) | 14,7 ms (68) |
| Forward+ + niebla volumétrica | 16,2 ms (62) | 16,0 ms (63) |
| Forward+ + oclusión ambiental (SSAO) | 20,6 ms (49) | 19,9 ms (50) |
| Forward+ + reflejos (SSR) | 21,5 ms (47) | 20,5 ms (49) |
| Forward+ + luz indirecta de pantalla (SSIL) | 22,7 ms (44) | 21,5 ms (47) |
| Forward+ + iluminación global (SDFGI) | 57,6 ms (17) | 55,7 ms (18) |
| Forward+ con todo | 68,9 ms (15) | 65,8 ms (15) |

![Mobile, Forward+, SSAO, SSIL, niebla volumétrica y todo junto](img/auditoria/efectos.jpg)

- **Mobile no admite** SSAO, SSIL, SSR, SDFGI ni niebla volumétrica: Godot avisa y los ignora.
- **El margen real es menor.** Son vistas sin combate. En el cierre de F15, el paso de Carmenca dio 68–71 FPS de media y 46–51 en el 1 % más lento.
- **Efectos con ajustes de fábrica.** Afinarlos los abarataría, pero SDFGI triplica el límite.

**La arquitectura.**
- Los niveles se construyen al cargar, a partir de datos. Da coherencia y poco peso, pero `LightmapGI` se hornea en el editor sobre escenas ya hechas: usarlo pediría cambiar ese proceso.
- Todas las superficies comparten una lámina de 1024 px por material. Más detalle cuesta memoria y lecturas de textura.
- No hay oclusión ni niveles de detalle propios del kit; hay reducción automática de mallas y distancia máxima para las plantas.
- El presupuesto es de 1,2 M primitivas y 350 dibujos. El centro ya usa 1,10 M y 215: hierba y rocas nuevas tienen que **sustituir**, no sumarse.

**El proyecto.**
- El GDD §10 define «low poly detallado con iluminación cinematográfica». Este objetivo lo cambia y necesita una decisión escrita.
- F11 y F15 siguen abiertas, y F16 es la prueba de la demo.

## 4. Mejoras recomendadas
| Lo que pides | Cómo lograrlo en este equipo |
| --- | --- |
| Iluminación global e indirecta | Ambiente por orientación (cielo arriba, rebote de tierra abajo) en los materiales |
| Oclusión ambiental | Horneada en los vértices del kit; sombra de contacto al pie de casas, rocas y personas |
| Niebla volumétrica | Bancos de niebla y haces de luz en láminas, solo donde cuenten algo |
| Reflejos | Reflejo del cielo en el agua; sin SSR |
| Color | Tabla de color (LUT) por nivel, exposición revisada, rojos menos puros |
| Profundidad de campo | Solo en diálogos y planos de presentación |
| Materiales | Fotográficos CC0 para roca, tierra y pasto, con rugosidad variable y mezcla con el color de la paleta; paja, adobe y pirca, propios |
| Vegetación | Matas de ichu con textura recortada, tres o cuatro formas, secas y verdes, y luz a través de la hoja |
| Personajes | Relieve de piel, pelo por mechones, telas menos saturadas con polvo y desgaste, luz de relleno discreta |
| Animación | Pies sobre la pendiente, mirada a quien habla, arranque y frenada, reacción a golpes por dirección |
| Rostros | Cuatro o cinco gestos sencillos y movimiento de boca |
| Cámara | Planos de llegada a cada lugar y encuadres de diálogo con primer término; la de juego apenas se toca |

**Identidad histórica.** Los materiales descargados serían solo naturales (roca, tierra, pasto). Arquitectura, ropa, armas y objetos siguen siendo propios y pasan por `HISTORICAL_REFERENCES.md`. Cualquier planta o prenda nueva necesita fila aprobada.

## 5. Prioridad
| Mejora | Impacto | Trabajo | Coste en GPU |
| --- | --- | --- | --- |
| Luz ambiente, exposición y color | Alto | Bajo | Muy bajo |
| Ichu y hierba nuevos | Muy alto | Medio | Medio: hay que sustituir |
| Contacto con el suelo | Alto | Medio | Bajo |
| Rocas, laderas y suelo | Alto | Medio | Medio |
| Piel, pelo y telas | Alto en diálogos | Medio | Bajo |
| Enfoque y encuadre en diálogos | Medio-alto | Bajo | 4 ms, solo ahí |
| Aleros, muros y desgaste | Medio-alto | Medio | Bajo |
| Pies, mirada y transiciones | Medio-alto | Alto | Bajo (CPU) |
| Humo y niebla en láminas | Medio | Bajo | Medio |
| Gestos faciales | Medio | Alto | Bajo |
| Forward+ con SSAO y niebla | Bajo hoy | Medio | No cabe a 60 FPS |
| SDFGI | Bajo hoy | Bajo | Descartado |

Los costes sin cifra son estimaciones; se miden en la muestra.

## 6. Fases propuestas
Cada etapa termina con capturas antes/después desde la cámara del juego, medida de rendimiento y **tu partida**. La siguiente no empieza sin tu visto bueno.

| Etapa | Contenido | Se aprueba si |
| --- | --- | --- |
| **0 · Muestra** | Apertura de Carmenca: luz y color, ichu, suelo, rocas, una casa, Cusi y Vicaquirao, y su diálogo | Te convence la dirección y el paso sigue a 60 FPS |
| **1 · Luz y color** | Ambiente, contacto con el suelo y LUT en todos los niveles | Ninguna cara queda negra; cada nivel tiene su atmósfera |
| **2 · Naturaleza** | Hierba, rocas, laderas, agua, humo y niebla | No se reconocen piezas repetidas al caminar |
| **3 · Arquitectura** | Aleros, muros, desgaste y objetos | Aguanta a 2 m de distancia |
| **4 · Personajes** | Piel, pelo, telas y suciedad en todo el reparto | Aguantan un primer plano |
| **5 · Movimiento** | Pies, mirada, transiciones, golpes y gestos | Lo decides jugando: toca la sensación del combate |
| **6 · Presentación** | Llegadas, diálogos y momentos clave | El control no empeora |
| **7 · Opcional** | Calidad «Alta» con Forward+ para GPU dedicada | Hay un equipo donde probarla |

**Regla de rendimiento:** 60 FPS con salida a 1080p en la UHD 770. Si una mejora no cabe, se recorta otra o se descarta.

**Por qué Carmenca:** reúne diálogo, casas, ladera, ichu y la pelea más exigente. Si cabe ahí, cabe en el resto.

## Decisiones del desarrollador
1. **Dirección:** pasar del low poly detallado al realismo cinematográfico (GDD §10; sería la decisión `0030`).
2. **Equipo:** mantener la UHD 770 con Mobile, como se recomienda, o conseguir una GPU dedicada y reabrir `0004`.
3. **Materiales CC0:** permitir descargarlos. La alternativa es seguir solo con texturas propias, con un techo más bajo.
4. **Momento:** se recomienda cerrar antes F11 y F15, y hacer la muestra como fase nueva antes de la prueba de la demo (F16).

## Cómo se hizo y qué falta
- Se leyeron configuración, shaders, modelos, animación, cámara y medidas anteriores. Capturas de la vista de juego en ocho niveles.
- **Los rostros** son de una cámara de prueba, no de la de diálogo, que añade una luz suave.
- **La animación** se evaluó por su código y sus clips, no en movimiento en esta sesión.
- **Sin medir:** build exportada, Windows, GPU dedicada, combate con estos efectos y la memoria de los materiales nuevos.
- El 5 % más lento de la quebrada en Mobile dio 22,6 ms, peor que Forward+ (17,2): fue la primera prueba de la tanda y hay que repetirla.
