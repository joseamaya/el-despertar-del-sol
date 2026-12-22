"""F13 task 4: the stones that wall up a door, as the families who fled left it. Variants p0,
p1, p2: 0.9 m x 1.7 m, centred on x = 0, base at z = 0, their face at y = 0 looking to -Y
(Godot +Z), for BlenderKit to set back in the doorway of any house. Uneven courses laid in a
hurry, with a gap at the top and a couple of stones left at the foot.
"""

import bmesh
from mathutils import Vector

import house
import kit_common
import stone

SEED = 131
GAP = len(stone.TONES)
MATERIALS = stone.TONES + [stone.GAPS]


def build() -> None:
    half, height = house.DOOR[0] * 0.5, house.DOOR[1]
    for v in range(3):
        rand = kit_common.rng(SEED + v * 13)
        bm = bmesh.new()
        heights = [rand.uniform(0.2, 0.32) for _ in range(6)]
        scale = (height - rand.uniform(0.04, 0.12)) / sum(heights)

        def emit(x0, x1, z0, z1, row):
            sunk = rand.uniform(0.0, 0.05)
            stone.wall_stone(bm, rand, x0 - half, x1 - half, z0, z1, lambda _z: -sunk, rand.choice([0, 1, 1, 2, 2, 3]), bulge=0.06)

        stone.courses(rand, half * 2.0, [h * scale for h in heights], (0.22, 0.42), lambda z: z, emit)
        stone.backing(bm, -half, half, 0.0, height, 0.1, -1.0, GAP)
        for _ in range(2):
            r = rand.uniform(0.09, 0.15)
            at = Vector((rand.uniform(-0.5, 0.5), -rand.uniform(0.3, 0.5), 0.0))
            stone.hull_rock(bm, rand, Vector((r, r * 0.85, r)), 8, 1, 2, sink=0.03, at=at, shell=0.8)
        kit_common.new_object("p%d" % v, bm, MATERIALS)
