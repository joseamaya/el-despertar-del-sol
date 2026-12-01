# F11 · El final del Capítulo I y la intro de cine (tarea 3b, PR 2)

**Fecha:** 2026-12-01 · **Base:** `F11-diseno-susurpuquio.md` §3 (paso 5) y §5, y la
decisión P0 de `F11-hilo-narrativo.md`, que el desarrollador aceptó meter aquí.

## Qué hay

- **Un modo de rótulo nuevo** (`SliceStep.caption_style`, en `SliceCaption`):
  - `BAND`: la franja de abajo de siempre. Carmenca suelta (`0.2-slice`) no cambia.
  - `CINEMA`: franjas negras arriba y abajo y el texto centrado. Al acabar los planos, las
    franjas se van con un fundido.
  - `BLACK`: pantalla negra y el texto centrado.
  - El aviso «saltar» solo sale en los planos de apertura que se pueden saltar.
- **El prólogo (P0):** el primer rótulo, sobre negro; los otros dos, como cine; y fundido
  de vuelta a Cusi. Los textos no cambian. El movimiento de cámara es el giro que ya hacían
  los planos (de `Ending` a `Mentor`), no un travelling nuevo.
- **Susurpuquio:**
  - el rótulo de llegada, como cine;
  - después de mirar los fuegos, a negro: «Al amanecer, Uscovilca bajó por Carmenca.» y
    «Fin del Capítulo I».
- **Los créditos** (`CreditsRoll`, textos en `resources/ui/credits_capitulo_1.tres`):
  - pantalla negra con el título, «Un juego de Miguel Amaya», las crónicas en que se basa y
    los recursos de terceros con su licencia (`ASSET_SOURCES.md`), incluido el pututu CC BY;
  - se van solos a los 14 s, o antes con interactuar o cancelar;
  - en su lugar ya no sale el panel «Misión cumplida» (`Hud.end_screen`).
- **Al acabar los créditos, el título.** El capítulo queda hecho y guardado al terminar la
  noche.
- **«Continuar» lleva al centro** si la partida se guardó al final de una misión ya hecha.
  Antes saltaba a la siguiente misión abierta o no hacía nada. En el centro Susurpuquio ya
  no se ofrece.
- **`level_capture --at=S1,S2…`:** capturas con la cámara del juego, rótulos incluidos.

## Capturas

| | |
| --- | --- |
| ![](../img/f11/prologo-intro-negro.jpg) El prólogo empieza en negro | ![](../img/f11/prologo-intro-cine.jpg) Y sigue como cine, con franjas |
| ![](../img/f11/final-amanecer.jpg) El final de Susurpuquio | ![](../img/f11/final-creditos.jpg) Los créditos |

## Medido

Con el bot, en reposo (carga < 1):
- **El prólogo:** 44 s, igual que en `main` (18 de apertura y 26 de exploración).
- **Susurpuquio:** 72 s hasta los créditos (61 + los 11 s de los rótulos finales);
  162 FPS de media, 156,6 en el final con la luz de la visión.

## Sin verificar

- **Jugado a mano.**
- **El juego entero en la build exportada**, del prólogo a los créditos: tarea 12.
- **El orden de los créditos y su texto:** son una propuesta; se cambian en el `.tres` y en
  `ui.csv`.
- **La primera pasada del bot tras cambiar scripts no es fiable:** una dio 6 s de apertura
  y otra no terminó. Las repeticiones dieron lo mismo que `main`.
