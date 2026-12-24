# F15 · El fondo lejano

**Fecha:** 2026-12-24. Al jugar el prólogo, el desarrollador preguntó qué era lo que se veía al fondo: las
laderas del valle parecían un muro cuadriculado. Pidió mejorarlo.

![Antes y ahora: prólogo, dos vistas, y provisiones](../img/f15/fondo-lejano.jpg)

| Qué se veía | Causa | Ahora |
| --- | --- | --- |
| Horizonte recto | Todas las lomas subían a la misma altura | Suben y bajan (`hills_wave`, `hills_wave_length`) |
| Cuadraditos | Una malla cuadrada con un tono al azar por celda | Esquinas desplazadas y color que cambia poco a poco |
| Chacras en damero | Parcelas cuadradas e iguales | Parcelas irregulares que se pierden hacia las lomas |
| Apus como conos | Una sola cumbre por pieza | Macizos con varias cumbres, cada uno girado distinto |
| Un talud liso tras el muro final de los niveles cortos | El terreno se hundía 25 m y volvía a subir | La bajada empieza donde acaba el nivel |

Vale para todos los niveles. En Susurpuquio las lomas son más suaves, para que no tapen los fuegos chancas:
una prueba lo exige. Los apus siguen siendo siluetas genéricas, sin nombre.

- **Dónde se ajusta:** `resources/levels/*_backdrop.tres`; el terreno está en `scripts/world/backdrop_ground.gd`.
- **Rendimiento:** en el centro, 111 FPS frente a 113 de la build anterior, con las mismas primitivas (1,17 M). Una
  pasada corta de cada una.

## No verificado
- Jugarlo: las imágenes salen de una pantalla virtual, con el dibujado por procesador.
- Los FPS de los demás niveles comparados con la build anterior.
- La build de Windows.
