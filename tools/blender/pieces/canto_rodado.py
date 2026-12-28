"""Small stones rolled and worn, for tended land in the open (DECISIONS/0030).

p0, p1, p2: about 1 m in radius, like the small stones of canto.py but round: those have 20
triangles, fine among the brush and cut as with a knife beside a path under a low sun.
"""

import bmesh
from mathutils import Vector

import kit_common
from pieces import canto

SEED = 2203


def build() -> None:
    for i, (name, count, tall) in enumerate([("p0", 8, 0.62), ("p1", 10, 0.74), ("p2", 7, 0.5)]):
        rand = kit_common.rng(SEED + i * 13)
        bm = bmesh.new()
        size = Vector((1.0, rand.uniform(0.7, 0.9), tall))
        planes = canto._planes(rand, count, 0.7)
        canto.boulder(bm, rand, Vector((0, 0, tall * 0.5)), size, planes, 2, 0.1, 5.0)
        kit_common.new_object(name, bm, canto.MATERIALS)
