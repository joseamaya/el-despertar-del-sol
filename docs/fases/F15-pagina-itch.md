# Página de itch.io · textos, capturas y lista de publicación

**Fecha:** 2026-12-27 · **Decisión:** `DECISIONS/0031` · **Estado:** **pública desde el 2026-12-28** en
`https://joseamaya.itch.io/el-despertar-del-sol`, por decisión del desarrollador.

Lo marcado con `<…>` lo completa el desarrollador. La cuenta, el formulario y el botón de publicar
también son suyos.

## 1. Antes de publicar

Se publicó con las casillas vacías aún pendientes: ahora se resuelven con la página abierta. Comprobado sin cuenta, nada
más publicarla: la página abre y las dos descargas son idénticas a la build.

- [x] **Elegir la build.** `0.7-demo`, exportada el 2026-12-28 de `main` en `f3d3e37` (PR #226 a #230), en
  `build/demo-itch/` (no se versiona). Reemplaza a las del 27, que están en `build/demo-itch/anteriores/`: no tienen
  las laderas nuevas, la muestra de Carmenca, el pelo ni las armas. Si `main` cambia antes de publicar, se exporta de
  nuevo y se repasan las capturas.
- [x] **Cambiar en el borrador la portada, las cinco capturas y los créditos** (Poly Haven). Hecho el 2026-12-28.
- [x] **Subir la build al borrador.** Hecho el 2026-12-28 con `butler`, canales `windows` y `linux`, versión `0.7-demo`.
  Cada `.zip` lleva un `LEEME.txt`: con un solo archivo, itch.io entrega el ejecutable suelto, sin comprimir y, en
  Linux, sin permiso de ejecución. Para actualizar: `butler push <carpeta> joseamaya/el-despertar-del-sol:windows`.
- [x] **Subir la `0.8-demo`,** que es la que muestra el video. Pública desde el 2026-12-30, por decisión del
  desarrollador; descargada sin cuenta, es idéntica a la build. Exportada el 2026-12-30 en `build/demo-itch/0.8-demo/` (no se
  versiona), de `main` en `85ca57d` (PR #244): aspecto de Carmenca en todos los niveles, visión de la huaca, visión de
  Susurpuquio, un solo Cusco, cámara corregida y aliados que matan. Reemplaza a la de `b127061`, que está en
  `build/demo-itch/anteriores/0.8-demo-b127061/`. Antes de subirla, el bot terminó en la build de Linux los siete niveles
  probados (el centro solo se cargó). En Presos, una de seis partidas se atascó: el bot empujaba en línea recta contra
  `Preso_2`, que estaba entre él y `Preso_1`. Un jugador lo rodea; el arreglo sería del bot.
- [ ] **Decidir si la `0.8.2-demo` reemplaza a la `0.8-demo`.** Exportada el 2027-01-02 en `build/demo-itch/0.8.2-demo/`, de
  `main` en `99f2b1c`, ya con la escolta de Cusi (PR #253); la primera exportación de ese día, sin ella, está en
  `anteriores/0.8.2-demo-sin-escolta/`. El bot terminó en la build de Linux las cuatro misiones con escolta, y la de los
  presos también con el guerrero leal. Lleva lo de la `0.8.1-demo`, que no se llegó a subir (Asto Huaraca
  y Tomay Huaraca en los diálogos y en el códice, frases al pasar que no se cortan), y dos arreglos: los chancas caen y quedan
  tendidos en vez de hundirse bajo el suelo, y la respuesta que rechaza las llamas. Sin subir. `DECISIONS/0031` pide no
  cambiar la build mientras se reparte, salvo un fallo que impida terminar: subirla sería otra excepción.
- [x] **Renovar las capturas y la portada** con la `0.8-demo`. Hecho el 2026-12-30 (sección 5).
- [ ] **Decidir la etiqueta `low-poly`:** el GDD §10 ya dice «realismo cinematográfico» (`DECISIONS/0030`).
- [ ] **Jugar esa build entera en Windows, con reloj.** La `0.6-cusco` ya se jugó entera en Windows, pero sin
  cronometrar, y los arreglos posteriores no se han probado allí. Cierra también lo que falta de F11.
- [ ] **Probar los `.zip` finales:** descomprimirlos en una carpeta nueva y arrancar el juego, en Windows y en Linux.
- [ ] **Vigilar la carga de Carmenca:** al comprobar el build del 2026-12-30, dos arranques con ventana no terminaron de
  cargarla en el tiempo dado (100 y 40 s), con otro programa usando la GPU. No se pudo repetir en diez cargas seguidas,
  tres de ellas con la caché de shaders vacía. Causa sin confirmar. Tampoco se repitió en otras ocho cargas del mismo
  día, antes de subirla, con dos juegos abiertos a la vez.
- [ ] **Corregir la duración de la página** con ese tiempo. «30–40 minutos» es una estimación.
- [ ] **Crear la encuesta** y pegar el enlace, o quitar esa línea. La de F5 es de otra versión.
- [ ] **Confirmar el texto sobre IA** (sección 4).
- [ ] **Subir el video a YouTube** si se quiere en la página: `build/trailer/promo-realismo/promo-horizontal.mp4`
  (78 s). Es de `main` `9f5ac2a` y cierra con el enlace de itch.io: antes hay que subir una build con lo que enseña.

## 2. Campos del formulario

| Campo | Valor propuesto |
| --- | --- |
| Título | Pachacútec: El Despertar del Sol |
| Descripción corta | Acción y aventura en el Cusco de 1438. Tu padre, el Inca, se va. Tú te quedas a defenderlo. |
| Tipo | Juego descargable (no versión web) |
| Estado | En desarrollo |
| Precio | **No payments**. Viene marcado «$0 or donate», que pide una donación antes de descargar |
| Dirección | `https://joseamaya.itch.io/` + nombre corto, por ejemplo `el-despertar-del-sol` |
| Archivos | Un `.zip` para Windows y otro para Linux (85–95 MB; el límite es 1 GB), cada uno marcado con su sistema |
| Género | Acción |
| Etiquetas (máximo 10) | action-rpg, historical, third-person, singleplayer, 3d, low-poly, story-rich, inca, peru, godot |
| Instrucciones de descarga | El apartado «Cómo jugar» de la sección 3: el formulario tiene un campo propio |
| Uso de IA | «Yes», más el texto de la sección 4 |
| Idiomas | Español e inglés. No sale en el formulario de creación; se busca después de guardar |
| Controles | Teclado y ratón; control tipo Xbox. Tampoco sale al crear |
| Comentarios | Activados |
| Visibilidad | Pública, sin contraseña: cualquiera puede descargar y jugar. Se activa después del primer guardado, que queda en borrador |

Guardado en itch.io como borrador (*Draft*) el 2026-12-27 y público desde el 28, con la portada y las capturas nuevas y la
build `0.7-demo` (`0.8-demo` desde el 2026-12-30), sin encuesta ni video: `https://joseamaya.itch.io/el-despertar-del-sol`. Todas las etiquetas existen
en itch.io salvo `inca` y `peru`, que se añadieron como nuevas. El uso de IA pide marcar tipos: se marcaron
«Graphics», «Text & Dialog» y «Code», y el texto de la sección 4 va en su propio campo.

## 3. Descripción (para pegar)

> **El ejército chanca avanza hacia el Cusco. El Inca Viracocha abandona la ciudad con su heredero. Su otro hijo,
> Cusi Yupanqui, se queda.**
>
> *Pachacútec: El Despertar del Sol* es un juego de acción y aventura en tercera persona, ambientado en los Andes
> hacia 1438 e inspirado en las crónicas. Esta demo gratuita trae el **Capítulo I completo**: unos 30–40 minutos,
> desde la partida del Inca hasta la noche de Susurpuquio.
>
> **Qué vas a hacer**
> - **Pelear cuerpo a cuerpo** con champi y escudo: golpea, bloquea en el último instante, esquiva y remata.
> - **Ganarte a los curacas.** Esperan a ver quién gana. Si los ayudas, su gente peleará a tu lado.
> - **Decidir** qué le dices a un pueblo dividido entre irse con el Inca o quedarse contigo.
> - **Dejar ofrendas en las huacas** y ver lo que quizá sea una visión.
> - **Descubrir qué cuentan las crónicas.** El códice separa lo documentado, lo que dicen los cronistas y lo que
>   inventa el juego.
>
> **Es un juego en desarrollo**
> - La música y parte de los efectos son provisionales.
> - El control (gamepad) funciona, pero no se ha probado en el capítulo entero.
> - Solo se ha medido el rendimiento en un equipo: Intel Core i7-13700 con gráfica integrada, en Linux. Si va
>   lento, baja la calidad gráfica en **Pausa → Ajustes**.
>
> **Cómo jugar**
> 1. Descarga el `.zip` de tu sistema y descomprímelo en una carpeta nueva.
> 2. **Windows:** abre `el-despertar-del-sol.exe`. Si aparece «Windows protegió su PC», elige **Más información →
>    Ejecutar de todas formas**. Sale porque el juego no está firmado.
> 3. **Linux:** ejecuta `./el-despertar-del-sol.x86_64`. Si no arranca, dale permiso antes con
>    `chmod +x el-despertar-del-sol.x86_64`.
>
> **Controles**
>
> | Acción | Teclado y ratón | Control (tipo Xbox) |
> | --- | --- | --- |
> | Moverse / cámara | W A S D / ratón | Sticks |
> | Correr | Mayús | Pulsar el stick izquierdo |
> | Ataque ligero / pesado | Clic izquierdo / derecho | RB / RT |
> | Bloquear | Mantener F | LB |
> | Esquivar | Espacio | B |
> | Fijar objetivo | Q o clic de la rueda | Pulsar el stick derecho |
> | Interactuar | E | A |
> | Códice / pausa | Tab / Esc | Back / Start |
>
> **Cuéntame qué te pareció**
> Deja un comentario o responde la encuesta: `<ENLACE A LA ENCUESTA>`. Ayuda mucho saber:
> 1. ¿Hasta dónde llegaste y cuánto tardaste?
> 2. Del 1 al 5, ¿cómo se siente el combate?
> 3. ¿En qué momento no supiste qué hacer?
> 4. ¿Algo falló? Di si juegas en Windows o Linux y qué tarjeta gráfica tienes.
>
> **Historia y licencias**
> La historia sigue sobre todo a Juan de Betanzos, con episodios de Sarmiento de Gamboa, Cieza de León y Cristóbal
> de Molina. Las crónicas no siempre coinciden, y el juego inventa y reordena cosas: el códice lo indica.
>
> **Créditos**
> - Un juego de Miguel Amaya, hecho con Godot Engine (licencia MIT).
> - Base de personajes y animaciones: Quaternius (CC0).
> - Fotografías de roca, tierra y pasto: Poly Haven (CC0).
> - Música provisional: «Peru Style 3», Tozan (CC0).
> - Sonidos: Kenney, IgnasD, TinyWorlds, DrTrumpet, PagDev y Ted Kerr (CC0).
> - Caracola: [«Conch shell»](https://commons.wikimedia.org/wiki/File:Conch_shell.ogg), David Bolton,
>   [CC BY 2.5](https://creativecommons.org/licenses/by/2.5/).
> - Aves, recortadas, filtradas y niveladas, con licencia [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/):
>   [gorrión](https://www.inaturalist.org/observations/144978838), Christoph Moning;
>   [zorzal](https://www.inaturalist.org/observations/210847679) y
>   [colibrí](https://www.inaturalist.org/observations/357947932), Dayan Quisbert;
>   [búho](https://www.inaturalist.org/observations/117668615), Leonardo Mondaca Lara.

### Resumen en inglés (al final de la descripción)

> **English:** A free third-person action-adventure demo set in the Andes around 1438. The Chanca army is marching
> on Cusco, the Inca has left, and his son Cusi Yupanqui stays to defend it. Includes the whole of Chapter I, about
> 30–40 minutes. In development: the music and some effects are placeholders. The game text is available in English
> and follows your system language.

## 4. Uso de IA

itch.io pide marcar el uso de IA generativa en la sección «AI Disclosure» y decirlo en la descripción. Sus normas
solo dicen que lo exigen de forma estricta en recursos, música, cómics, libros y juegos físicos; para los demás
juegos lo piden. **Propongo declararlo,** porque el GDD dice que el proyecto se hace con agentes de IA. Texto, a
confirmar por el desarrollador:

> **Uso de IA:** el código, los guiones que generan los modelos 3D y parte de los textos se hacen con ayuda de
> agentes de IA, con la dirección y la revisión del desarrollador. La música y las grabaciones de sonido son de los
> autores citados en los créditos.

## 5. Imágenes

En `docs/img/itch/`. itch.io recomienda de 3 a 5 capturas y una portada de 630×500.

| Orden | Archivo | Qué muestra | Uso |
| --- | --- | --- | --- |
| Portada | `portada-630x500.png` | El título y Cusi sobre el Cusco al atardecer | Portada |
| 1 | `04-la-partida-del-inca.jpg` | Viracocha, Urco y la corte dejan la ciudad | Elegida |
| 2 | `03-ante-los-curacas.jpg` | Combate con aliados | Elegida |
| 3 | `09-terrazas-de-carmenca.jpg` | Las terrazas y la gente que huye | Elegida |
| 4 | `05-la-quebrada.jpg` | Paisaje de la quebrada | Elegida |
| 5 | `07-irse-o-quedarse.jpg` | Cusi elige qué decirle al pueblo | Elegida |
| — | `01-cusco-al-atardecer.jpg` | Cusi mira la ciudad; diálogo | Reserva: es la misma vista de la portada |
| — | `02-campamento-chanca.jpg` | Combate contra tres, con los avisos de golpe | Reserva |
| — | `06-centro-del-cusco.jpg` | El centro | Reserva |
| — | `08-susurpuquio.jpg` | La visión | Reserva: enseña el final del capítulo |

- **Origen:** fotogramas a 1080p de los niveles que jugó el bot el 2026-12-30 con el mismo juego de la `0.8-demo`
  (`85ca57d`), con la interfaz del juego y sin retoques. La portada es un recorte de la escena final del prólogo, sin el
  cuadro de diálogo y con el título puesto encima.
- **El 3D está al 100 %;** los ajustes medidos en el equipo de referencia lo ponen al 83 %, algo menos nítido.
- **Para mejorarlas:** convienen un primer plano de Cusi golpeando y el códice abierto, que no salen en esas partidas.

## 6. Orden de publicación

1. **Borrador:** se rellena la página y se revisa en computadora y en celular.
2. **Pública y de acceso libre:** cualquiera que entre puede descargar y jugar. Nada más publicarla, se abre en una
   ventana privada, sin cuenta, y se comprueba que las dos descargas funcionan.
3. **Primeras respuestas:** hasta reunir 5–10 no se cambia la build, salvo por un fallo que impida terminar.
4. **Anuncio con el video,** cuando los fallos graves estén resueltos.

## 7. Revisión del canon

| Afirmación | Etiqueta en `HISTORICAL_REFERENCES.md` |
| --- | --- |
| Hacia 1438; el avance chanca; Viracocha y Urco se van y Cusi se queda | Según los cronistas |
| Los curacas esperan a ver quién gana | Según los cronistas; las misiones son licencia |
| El champi y el escudo de Cusi | Según los cronistas, llevado a 1438 por inferencia; forma del escudo, licencia |
| El pueblo dividido y la decisión de Cusi | Licencia del juego |
| Ofrendas y visión en la huaca | La ofrenda, documentada; su momento y la visión, licencia |
| Susurpuquio, la víspera del asalto | Según los cronistas + licencia |

No se añade ningún dato nuevo al canon.

## 8. No verificado

- Cómo se ve la página en celular y con las descargas puestas.
- La build que se subirá, en Windows, y su duración.
- El control físico en el capítulo entero.

Fuentes, leídas el 2026-12-27: [primeros pasos](https://itch.io/docs/creators/getting-started),
[calidad](https://itch.io/docs/creators/quality-guidelines),
[acceso](https://itch.io/docs/creators/access-control) y [preguntas](https://itch.io/docs/creators/faq).
