"""F13 task 4: a house of fieldstone under ichu, like the old house of the Sun («una pequeña
casa de piedra cubierta de paja», Cieza): rough stones, no fine masonry (GDD 10.2). Variants
"normal" (4.5 x 3.6 m) and "grande" (7 x 4.2 m), the sizes the layouts use.
"""

import house

SEED = 61


def build() -> None:
    house.stone_house("normal", house.NORMAL, SEED, (0.28, 0.46), (0.36, 0.86))
    house.stone_house("grande", house.BIG, SEED + 1, (0.36, 0.54), (0.48, 1.1))
