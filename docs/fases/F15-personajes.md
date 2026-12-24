# F15 · Realismo de los personajes

**Fecha:** 2026-12-24 · **Estado:** hecha y aprobada por el desarrollador · Decisión: `0028`

![Antes y después](../img/personajes/antes_despues.jpg)
![El reparto](../img/personajes/reparto.jpg)
![En el centro y en el prólogo](../img/personajes/en_el_juego.jpg)

## Qué cambia
| Parte | Antes | Ahora |
| --- | --- | --- |
| Cuerpo | El mismo maniquí articulado para todos | Quince personas, cada una con su edad, complexión y cara |
| Ropa | Tubos de color plano | Tela simulada, con tejido y pliegues |
| Pelo | Casco liso | Mechones, con los cortes ya aprobados |
| Piel | Un color | Poros, labios, arrugas en los mayores, ojos y cejas |

Urco y Viracocha usaban los modelos de Cusi y de Apo Mayta con otros colores; ahora tienen cuerpo y
cara propios. **Sus caras, como todas, son invención del juego**: no hay retratos.

## Cómo se hace
```bash
blender --background --factory-startup --python tools/blender/build_person.py -- cusi
```
- `people.py`: quién es cada uno y qué lleva. `human.py`: el cuerpo en el esqueleto de UAL1.
- `drape.py`: la tela. `hair.py`: el pelo. `wardrobe.py`: fajas, chuspas, q'epis, escudos.
- `tools/textures/build_people.py`: pieles, mechones y tejido.
- Los colores siguen en `resources/characters/garments/*.tres`.

## Coste
Equipo de referencia, 1080p, 3D al 83 %, `tools/scene_benchmark.gd`, dos pasadas alternadas de 5 s:

| Nivel | FPS antes | FPS ahora | 1 % peor | Triángulos | Dibujos |
| --- | --- | --- | --- | --- | --- |
| Prólogo | 91 | 89 | 72 | 1,16 M | 203 |
| Centro | 103 | 101 | 81 | 1,24 M | 230 |
| Misión de combate | 129 | 126 | 95 | 0,54 M | 104 |

El centro y la misión se midieron antes del último ajuste, que baja el detalle de piel y pelo a
distancia (el prólogo pasó de 1,26 a 1,16 M). Una persona tiene entre 11 700 y 18 200 triángulos;
el maniquí con la ropa anterior, 16 800. En la primera ejecución hubo un tirón al compilar los
sombreadores nuevos. La build crece unos 30 MB, sobre todo por las texturas de piel.

## Defectos conocidos
- Al sentarse, el borde delantero del unku queda algo rígido, sin caer sobre las rodillas.
- En posturas extremas, el hombro o la pierna puede asomar por la tela.
- Los personajes van descalzos, como antes. Ponerles ojotas es una decisión aparte.
