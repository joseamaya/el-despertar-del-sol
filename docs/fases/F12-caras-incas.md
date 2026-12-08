# F12 · Las cabezas de Cusi y Vicaquirao (semana 1, tarea 5)

**Fecha:** 2026-12-07 · **Estado:** hecha. El canon del pelo y el llautu está **decidido** por el
desarrollador (2026-12-07): los puntos 1–3 de la sección 5.1, y Vicaquirao sin linaje inca
(opción b). Está registrado en `HISTORICAL_REFERENCES.md` y las cabezas ya lo siguen. Queda
lo de la sección 6.
Base: la cara del chanca (`F12-cabeza-chanca.md`), que decidiste seguir el 2026-12-07, y la
guía de estilo (`F12-guia-estilo.md`, §4 y §5).

**Qué se probó:** si la misma cara por script sirve para los dos incas de la muestra, cada
uno con su carácter, antes de modelar su ropa.

## 1. Las cabezas

De izquierda a derecha: Cusi hoy, Cusi con la cabeza nueva, Vicaquirao hoy y Vicaquirao con
la cabeza nueva. Arriba de frente, en medio de perfil y abajo de espaldas.

![Cusi y Vicaquirao, hoy y con la cabeza nueva](../img/f12/caras-incas.png)

**De cuerpo entero, en guardia:**
- la ropa es todavía la de hoy, las piezas de `CharacterOutfit`;
- solo cambian la cabeza y el tono de las juntas, que pasan al de la piel.

![Los cuatro en guardia](../img/f12/caras-incas-cuerpo.png)

## 2. Qué lleva cada uno

| | Cusi | Vicaquirao |
| --- | --- | --- |
| **Cara** | Joven: cejas y mentón suaves, nariz fina | Veterano: cejas marcadas, nariz ancha, pómulos, mentón y mandíbula más fuertes, ojos más estrechos |
| **Llautu** (GDD §5.1; Garcilaso, I-XXII) | Cuatro vueltas de trenza fina: granate, amarillo, negro y blanco | Cuatro vueltas, todo negro: el de los vasallos |
| **Orejeras de oro** | Sí (fila de las orejeras, F9) | No (guía, decisión 9.4) |
| **Pelo** | Muy corto, de un dedo, negro (linaje del Inca) | Más largo, hasta media oreja (vasallo), con canas (propuesta de diseño) |
| **Triángulos** | 1292 (cara 324, el resto pelo, llautu y orejeras) | 1220 |

- **Los colores** son los de su aspecto de hoy (guía §3), en `cusi_cabeza.tres` y
  `vicaquirao_cabeza.tres`.
- **El llautu** empezó como una banda gruesa y, con el pelo encima, parecía un bombín. Con
  vueltas finas apiladas se lee como la guirnalda que describe Garcilaso.
- **Sin borla:** la de Cusi sería la del heredero, y en 1438 el heredero es Urco.

## 3. La silueta, a 15 m

De izquierda a derecha: el chanca, Cusi y Vicaquirao.

![Silueta del chanca, Cusi y Vicaquirao](../img/f12/silueta-chanca-e-incas.png)

- **El chanca y los incas se distinguen:** trenzas y unku largo frente a pelo corto y unku
  en bloque.
- **Cusi y Vicaquirao todavía se parecen mucho:** llevan el mismo cuerpo y las piezas de
  ropa de hoy. Lo que los separará es su ropa y, en Vicaquirao, un cuerpo más ancho y
  pesado (guía §4). Se repite la prueba cuando estén vestidos.

## 4. Cómo está hecho

**El código de Blender, reorganizado** para que el chanca y los incas compartan piezas:
- **`tools/blender/head.py`** (antes `face.py`):
  - la cara;
  - el gorro de pelo ajustado al cráneo, con un corte opcional en las orejas y en la nuca para
    el pelo corto;
  - la banda enrollada, que sirve para la del chanca y para el llautu;
  - las orejeras.
  - La pintura facial solo sale si se pide (`FaceShape(paint=True)`).
- **`tools/blender/garment_common.py`:** cargar el maniquí, copiar sus pesos, atar las piezas
  y exportar. Antes estaba dentro del script del chanca.
- **`tools/blender/inca_head.py`:** la cabeza de un inca. Cada personaje es un script corto
  con sus medidas: `pieces/cusi_cabeza.py` y `pieces/vicaquirao_cabeza.py`.
- **El chanca sale igual** tras la reorganización: los mismos 2308 triángulos.

**En el juego todavía no se ven.** En las capturas, la cabeza nueva va encima del aspecto de
hoy, quitando el llautu (pieza `Llauto`) y las orejeras de piezas. Integrarlo es parte de vestirlos.

**Coste:** unas 1,5 horas de agente, con dos vueltas, la del llautu y la de un fallo del
script de captura (salían en pose T). Apunta tus horas de revisión para el informe de la
tarea 10.

## 5. El pelo y el tocado de los incas: lo que dicen las fuentes

Buscado a petición tuya (2026-12-07).
- **Lo leído:** Garcilaso, *Comentarios reales*, lib. I, caps. XXII («Insignias favorables
  que el Inca dió a los suyos») y XXIII («Otras insignias mas favorables»), en la ed. de
  1800 de Wikisource.
- **Comprobado por mí en el texto:** los pasajes de la tabla.
- **No leído:** Cobo y Guamán Poma.

| Elemento | Qué dice | Fuente |
| --- | --- | --- |
| **Pelo del Inca y su linaje** | Manco Cápac y sus descendientes «andaban tresquilados, y no traian mas de un dedo de cabello», cortado con navajas de pedernal | Garcilaso, I-XXII |
| **Insignias reales** | El llautu, el trasquilado y las orejas horadadas eran «insignias de la persona real» | Garcilaso, I-XXII |
| **El llautu del Inca** | Una trenza «de muchas colores», de un dedo de ancho y algo menos de grueso, que daba «quatro ó cinco bueltas» a la cabeza, como una guirnalda | Garcilaso, I-XXII |
| **El llautu de los vasallos** | Se les concedió, pero «de un color solo y que fuese negro» | Garcilaso, I-XXII |
| **El pelo de los vasallos** | Cada nación con su forma de pelo, para distinguirse: coleta a la oreja, a media oreja o más corta, pero nadie tan corto como el Inca | Garcilaso, I-XXII |
| **Las orejeras de los vasallos** | Agujero que no llegase a la mitad del del Inca, y cosas distintas en él según la nación | Garcilaso, I-XXIII |
| **La borla** | La del Inca, colorada, de sien a sien; la del príncipe heredero, amarilla y menor | Garcilaso, I-XXIII |

**Una cautela:** Garcilaso escribe en 1609 y atribuye las insignias a Manco Cápac, un
origen mítico. Llevarlo a 1438 es una inferencia, como con Cieza y los chancas.

### 5.1. Lo que propongo

**Para registrar como «Según los cronistas»:**
1. **Cusi, del linaje del Inca, lleva el pelo muy corto,** de un dedo. Es lo que ya tiene la
   cabeza nueva (9 mm), así que no cambia nada.
2. **El llautu de Cusi, una trenza de muchos colores en cuatro o cinco vueltas.** Cambiaría
   la cabeza nueva, que tiene tres vueltas y dos colores, por cuatro o cinco vueltas de
   colores alternos. Los colores concretos serían licencia; propongo los de su aspecto de
   hoy, granate y amarillo, con negro y blanco.
3. **Cusi sin borla en el Capítulo I.** La borla colorada es del Inca, y la amarilla del
   heredero, que es Urco. Encaja con lo que ya está en la guía (§8: nada de lujo imperial).

**Depende de ti: el pelo y el llautu de Vicaquirao.** Las fuentes leídas no dicen si es del
linaje del Inca.
- **(a)** **Si es de linaje inca:** pelo muy corto y llautu de colores, como Cusi.
- **(b)** **Si no lo es:** llautu negro de un solo color y pelo algo más largo, por ejemplo a
  media oreja. Es lo que dice Garcilaso de los vasallos honrados. Encaja con que hoy no
  lleve orejeras.
- Lo recomiendo, pero no me toca decidirlo: es canon (regla 4).

Con tu respuesta añado las filas a `HISTORICAL_REFERENCES.md`, ajusto las cabezas y paso
`canon-check`.

**canon-check:**
- **Ya registradas:** las cuatro filas nuevas (pelo de Cusi, llautu de Cusi, Vicaquirao y la
  borla) y la de las orejeras (F9).
- **Del GDD §5.1:** el llautu y las orejeras de Cusi.
- **Sin contenido histórico:** las canas de Vicaquirao, que son una propuesta de diseño.
- **Grafía:** `llautu`, la de Garcilaso. El GDD escribe «llauto», que es la misma prenda.

## 6. Lo que tienes que decidir

1. **Las caras:** si te valen así, o quieres más diferencia entre Cusi y Vicaquirao (por
   ejemplo, una cicatriz o arrugas en Vicaquirao).
2. **El siguiente paso:** su ropa en Blender, el unku, la manta y la bolsa, para que dejen
   de ser bloques y se distingan en silueta.

**Lo flojo:**
- Junto a la oreja de Cusi, de perfil, queda una tira fina de pelo del corte de la oreja.
- La cara sigue siendo algo larga, como la del chanca.
