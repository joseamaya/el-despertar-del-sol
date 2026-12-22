"""F13 task 4: stones on the bank of a stream that the floods have eaten (Betanzos, cap.
XIII): loose, rounded, half buried; the bank is not faced. Variants o0, o1, o2: a big stone
with smaller ones beside it, about 0.8 m along X, base at z = 0.
"""

import bmesh
from mathutils import Vector

import kit_common
import stone

SEED = 211
MATERIALS = stone.TONES


def build() -> None:
    for v in range(3):
        rand = kit_common.rng(SEED + v * 7)
        bm = bmesh.new()
        x = -0.4
        for r in rand.sample([0.24, 0.15, 0.11], 3):
            at = Vector((x + r, rand.uniform(-0.12, 0.12), 0.0))
            size = Vector((r, r * rand.uniform(0.75, 0.95), r * rand.uniform(1.0, 1.3)))
            stone.hull_rock(bm, rand, size, 9, rand.choice([0, 1]), rand.choice([1, 2, 3]), sink=0.05, at=at, shell=0.85)
            x += r * 1.9
        kit_common.new_object("o%d" % v, bm, MATERIALS)
