# F12 · Las cabezas de Cusi y Vicaquirao (semana 1, tarea 5)

**Fecha:** 2026-12-07 · **Estado:** hecha, **pendiente de tu decisión** (sección 5).
Base: la cara del chanca (`F12-cabeza-chanca.md`), que decidiste seguir el 2026-12-07, y la
guía de estilo (`F12-guia-estilo.md`, §4 y §5).

**Qué se probó:** si la misma cara por script sirve para los dos incas de la muestra, cada
uno con su carácter, antes de modelar su ropa.

## 1. Las cabezas

De izquierda a derecha: Cusi hoy, Cusi con la cabeza nueva, Vicaquirao hoy y Vicaquirao con
la cabeza nueva. Arriba de frente; abajo de perfil.

![Cusi y Vicaquirao, hoy y con la cabeza nueva](../img/f12/caras-incas.png)

**De cuerpo entero, en guardia:**
- la ropa es todavía la de hoy, las piezas de `CharacterOutfit`;
- solo cambian la cabeza y el tono de las juntas, que pasan al de la piel.

![Los cuatro en guardia](../img/f12/caras-incas-cuerpo.png)

## 2. Qué lleva cada uno

| | Cusi | Vicaquirao |
| --- | --- | --- |
| **Cara** | Joven: cejas y mentón suaves, nariz fina | Veterano: cejas marcadas, nariz ancha, pómulos, mentón y mandíbula más fuertes, ojos más estrechos |
| **Llauto** (GDD §5.1) | Tres vueltas finas de cordón: granate, amarillo y granate | Igual, en casi negro y rojo |
| **Orejeras de oro** | Sí (fila de las orejeras, F9) | No (guía, decisión 9.4) |
| **Pelo** | Corto, negro | Corto, con canas (guía §4, propuesta) |
| **Triángulos** | 1092 (cara 324, el resto pelo, llauto y orejeras) | 1012 |

- **Los colores** son los de su aspecto de hoy (guía §3), en `cusi_cabeza.tres` y
  `vicaquirao_cabeza.tres`.
- **El llauto** empezó como una banda gruesa y, con el pelo encima, parecía un bombín. Con
  tres vueltas finas apiladas se lee como una cinta enrollada.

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
  - la banda enrollada, que sirve para la del chanca y para el llauto;
  - las orejeras.
  - La pintura facial solo sale si se pide (`FaceShape(paint=True)`).
- **`tools/blender/garment_common.py`:** cargar el maniquí, copiar sus pesos, atar las piezas
  y exportar. Antes estaba dentro del script del chanca.
- **`tools/blender/inca_head.py`:** la cabeza de un inca. Cada personaje es un script corto
  con sus medidas: `pieces/cusi_cabeza.py` y `pieces/vicaquirao_cabeza.py`.
- **El chanca sale igual** tras la reorganización: los mismos 2308 triángulos.

**En el juego todavía no se ven.** En las capturas, la cabeza nueva va encima del aspecto de
hoy, quitando el llauto y las orejeras de piezas. Integrarlo es parte de vestirlos.

**Coste:** unas 1,5 horas de agente, con dos vueltas, la del llauto y la de un fallo del
script de captura (salían en pose T). Apunta tus horas de revisión para el informe de la
tarea 10.

## 5. Lo que tienes que decidir

1. **El pelo corto de los incas.** Es una propuesta mía, sin canon registrado:
   - **(a)** lo dejo como propuesta y busco en las crónicas cómo llevaban el pelo los incas
     antes de registrarlo. **Lo recomiendo,** por la regla 4 de `AGENTS.md`: no se inventan
     datos históricos;
   - **(b)** lo registras ya como licencia del juego;
   - **(c)** otro peinado.
2. **Las caras:** si te valen así, o quieres más diferencia entre Cusi y Vicaquirao (por
   ejemplo, una cicatriz o arrugas en Vicaquirao).
3. **El siguiente paso:** su ropa en Blender, el unku, la manta y la bolsa, para que dejen
   de ser bloques y se distingan en silueta.

**Lo flojo:**
- Junto a la oreja de Cusi, de perfil, queda una tira fina de pelo del corte de la oreja.
- La cara sigue siendo algo larga, como la del chanca.
