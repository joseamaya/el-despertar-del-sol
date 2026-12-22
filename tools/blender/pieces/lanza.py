"""F13 task 10: the Chanka's lance: all of hard wood, its point hardened in the fire (Cobo,
XIV-IX). As long as before, from -0.9 m to its tip at 1.66 m."""

import bmesh

import kit_common
import weapon

OUT_DIR = weapon.OUT_DIR
WOOD, TOASTED, CHARRED, CORD = range(4)


def build() -> None:
    bm = bmesh.new()
    rows = [(-0.9, 0.014, WOOD), (-0.885, 0.022, WOOD), (-0.4, 0.023, WOOD), (0.25, 0.022, WOOD), (0.85, 0.02, WOOD), (1.25, 0.021, TOASTED), (1.37, 0.024, CHARRED), (1.44, 0.027, CHARRED), (1.55, 0.017, CHARRED), (1.66, 0.0, CHARRED)]
    weapon.turned(bm, rows, 8, 0.05, 11)
    weapon.binding(bm, -0.09, 0.09, 0.022, 9, CORD)
    kit_common.new_object("Lanza", bm, ["wood", "wood_toasted", "wood_charred", "cord"])
