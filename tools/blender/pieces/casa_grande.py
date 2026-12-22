"""F13 task 4: the hub's main houses, 7 m x 4.2 m with walls of 2.6 m (SectorLayout's
`big_house_size`): the ichu house with the same door and the same stones, not stretched.
Two variants, g0 and g1.
"""

import house

SEEDS = (29, 47)


def build() -> None:
    for i, seed in enumerate(SEEDS):
        house.adobe_house("g%d" % i, house.BIG, seed)
