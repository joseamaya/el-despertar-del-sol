"""F13 task 10: the Chanka's lance: all of hard wood, its point hardened in the fire (Cobo,
XIV-IX). As long as before, from -0.9 m to its tip at 1.66 m."""

import bmesh

import kit_common
import weapon

OUT_DIR = weapon.OUT_DIR
WOOD, CHARRED, CORD = range(3)


def build() -> None:
    bm = bmesh.new()
    # A dressed pole: never quite straight, thicker where a branch was cut (WeaponLook.fired
    # browns the wood little by little before the charred point).
    pole = [(-0.9, 0.009), (-0.896, 0.018), (-0.885, 0.0225), (-0.7, 0.0225), (-0.61, 0.0245), (-0.55, 0.023), (-0.3, 0.023), (0.0, 0.0225), (0.3, 0.022), (0.44, 0.0235), (0.5, 0.0215), (0.75, 0.0205), (0.92, 0.0215), (0.98, 0.02), (1.2, 0.0205), (1.34, 0.023)]
    point = [(1.4, 0.0262), (1.44, 0.0265), (1.48, 0.0245), (1.54, 0.0185), (1.6, 0.011), (1.645, 0.0042), (1.66, 0.0)]
    weapon.lathe(bm, [(x, r, WOOD) for x, r in pole] + [(x, r, CHARRED) for x, r in point], 14, 0.07, 9.0, 11, 0.0035)
    weapon.cord(bm, -0.09, 0.09, 0.0235, 13, CORD, 10)
    kit_common.soften(bm, 0.8)
    kit_common.new_object("Lanza", bm, ["wood", "wood_charred", "cord"])
