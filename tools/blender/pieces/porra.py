"""F13 task 10: the Chanka's club: a round stone without points, bored and lashed on a wooden
haft. The round club is in Cobo (XIV-IX), of wood; the stone, and giving it to the Chanka, are
the game's licence. The head is 18 cm across."""

import bmesh

import kit_common
import weapon

OUT_DIR = weapon.OUT_DIR
WOOD, CORD, STONE = range(3)


def build() -> None:
    bm = bmesh.new()
    weapon.turned(bm, [(-0.14, 0.022, WOOD), (-0.125, 0.032, WOOD), (0.1, 0.027, WOOD), (0.35, 0.03, WOOD), (0.655, 0.034, WOOD), (0.67, 0.022, WOOD)], 7, 0.07, 5)
    weapon.binding(bm, -0.05, 0.07, 0.029, 6, CORD, 7)
    weapon.binding(bm, 0.44, 0.515, 0.031, 4, CORD, 7)
    weapon.ring(bm, 0.58, 0.036, 0.09, 0.066, STONE, 11, 0.045, 8)
    kit_common.new_object("Porra", bm, ["wood", "cord", "stone"])
