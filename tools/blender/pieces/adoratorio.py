"""F13 task 5: what surrounds a huaca (KitBuildings.standing_huaca): "cerco", the low ring of
pirca, 2.6 m in radius and about 0.55 m high with a 50 degree opening to -Y (Godot +Z), and
"ofrendas", three little piles of stones and two bowls before the rock. The rock itself is not
here. Ring and opening match SectorTown's colliders. Its form is licence of the game.
"""

import math

import bmesh
from mathutils import Vector

import kit_common
import stone

RADIUS = 2.6
GAP_DEG = 50.0
HALF = 0.25
COURSES = [0.22, 0.2]
WIDTHS = (0.42, 0.76)
SEED = 401
GAP = len(stone.TONES)
MATERIALS = stone.TONES + [stone.GAPS]


def build() -> None:
    _ring(kit_common.rng(SEED))
    _offerings(kit_common.rng(SEED + 1))


def _ring(rand) -> None:
    """A straight wall bent round: x is the way along the ring, -y is outwards."""
    bm = bmesh.new()
    start = math.radians(GAP_DEG * 0.5) * RADIUS
    length = math.radians(360.0 - GAP_DEG) * RADIUS
    height = sum(COURSES)
    for side in (-1.0, 1.0):

        def emit(x0, x1, z0, z1, row, side=side):
            stone.wall_stone(bm, rand, x0, x1, z0, z1, lambda _z: HALF, rand.choice([0, 1, 1, 2, 2, 3]), side=side, bulge=0.05, chamfer=(0.03, 0.1), jitter=0.02)

        stone.courses(rand, length, COURSES, WIDTHS, lambda z: z, emit)
        pieces = 20
        for i in range(pieces):
            stone.backing(bm, length * i / pieces, length * (i + 1) / pieces, 0.0, height, side * (HALF - 0.05), side, GAP)
    x = 0.0
    while x < length - 0.1:
        r = min(rand.uniform(0.25, 0.4), (length - x) * 0.5 + 0.03)
        at = Vector((x + r, rand.uniform(-0.03, 0.03), height - 0.03))
        size = Vector((r, rand.uniform(0.22, 0.27), rand.uniform(0.14, 0.2)))
        stone.hull_rock(bm, rand, size, 8, rand.choice([0, 1]), rand.choice([1, 2, 3]), sink=0.05, at=at, shell=0.8)
        x += r * 1.65
    # A bigger stone closes each end, beside the opening.
    for end in (0.0, length):
        at = Vector((end, 0.0, 0.0))
        stone.hull_rock(bm, rand, Vector((0.24, 0.33, 0.66)), 16, 0, 1, sink=0.05, at=at, shell=0.92)
    for v in bm.verts:
        a = (start + v.co.x) / RADIUS
        r = RADIUS - v.co.y
        v.co = Vector((math.sin(a) * r, -math.cos(a) * r, v.co.z))
    bm.normal_update()
    kit_common.new_object("cerco", bm, MATERIALS)


def _offerings(rand) -> None:
    bm = bmesh.new()
    for i in range(3):
        a = math.radians(-40.0 + i * 40.0)
        at = Vector((math.sin(a) * 1.6, -math.cos(a) * 1.6, 0.0))
        z = 0.0
        for r in (0.13, 0.1, 0.07):
            size = Vector((r, r * 0.9, r * 1.1))
            shift = Vector((rand.uniform(-0.015, 0.015), rand.uniform(-0.015, 0.015), z))
            stone.hull_rock(bm, rand, size, 8, rand.choice([0, 1]), rand.choice([1, 2]), sink=0.01, at=at + shift, shell=0.85)
            z += r * 0.95
    for side in (-1.0, 1.0):
        _bowl(bm, Vector((side * 0.7, -1.35, 0.0)))
    kit_common.new_object("ofrendas", bm, stone.TONES + ["adobe|stone_dark|0.45", "adobe|stone_dark|1.1"])


def _bowl(bm, at: Vector) -> None:
    """A small clay bowl, open on top."""
    clay = len(stone.TONES)
    sides = 10
    for sign, material, k in ((1, clay, 0.0), (-1, clay + 1, 0.012)):
        low = [bm.verts.new(at + Vector((math.cos(math.tau * i / sides) * (0.08 - k), math.sin(math.tau * i / sides) * (0.08 - k), k))) for i in range(sides)]
        rim = [bm.verts.new(at + Vector((math.cos(math.tau * i / sides) * (0.16 - k), math.sin(math.tau * i / sides) * (0.16 - k), 0.1))) for i in range(sides)]
        bm.faces.new(low if sign < 0 else list(reversed(low))).material_index = material
        for i in range(sides):
            q = [low[i], low[(i + 1) % sides], rim[(i + 1) % sides], rim[i]]
            bm.faces.new(q if sign > 0 else list(reversed(q))).material_index = material
