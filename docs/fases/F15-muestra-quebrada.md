# F15 — Muestra de paisaje y ambiente: la quebrada de los presos

Tareas 1 a 5 del backlog, en un solo nivel (`DECISIONS/0026`). **Decides tú** qué se queda.

![La quebrada antes (izquierda) y ahora (derecha)](../img/f15/muestra-quebrada.jpg)

## Qué cambia

| Parte | Antes | Ahora |
| --- | --- | --- |
| Plantas | Quietas; matas de nueve puntas y arbustos como bolas | Las ráfagas cruzan la quebrada y las doblan; ichu tupido y arbustos con hojas, hechos en Blender |
| Cantidad de ichu | Matas sueltas | Más del doble en el fondo de la quebrada y la mitad más en las laderas; las zonas de pelea siguen despejadas |
| Suelo | Cuadros de color liso | Manchas de tierra y pasto seco, y surcos en las laderas |
| Camino | Franja recta con piedras en fila | Tierra pisada de borde irregular, con piedras dispersas |
| Cielo | Vacío | Nubes que avanzan, y su sombra pasa por el suelo y las plantas |
| Aire | Nada | Polvo al correr y esquivar, briznas secas al viento y el humo del fogón inclinado |

Los choques son los mismos, uno a uno: caminar y pelear no cambian.

## Cómo está hecho

- **Un recurso por nivel,** `resources/ambience/quebrada.tres` (`AmbienceTuning`): viento, manchas,
  nubes, polvo. Un nivel sin él se ve igual que antes.
- **Las nubes van en una cúpula propia** y no en el cielo: un cielo que se mueve recalcula sus
  reflejos en cada fotograma.
- **Los colores salen de la paleta** del nivel, como hasta ahora.

## Cómo probarla

```bash
godot --path . res://scenes/levels/mision_presos.tscn
```

## Rendimiento

Equipo de referencia, 3D al 83 %, sin otros programas cargando el equipo (2026-12-23). «Antes» es
la build de cierre de F14. Datos exportados, con el motor del editor.

| Medida | FPS medio | 1 % más lento | Draw calls máx. | Primitivas máx. |
| --- | --- | --- | --- | --- |
| Recorrido, antes | 121 | 73 | 76 | 0,27 M |
| **Recorrido, ahora** (dos pasadas) | 109 · 91 | 80 · 64 | 79 | 0,71 M |
| Pelea del campamento, antes | 171 | 104 | 61 | 0,26 M |
| **Pelea del campamento, ahora** | 108 | 78 | 62 | 0,62 M |

- **Ningún fotograma pasó de 16,7 ms:** se mantiene por encima de 60 FPS.
- **La muestra sí cuesta:** 0,44 M primitivas más en el recorrido, casi todas del ichu, y hasta un
  37 % menos de FPS en la pelea.
- **El centro no admite tanto ichu:** en su peor caso ya usa 1,08 M de 1,2 M. Con ese caso da hoy
  99 FPS de media y 69 en el 1 % más lento; sin Apoyo, 103 y 71.

## Lo que falta o no está verificado

- **La sensación al jugar:** solo se vio en capturas y con recorridos automáticos.
- **La sombra de las nubes** no oscurece a Cusi, a los guerreros ni a las piedras: solo al suelo y las
  plantas.
- **El polvo** lo levanta solo Cusi; los guerreros, todavía no.
- **El agua del arroyo** sigue siendo una cinta lisa y sin movimiento.
- **El maíz y la llama** no salen en este nivel: van al extender.
- **Windows,** sin probar.
