"""F13 task 10: Cusi's champi: a six-pointed star of copper on a short wooden haft (Cobo,
XIV-IX; Xerez gives five or six points). The star is 24 cm across, larger than a real one so
that it reads from the camera (licence)."""

import bmesh

import kit_common
import weapon

OUT_DIR = weapon.OUT_DIR
WOOD, CORD, COPPER, EDGE = range(4)


def build() -> None:
    bm = bmesh.new()
    weapon.turned(bm, [(-0.135, 0.02, WOOD), (-0.125, 0.034, WOOD), (-0.09, 0.027, WOOD), (0.3, 0.024, WOOD), (0.615, 0.027, WOOD), (0.625, 0.018, WOOD)], 8, 0.03, 3)
    weapon.binding(bm, -0.06, 0.09, 0.026, 9, CORD)
    weapon.binding(bm, 0.485, 0.53, 0.026, 3, CORD)
    # The socket the star is cast on, and the star.
    weapon.turned(bm, [(0.53, 0.036, COPPER), (0.54, 0.045, COPPER), (0.6, 0.045, COPPER), (0.61, 0.036, COPPER)], 12)
    weapon.star(bm, 0.57, 6, 0.058, 0.12, 0.034, COPPER, EDGE)
    kit_common.new_object("Champi", bm, ["wood", "cord", "metal", "metal_edge"])
