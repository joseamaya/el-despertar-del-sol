"""F15: plants of the puna for sectors with ambience.

i0, i1, i2: ichu tufts 0.8 m tall, a dense clump of bent blades of three lengths instead of
the nine straight ones of the code kit. s0, s1, s2: low shrubs, broad leaves over a
flattened dome instead of a smooth lump. m0, m1, m2: maize plants 1.8 m tall with bent,
drooping leaves, an ear and the tassel. t0, t1, t2: short grass, 0.25 m tall, for the ground
between the tufts. Seen by the hundred: each stays under 80 triangles.
"""

import math

import bmesh
from mathutils import Vector

import kit_common

SEED = 415
ICHU = ["ichu_grass|dry_grass|0.35", "ichu_grass|dry_grass|0.15", "ichu_grass", "ichu_grass|stone_light|0.35"]
TURF = ["dry_grass|ichu_grass|0.3", "dry_grass|ichu_grass|0.6", "dry_grass|shrub|0.35"]
SHRUB = ["shrub|dry_grass|0.15", "shrub|dry_grass|0.35", "shrub|dry_grass|0.6"]
MAIZE = ["shrub|field_green|0.55", "field_green", "field_green|field_ochre|0.4", "field_ochre", "field_ochre|ichu_grass|0.6"]
HEIGHT = 0.8
MAIZE_HEIGHT = 1.8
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


def _turf(name: str, rand) -> None:
    bm = bmesh.new()
    for i in range(18):
        angle = math.tau * i * 0.381966 + rand.uniform(-0.4, 0.4)
        out = Vector((math.cos(angle), math.sin(angle), 0.0))
        side = Vector((-out.y, out.x, 0.0)) * rand.uniform(0.011, 0.019)
        root = out * rand.uniform(0.02, 0.3)
        tip = root + out * rand.uniform(0.04, 0.14) + Vector((0, 0, rand.uniform(0.1, 0.27)))
        bm.faces.new([bm.verts.new(v) for v in (root - side, root + side, tip)]).material_index = rand.choice([0, 0, 1, 2])
    kit_common.new_object(name, bm, TURF)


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


def _maize(name: str, rand) -> None:
    bm = bmesh.new()
    up = Vector((0, 0, 1))
    turn = rand.uniform(0, math.tau)
    # The stalk: three thin sides, tapering.
    low = [bm.verts.new(Vector((math.cos(a), math.sin(a), 0)) * 0.03) for a in (0, 2.1, 4.2)]
    top = bm.verts.new(up * MAIZE_HEIGHT * 0.95)
    for k in range(3):
        bm.faces.new([low[k], low[(k + 1) % 3], top]).material_index = 0
    for i in range(7):
        # Leaves in two opposite rows: up, over and down, creased at the bend.
        angle = turn + math.pi * i + rand.uniform(-0.45, 0.45)
        out = Vector((math.cos(angle), math.sin(angle), 0))
        side = Vector((-out.y, out.x, 0))
        root = up * MAIZE_HEIGHT * (0.16 + 0.1 * i)
        length = MAIZE_HEIGHT * rand.uniform(0.3, 0.4) * (1.0 - 0.05 * i)
        a = root + out * length * 0.45 + up * length * 0.42
        b = root + out * length * 0.85 + up * length * 0.3
        tip = root + out * length * 1.15 - up * length * rand.uniform(0.1, 0.35)
        w = 0.055
        r0, r1 = bm.verts.new(root - side * w * 0.6), bm.verts.new(root + side * w * 0.6)
        a0, a1 = bm.verts.new(a - side * w), bm.verts.new(a + side * w)
        b0, b1 = bm.verts.new(b - side * w * 0.8), bm.verts.new(b + side * w * 0.8)
        tone = 2 if i < 2 else rand.choice([0, 1, 1])
        bm.faces.new([r0, r1, a1, a0]).material_index = tone
        bm.faces.new([a0, a1, b1, b0]).material_index = tone
        bm.faces.new([b0, b1, bm.verts.new(tip)]).material_index = min(tone + 1, 2)
    # An ear against the stalk.
    at = Vector((math.cos(turn + 1.2), math.sin(turn + 1.2), 0))
    foot, end = bm.verts.new(up * 0.85 + at * 0.03), bm.verts.new(up * 1.14 + at * 0.13)
    s = Vector((-at.y, at.x, 0)) * 0.04
    m0, m1, m2 = (bm.verts.new(up * 1.0 + at * d + v) for d, v in ((0.05, s), (0.05, -s), (0.13, s * 0)))
    for u, v in ((m0, m2), (m2, m1), (m1, m0)):
        bm.faces.new([foot, u, v]).material_index = 2
        bm.faces.new([u, end, v]).material_index = 3
    for k in range(4):
        a = turn + math.tau * k / 4
        d = Vector((math.cos(a), math.sin(a), 0))
        t = Vector((-d.y, d.x, 0)) * 0.012
        base = up * MAIZE_HEIGHT * 0.93
        verts = [bm.verts.new(base - t), bm.verts.new(base + t), bm.verts.new(base + d * 0.1 + up * 0.2)]
        bm.faces.new(verts).material_index = 4
    kit_common.new_object(name, bm, MAIZE)


def build() -> None:
    for i in range(3):
        _ichu("i%d" % i, kit_common.rng(SEED + i * 11))
        _turf("t%d" % i, kit_common.rng(SEED + 300 + i * 11))
        _shrub("s%d" % i, kit_common.rng(SEED + 100 + i * 11))
        _maize("m%d" % i, kit_common.rng(SEED + 200 + i * 11))
