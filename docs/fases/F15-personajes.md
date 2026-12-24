# F15 · Realismo de los personajes

**Fecha:** 2026-12-24 · **Estado:** hecha, pendiente de tu revisión · Decisión: `0028`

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
@@COSTE@@

## Defectos conocidos
- Al sentarse, el borde delantero del unku queda algo rígido, sin caer sobre las rodillas.
- En posturas extremas, el hombro o la pierna puede asomar por la tela.
- Los personajes van descalzos, como antes. Ponerles ojotas es una decisión aparte.
