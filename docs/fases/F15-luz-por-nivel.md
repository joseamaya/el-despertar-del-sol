# F15 · Luz propia de cada nivel (tarea 8)

**Fecha:** 2026-12-24 · **Estado:** elegidas y aplicadas.

**Elegidas por el desarrollador:** prólogo A, provisiones A, presos A, disputa A, combate B y
Susurpuquio B. Las otras seis se quitaron del proyecto; quedan en las imágenes y en el historial.

El Carmenca (F12) y el centro (F13) ya llevan la luz que elegiste. Aquí van los otros seis niveles, con
la hora que aprobaste en F11 y dos versiones por nivel. FPS medios y 1 % más lento desde el proyecto,
en pasadas de 5 s con el 3D a 0,833; hay ruido entre pasadas.

| Nivel · hora | Hoy | A | B |
| --- | --- | --- | --- |
| Prólogo · amanecer | 131 · 93 | **Primera luz:** cielo rosado, sol muy bajo — 111 · 82 | **Alba fría:** sol de lado, sombras azules — 133 · 97 |
| Provisiones · mediodía | 141 · 92 | **Sol alto:** cielo intenso, sombras cortas y firmes — 129 · 88 | **Calor:** sol más bajo, aire amarillo — 135 · 89 |
| Presos · mañana fría | 114 · 35 | **En sombra:** la ladera oscurece medio camino, sombras azules — 129 · 73 | **Contraluz:** el sol asoma sobre la ladera — 108 · 66 |
| Disputa · tarde | 132 · 85 | **Sol poniente:** el sol al final del camino — 126 · 88 | **Lateral:** casas encendidas, sombras violetas — 127 · 89 |
| Combate · mañana alta | 127 · 66 | **Limpia:** cielo azul, relieve marcado — 118 · 73 | **Tensa:** cielo gris, colores apagados — 123 · 73 |
| Susurpuquio · noche | 140 · 93 | **Luna alta:** todo azulado y legible — 131 · 93 | **Luna de frente:** la luna sobre el camino — 148 · 107 |

![Prólogo](../img/f15/luz-prologo.jpg)
![Provisiones](../img/f15/luz-provisiones.jpg)
![Presos](../img/f15/luz-presos.jpg)
![Disputa](../img/f15/luz-disputa.jpg)
![Combate](../img/f15/luz-combate.jpg)
![Susurpuquio](../img/f15/luz-susurpuquio.jpg)

**Un arreglo de paso:** el sol se colaba entre el rollo de la cumbrera y el ichu, y dibujaba una raya en
la sombra de las casas. La cumbrera ya está cerrada por dentro (`tools/blender/house.py`).

## Comprobado
- **Visión de Susurpuquio:** la figura y el agua destacan igual que antes, y se ven los fuegos chancas.
- **Combate y Presos:** guerreros y lanceros puestos en el camino se distinguen del suelo y del ichu.

- **Build exportada (Linux, 6 s, 3D a 0,833, sin combate), FPS medios · 1 % más lento:** prólogo 135 · 94,
  provisiones 132 · 90, presos 145 · 92, disputa 158 · 111, combate 142 · 94, Susurpuquio 148 · 88.
  Con el equipo cargado por otros programas hubo pasadas peores, y tres salieron en 0 FPS, una de ellas
  con la luz anterior; repetidas, no volvieron. La causa de esos ceros no está confirmada.

## Falta
- Jugar las peleas y la visión con esta luz.
- La medición completa de la build exportada, con los sonidos (tarea 10).
