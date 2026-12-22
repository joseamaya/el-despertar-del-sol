"""F12 task 3: a house with an ichu roof, the same size as the code kit's house.

4.5 m x 3.6 m, walls 2.2 m high, ridge 1.7 m above them (KitBuildings.house). Its parts are
in house.py, shared with the big and the stone houses.
"""

import house

SEED = 11


def build() -> None:
    house.adobe_house("casa_ichu", house.NORMAL, SEED)
