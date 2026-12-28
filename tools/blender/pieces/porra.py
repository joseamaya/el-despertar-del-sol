"""F13 task 10: the Chanka's club: a round stone without points, bored and lashed on a wooden
haft. The round club is in Cobo (XIV-IX), of wood; the stone, and giving it to the Chanka, are
the game's licence. The head is 18 cm across."""

import math

import bmesh

import kit_common
import weapon

OUT_DIR = weapon.OUT_DIR
WOOD, CORD, STONE = range(3)


def build() -> None:
    bm = bmesh.new()
    haft = [(-0.142, 0.014), (-0.138, 0.025), (-0.125, 0.031), (-0.1, 0.0295), (0.0, 0.0275), (0.1, 0.027), (0.2, 0.0275), (0.3, 0.0295), (0.4, 0.03), (0.5, 0.031), (0.655, 0.034), (0.667, 0.029), (0.671, 0.018)]
    weapon.lathe(bm, [(x, r, WOOD) for x, r in haft], 14, 0.07, 14.0, 5, 0.0025)
    weapon.cord(bm, -0.05, 0.07, 0.029, 9, CORD, 12)
    weapon.cord(bm, 0.445, 0.517, 0.0315, 6, CORD, 12)
    # The stone: round, a little flat, pecked into shape and worn smooth, its hole countersunk.
    stone = [(0.58 - 0.058, 0.03, STONE)]
    for i in range(13):
        a = math.pi * (i / 12 - 0.5) * 0.86
        stone.append((0.58 + 0.068 * math.sin(a), 0.0895 * math.cos(a) ** 0.72, STONE))
    stone.append((0.58 + 0.058, 0.03, STONE))
    weapon.lathe(bm, stone, 26, 0.05, 17.0, 8)
    kit_common.soften(bm, 1.0)
    kit_common.new_object("Porra", bm, ["wood", "cord", "stone"])
