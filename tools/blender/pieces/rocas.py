"""F12 task 6: loose rocks and the pebble that edges the paths.

r0, r1, r2: the three sizes of loose rock (KitBuildings.loose_rock), of unit radius and
about 1.5 high like the code kit's, sitting on z = 0; BlenderKit scales them to 0.25, 0.55
and 1.1 m. The bigger ones have more facets, since they are seen bigger. g0: the pebble,
scaled to 0.16 m. Faces looking up are lighter, like weathered granite.
"""

from mathutils import Vector

import bmesh

import kit_common
import stone

SEED = 97
MATERIALS = [
    "stone_light",
    "stone_light|stone_dark|0.35",
    "stone_light|stone_dark|0.5",
    "stone_light|stone_dark|0.65",
]
# Name, points, top and side materials.
ROCKS = [("r0", 12, 0, 1), ("r1", 17, 1, 2), ("r2", 24, 1, 3), ("g0", 8, 0, 2)]


def build() -> None:
    for i, (name, points, top, side) in enumerate(ROCKS):
        rand = kit_common.rng(SEED + i * 7)
        bm = bmesh.new()
        size = Vector((1.0, rand.uniform(0.85, 1.0), 1.5))
        stone.hull_rock(bm, rand, size, points, top, side, sink=0.06, shell=0.75)
        kit_common.new_object(name, bm, MATERIALS)
