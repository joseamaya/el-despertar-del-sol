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
    haft = [(-0.137, 0.012), (-0.133, 0.025), (-0.122, 0.033), (-0.105, 0.031), (-0.085, 0.027), (0.0, 0.0255), (0.12, 0.0245), (0.25, 0.0245), (0.37, 0.0255), (0.5, 0.027), (0.613, 0.028), (0.622, 0.024), (0.626, 0.013)]
    weapon.lathe(bm, [(x, r, WOOD) for x, r in haft], 13, 0.06, 14.0, 3, 0.002)
    weapon.cord(bm, -0.06, 0.09, 0.0265, 10, CORD, 10)
    weapon.cord(bm, 0.478, 0.53, 0.0275, 4, CORD, 10)
    # The socket the star is cast on, with a lip at each end, and the star.
    socket = [(0.528, 0.028), (0.529, 0.038), (0.533, 0.042), (0.539, 0.041), (0.545, 0.045), (0.595, 0.045), (0.601, 0.041), (0.607, 0.042), (0.611, 0.038), (0.612, 0.028)]
    weapon.lathe(bm, [(x, r, COPPER) for x, r in socket], 15, 0.03, 20.0, 6)
    weapon.star(bm, 0.57, 6, 0.058, 0.121, 0.03, 0.043, COPPER, EDGE, 11)
    kit_common.soften(bm, 0.8)
    kit_common.new_object("Champi", bm, ["wood", "cord", "metal", "metal_edge"])
