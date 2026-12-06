# F11 · Guía para repartir el Capítulo I (`0.3-capitulo-1`)

Cómo repartir la vista previa del capítulo entero a quienes jugaron la `0.2-slice` y lo
piden (`DECISIONS/0021`). No es la prueba de F13: esa va después del arte objetivo.

- **Descarga:** <https://github.com/joseamaya/el-despertar-del-sol/releases/tag/v0.3-capitulo-1>
  (pre-release; se publica con el OK del desarrollador, tras el merge de este cambio).
- **Archivos:** `el-despertar-del-sol-0.3-capitulo-1-windows.zip` y
  `el-despertar-del-sol-0.3-capitulo-1-linux.zip`.
- **Respuestas:** por mensaje, con las preguntas del final del mensaje. No hay encuesta
  nueva; si el desarrollador la hace, se pega aquí el enlace: `<ENLACE (opcional)>`.

## 1. Lo que hace el desarrollador

1. **Envía el mensaje de la sección 2 a cada persona por separado,** para que nadie lea
   las opiniones de los demás antes de jugar.
2. **No les expliques el juego.** Lo que no entiendan sin ayuda es lo que queremos saber.
3. **Pásame las respuestas** (texto, capturas, notas de voz) cuando tengas varias. Las
   registro en `docs/fases/F11-resultados-capitulo.md`, marcadas como «ya jugó la 0.2».

## 2. Mensaje para quien prueba (copiar y enviar)

> **¡Gracias por pedirlo!** Aquí tienes el **Capítulo I entero** de «Pachacútec: El
> Despertar del Sol». Dura unos **30–40 minutos**. El arte todavía es provisional: lo que
> juegas es cómo funciona el capítulo, no cómo se verá al final.
>
> **Descargar**
> 1. Entra en <https://github.com/joseamaya/el-despertar-del-sol/releases/tag/v0.3-capitulo-1>.
> 2. En «Assets», descarga el `.zip` de tu sistema:
>    - Windows: `el-despertar-del-sol-0.3-capitulo-1-windows.zip`.
>    - Linux: `el-despertar-del-sol-0.3-capitulo-1-linux.zip`.
> 3. Descomprímelo en una carpeta nueva (no encima de la 0.2).
>
> **Arrancar**
> - **Windows:** abre `el-despertar-del-sol.exe`. Si sale «Windows protegió su PC», pulsa
>   **Más información** y luego **Ejecutar de todas formas** (el juego no está firmado).
> - **Linux:** en una terminal, en esa carpeta: `chmod +x el-despertar-del-sol.x86_64` y
>   después `./el-despertar-del-sol.x86_64`.
>
> **Controles:** los mismos de la 0.2.
> - **Teclado y ratón:** moverse **W A S D**, cámara **ratón**, correr **Mayús**; ataque
>   ligero **clic izquierdo**, pesado **clic derecho**; fijar objetivo **Q** o **clic de la
>   rueda**; bloquear **mantén F** (parry: suéltala y vuelve a pulsarla justo antes del
>   golpe); esquivar **Espacio**; interactuar y pasar diálogos **E**; códice **Tab**; pausa
>   **Esc**.
> - **Mando (tipo Xbox):** moverse y cámara con los **sticks**, correr **pulsar el stick
>   izquierdo**; ataque ligero **RB**, pesado **RT**, bloquear **LB**, esquivar **B**;
>   fijar objetivo **pulsar el stick derecho**; interactuar **A**; códice **Back**; pausa
>   **Start**.
>
> **Qué hacer**
> 1. Elige **Nueva partida** y juega hasta los **créditos**, como lo harías normalmente.
>    Arriba a la izquierda verás qué tienes que hacer, y un rombo dorado te indica adónde
>    ir.
> 2. **Mira la hora al empezar y al terminar.** Me interesa cuánto dura.
> 3. El juego se guarda solo. Si lo cierras, **Continuar** te devuelve al último punto
>    guardado.
> 4. Si caes en combate, pulsa **R** (o **Start**) para reintentar.
>
> **Al terminar, contéstame por mensaje (no hace falta que sea largo):**
> 1. ¿Cuánto tardaste? ¿Llegaste a los créditos? Si no, ¿hasta dónde?
> 2. ¿Jugaste con teclado o con mando? ¿Windows o Linux?
> 3. ¿En algún momento no sabías qué hacer o adónde ir? ¿Dónde?
> 4. Del 1 al 5, ¿cómo se siente el combate? ¿Y la historia?
> 5. ¿Qué es lo que más te hizo notar que el juego no está terminado? (los personajes / el
>    escenario / la interfaz / las animaciones / el sonido / otro)
> 6. ¿Algo falló o se veía mal? Una captura ayuda mucho (tecla **Impr Pant**).
>
> **Aunque no llegues al final o el juego falle, cuéntame hasta dónde llegaste:** también
> me sirve.

## 3. Qué hay desde la 0.2 (para el desarrollador, no para enviar)

- **El capítulo entero:** el prólogo con la huida del Inca, Carmenca, el centro, las tres
  misiones de apoyo con su lugar y su hora, el combate visible y la noche de Susurpuquio
  con el final y los créditos (F8–F11).
- **Guardado y «Continuar»,** el códice con siete entradas y la piedra de la guerra como
  segunda huaca.
- **Lo que no cambia:** el arte, la música provisional y los efectos (F12 y después).

La pregunta 5 es la de la propuesta de arte (§6): su respuesta decide por dónde empieza
la muestra de F12.
