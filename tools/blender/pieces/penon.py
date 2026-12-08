"""F12 task 6: the crag that frames the pass (KitBuildings.crag): a big split rock and two
smaller ones leaning on it. Normalised to 1 m high, base on z = 0, the big rock on the
origin; BlenderKit scales it to the crag's height. Godot's +Z (towards the path) is -Y.
"""

from mathutils import Vector

import bmesh

import kit_common
import stone

SEED = 71
MATERIALS = [
    "stone_dark|huaca_stone|0.15",
    "stone_dark|huaca_stone|0.3",
    "stone_dark|huaca_stone|0.5",
    "stone_light|huaca_stone|0.5",
]


def build() -> None:
    rand = kit_common.rng(SEED)
    bm = bmesh.new()
    r = 1.0 / 2.7
    # Radius, height, offset (Godot x, z), points, top and side materials.
    rocks = [
        (r, 1.0, (0.0, 0.0), 34, 3, 1),
        (r * 0.7, 0.62, (r * 0.9, r * 0.3), 24, 3, 0),
        (r * 0.55, 0.42, (-r * 0.8, r * 0.5), 18, 3, 2),
    ]
    for radius, height, (x, z), points, top, side in rocks:
        size = Vector((radius * rand.uniform(1.0, 1.2), radius * rand.uniform(0.85, 1.0), height))
        stone.hull_rock(bm, rand, size, points, top, side, sink=0.03, flat=0.2, at=Vector((x, -z, 0.0)), shell=0.7)
    kit_common.new_object("crag", bm, MATERIALS)
