"""F15: plants of the puna for sectors with ambience.

i0, i1, i2: ichu tufts 0.8 m tall, a dense clump of bent blades of three lengths instead of
the nine straight ones of the code kit. s0, s1, s2: low shrubs, broad leaves over a
flattened dome instead of a smooth lump. Seen by the hundred: each stays under 80 triangles.
"""

import math

import bmesh
from mathutils import Vector

import kit_common

SEED = 415
ICHU = ["ichu_grass|dry_grass|0.35", "ichu_grass|dry_grass|0.15", "ichu_grass", "ichu_grass|stone_light|0.35"]
SHRUB = ["shrub|dry_grass|0.15", "shrub|dry_grass|0.35", "shrub|dry_grass|0.6"]
HEIGHT = 0.8
BLADES = 24
LEAVES = 19


def _blade(bm, root: Vector, out: Vector, height: float, lean: float, width: float, low: int, high: int) -> None:
    """A bent blade: a quad up to the bend and a triangle to the tip, which droops."""
    side = Vector((-out.y, out.x, 0.0)) * width
    bend = root + out * lean * 0.35 + Vector((0, 0, height * 0.62))
    tip = root + out * lean + Vector((0, 0, height))
    a, b = bm.verts.new(root - side), bm.verts.new(root + side)
    c, d = bm.verts.new(bend + side * 0.7), bm.verts.new(bend - side * 0.7)
    bm.faces.new([a, b, c, d]).material_index = low
    bm.faces.new([d, c, bm.verts.new(tip)]).material_index = high


def _ichu(name: str, rand) -> None:
    bm = bmesh.new()
    for i in range(BLADES):
        angle = math.tau * i * 0.381966 + rand.uniform(-0.25, 0.25)
        out = Vector((math.cos(angle), math.sin(angle), 0.0))
        # Upright in the heart of the clump, falling outwards at its rim.
        ring = math.sqrt((i + 0.5) / BLADES)
        height = HEIGHT * rand.uniform(0.9, 1.25) * (1.08 - 0.42 * ring)
        lean = height * (0.12 + 0.75 * ring * rand.uniform(0.7, 1.15))
        low = 0 if rand.random() < 0.6 else 1
        _blade(bm, out * 0.17 * ring, out, height, lean, rand.uniform(0.024, 0.036), low, rand.choice([1, 2, 2, 3]))
    kit_common.new_object(name, bm, ICHU)


def _shrub(name: str, rand) -> None:
    bm = bmesh.new()
    for i in range(LEAVES):
        # Short, broad leaves over a flattened dome, pointing out and up: a leafy outline.
        t = (i + 0.5) / LEAVES
        rise = math.asin(1.0 - t)
        angle = math.tau * i * 0.381966 + rand.uniform(-0.3, 0.3)
        out = Vector((math.cos(angle) * math.cos(rise), math.sin(angle) * math.cos(rise), math.sin(rise)))
        at = Vector((out.x * 0.3, out.y * 0.3, 0.06 + out.z * 0.26)) * rand.uniform(0.75, 1.15)
        side = out.cross(Vector((0.1, 0.2, 1.0))).normalized() * rand.uniform(0.1, 0.15)
        tip = at + out * rand.uniform(0.14, 0.22) + Vector((0, 0, 0.05))
        root = at - out * 0.16 - Vector((0, 0, 0.04))
        ridge = at + out.cross(side).normalized() * 0.05
        if ridge.length < at.length:
            ridge = at * 2 - ridge
        a, b, c, d, e = (bm.verts.new(v) for v in (root, at - side, at + side, tip, ridge))
        tone = 2 if t > 0.75 else rand.choice([0, 1, 1])
        for tri in ((a, b, e), (b, d, e), (d, c, e), (c, a, e)):
            face = bm.faces.new(tri)
            face.material_index = tone
            if face.calc_center_median().dot(face.normal) < 0:
                face.normal_flip()
    kit_common.new_object(name, bm, SHRUB)


def build() -> None:
    for i in range(3):
        _ichu("i%d" % i, kit_common.rng(SEED + i * 11))
        _shrub("s%d" % i, kit_common.rng(SEED + 100 + i * 11))
