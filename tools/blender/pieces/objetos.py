"""F13 task 5: the traces of people who left in a hurry (KitProps, F4 task 12c), one object
each: "fogon", "olla0", "olla1", "fardo0", "fardo1", "cesto", "asiento0", "asiento1". Base at
z = 0, front to -Y (Godot +Z), within the size of the code pieces: they have no collider.
Plain household things: no imperial forms such as the aryballos, which are later than 1438.
"""

import math

import bmesh
from mathutils import Matrix, Vector

import kit_common
import stone

SEED = 307
# Past stone_dark on the way from stone_light: soot and shade.
SOOT = "stone_light|stone_dark|1.8"


def build() -> None:
    _hearth(kit_common.rng(SEED))
    for i in range(2):
        _pot("olla%d" % i, kit_common.rng(SEED + 10 + i), i)
        _bundle("fardo%d" % i, kit_common.rng(SEED + 20 + i), i)
        _seat("asiento%d" % i, kit_common.rng(SEED + 40 + i))
    _basket(kit_common.rng(SEED + 30))


def _hearth(rand) -> None:
    """Three stones, blackened inside, round ashes with embers and burnt sticks."""
    bm = bmesh.new()
    rim = [Vector((math.cos(a) * r, math.sin(a) * r, 0.0)) for a, r in
           ((math.tau * i / 9, rand.uniform(0.34, 0.46)) for i in range(9))]
    top = bm.verts.new((0.0, 0.0, 0.05))
    ring = [bm.verts.new(p) for p in rim]
    for i in range(9):
        bm.faces.new([ring[i], ring[(i + 1) % 9], top]).material_index = 3
    for i in range(3):
        a = math.tau * i / 3 + 0.5
        at = Vector((math.cos(a) * 0.34, math.sin(a) * 0.34, 0.0))
        size = Vector((0.15, 0.13, rand.uniform(0.2, 0.25)))
        stone.hull_rock(bm, rand, size, 10, rand.choice([0, 1]), 1, sink=0.03, at=at, shell=0.8)
    for i in range(3):
        a = math.tau * i / 3 + 1.5 + rand.uniform(-0.2, 0.2)
        out = Vector((math.cos(a), math.sin(a), 0.0))
        _rod(bm, out * 0.05 + Vector((0, 0, 0.07)), out * rand.uniform(0.38, 0.5) + Vector((0, 0, 0.04)), 0.028, 2, 5)
    for _ in range(5):
        a, r = rand.uniform(0, math.tau), rand.uniform(0.02, 0.17)
        at = Vector((math.cos(a) * r, math.sin(a) * r, 0.05))
        lo = at - Vector((0.035, 0.025, 0.02))
        kit_common.add_box(bm, lo, at + Vector((0.035, 0.025, 0.025)), 4, 0.01, rand)
    kit_common.new_object("fogon", bm, ["stone_light|stone_dark|0.5", "stone_dark", SOOT, "stone_dark|smoke|0.6", "inca_red|inca_yellow|0.35"])


def _pot(name: str, rand, kind: int) -> None:
    """A round cooking pot with a flared neck and two handles: 0 tipped over with a shard
    beside it, 1 standing, its rim chipped."""
    bm = bmesh.new()
    rings = [(0.0, 0.07), (0.05, 0.15), (0.14, 0.2), (0.24, 0.17), (0.3, 0.1), (0.36, 0.13)]
    _lathe(bm, rings, 10, 0, 1, chip=rand if kind else None)
    for side in (-1.0, 1.0):
        pts = [Vector((side * x, 0.0, z)) for x, z in ((0.17, 0.24), (0.225, 0.27), (0.2, 0.17), (0.19, 0.15))]
        for a, b in zip(pts[:3], pts[1:]):
            _rod(bm, a, b, 0.018, 0, 4)
    if kind == 0:
        # On its side, the mouth towards +X and a little to the front, its handles level.
        tip = Matrix.Translation((-0.1, 0.0, 0.0)) @ Matrix.Rotation(-0.5, 4, "Z") @ Matrix.Rotation(math.radians(84), 4, "Y") @ Matrix.Rotation(math.pi * 0.5, 4, "Z")
        bmesh.ops.transform(bm, matrix=tip, verts=bm.verts)
        low = min(v.co.z for v in bm.verts)
        bmesh.ops.translate(bm, vec=(0, 0, -low), verts=bm.verts)
        _shard(bm, Vector((-0.24, -0.28, 0.0)))
    bm.normal_update()
    kit_common.new_object(name, bm, ["adobe|stone_dark|0.45", "adobe|stone_dark|1.2"])


def _shard(bm, at: Vector) -> None:
    """A bent piece of the pot lying on its back."""
    row = [(-0.08, 0.045), (0.0, 0.01), (0.08, 0.04)]
    front = [at + Vector((x, -0.05, z)) for x, z in row]
    back = [at + Vector((x * 0.7, 0.06, z)) for x, z in row]
    for i in range(2):
        q = [front[i], front[i + 1], back[i + 1], back[i]]
        up = bm.faces.new([bm.verts.new(p) for p in q])
        up.material_index = 1
        down = bm.faces.new([bm.verts.new(p - Vector((0, 0, 0.008))) for p in reversed(q)])
        down.material_index = 0


def _bundle(name: str, rand, kind: int) -> None:
    """Clothes and blankets wrapped in a manta with a woven band, its corners knotted on top."""
    bm = bmesh.new()
    half = Vector((0.31, 0.22, 0.0)) if kind == 0 else Vector((0.25, 0.24, 0.0))
    height = 0.3 if kind == 0 else 0.36
    # Rings from the ground up: a soft sack, fullest a third of the way up.
    profile = [(0.0, 0.86), (0.3, 1.0), (0.7, 0.9), (0.93, 0.55)]
    sides = 14
    band = (3, 10)  # one woven band, up the front, over the top and down the back
    grid = []
    for t, k in profile:
        ring = []
        for i in range(sides):
            a = math.tau * i / sides
            c, s = math.cos(a), math.sin(a)
            # A rounded box rather than an ellipse.
            r = 1.0 / max(abs(c), abs(s)) ** 0.55
            wob = rand.uniform(0.96, 1.05) if t > 0 else 1.0
            ring.append(bm.verts.new((half.x * k * r * c * wob, half.y * k * r * s * wob, height * t)))
        grid.append(ring)
    top = bm.verts.new((0.0, 0.0, height))
    for j in range(len(grid) - 1):
        for i in range(sides):
            f = bm.faces.new([grid[j][i], grid[j][(i + 1) % sides], grid[j + 1][(i + 1) % sides], grid[j + 1][i]])
            f.material_index = 1 if i in band else 0
    for i in range(sides):
        f = bm.faces.new([grid[-1][i], grid[-1][(i + 1) % sides], top])
        f.material_index = 1 if i in band else 0
    for a in ((0.6, 2.4, 3.7, 5.5) if kind == 0 else (0.2, 1.9, 3.4, 5.0)):
        out = Vector((math.cos(a), math.sin(a), 0.0))
        base = Vector((0, 0, height + 0.02))
        tip = base + out * rand.uniform(0.11, 0.16) + Vector((0, 0, rand.uniform(0.0, 0.05)))
        _leaf(bm, base, tip, 0.05, 0)
    knot = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.05, matrix=Matrix.Translation((0, 0, height + 0.03)))
    for f in {f for v in knot["verts"] for f in v.link_faces}:
        f.material_index = 2
    kit_common.new_object(name, bm, ["inca_red|earth|0.45", "inca_yellow|earth|0.45", "inca_red|earth|0.75"])


def _basket(rand) -> None:
    """A basket on its side, woven in two tones, with ears of maize spilling out."""
    bm = bmesh.new()
    rings = [(0.0, 0.15), (0.09, 0.19), (0.18, 0.21), (0.27, 0.225)]
    sides = 10
    _lathe(bm, rings, sides, 0, 2)
    bm.normal_update()
    for f in bm.faces:
        # Woven bands: every other cell of the outside in the other tone.
        c = f.calc_center_median()
        if f.material_index == 0 and c.z > 0.001:
            i = round(math.atan2(c.y, c.x) / math.tau * sides - 0.5) % sides
            f.material_index = (i + int(c.z / 0.09)) % 2
    for i in range(sides):
        a0, a1 = math.tau * i / sides, math.tau * (i + 1) / sides
        _rod(bm, Vector((math.cos(a0) * 0.228, math.sin(a0) * 0.228, 0.275)), Vector((math.cos(a1) * 0.228, math.sin(a1) * 0.228, 0.275)), 0.016, 1, 3, False)
    # Godot +Z is -Y here: the mouth falls that way.
    bmesh.ops.transform(bm, matrix=Matrix.Translation((0, 0.12, 0.2)) @ Matrix.Rotation(math.radians(82), 4, "X"), verts=bm.verts)
    low = min(v.co.z for v in bm.verts)
    bmesh.ops.translate(bm, vec=(0, 0, -low), verts=bm.verts)
    for i, (x, y) in enumerate(((-0.1, -0.12), (0.07, -0.18), (-0.02, -0.32), (0.18, -0.38), (-0.2, -0.36))):
        _maize(bm, rand, Vector((x, y, 0.035 if y < -0.17 else 0.07)), rand.uniform(0, math.pi), i % 2 == 0)
    kit_common.new_object("cesto", bm, ["ichu|earth|0.35", "ichu|earth|0.6", "ichu|earth|1.0", "inca_yellow|ichu|0.35", "ichu"])


def _maize(bm, rand, at: Vector, turn: float, husk: bool) -> None:
    """An ear about 16 cm long: a six-sided spindle, some with their husk pulled back."""
    axis = Vector((math.cos(turn), math.sin(turn), 0.0))
    side = Vector((-axis.y, axis.x, 0.0))
    up = Vector((0, 0, 1))
    rings = [(-0.08, 0.018), (-0.04, 0.032), (0.03, 0.028)]
    loops = [[bm.verts.new(at + axis * d + (side * math.cos(a) + up * math.sin(a)) * r) for a in (math.tau * i / 6 for i in range(6))] for d, r in rings]
    tip = bm.verts.new(at + axis * 0.085)
    faces = [bm.faces.new(list(reversed(loops[0])))]
    for a, b in zip(loops, loops[1:]):
        faces += [bm.faces.new([a[i], a[(i + 1) % 6], b[(i + 1) % 6], b[i]]) for i in range(6)]
    faces += [bm.faces.new([loops[-1][i], loops[-1][(i + 1) % 6], tip]) for i in range(6)]
    bmesh.ops.recalc_face_normals(bm, faces=faces)
    for f in faces:
        f.material_index = 3
    if husk:
        for s in (-1.0, 1.0):
            root = at - axis * 0.075
            _leaf(bm, root, root - axis * 0.09 + side * s * 0.06 - up * 0.015, 0.03, 4)


def _seat(name: str, rand) -> None:
    """A flat stone, worn on top, to sit by the fire."""
    bm = bmesh.new()
    size = Vector((rand.uniform(0.37, 0.42), rand.uniform(0.29, 0.33), 0.55))
    stone.hull_rock(bm, rand, size, 14, 0, 1, sink=0.05, shell=0.9)
    # Cut level at the height Sitting_Idle sits: the hips' joint is at 0.54.
    top = 0.42
    for v in bm.verts:
        v.co.z = min(v.co.z, top + rand.uniform(-0.01, 0.01))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    for f in bm.faces:
        f.material_index = 0 if f.normal.z > 0.55 else 1
    kit_common.new_object(name, bm, ["stone_light", "stone_light|stone_dark|0.4"])


def _rod(bm, a: Vector, b: Vector, radius: float, material: int, sides: int, caps: bool = True) -> None:
    before = set(bm.faces)
    axis = b - a
    matrix = Matrix.Translation((a + b) * 0.5) @ axis.to_track_quat("Z", "Y").to_matrix().to_4x4()
    bmesh.ops.create_cone(bm, cap_ends=caps, segments=sides, radius1=radius, radius2=radius * 0.85, depth=axis.length, matrix=matrix)
    for f in set(bm.faces) - before:
        f.material_index = material


def _leaf(bm, root: Vector, tip: Vector, width: float, material: int) -> None:
    """A flat pointed strip seen from both sides: a manta's corner or a maize husk."""
    along = (tip - root).normalized()
    side = along.cross(Vector((0, 0, 1))).normalized() * width * 0.5
    mid = (root + tip) * 0.5 + Vector((0, 0, 0.015))
    pts = [root, mid - side, tip, mid + side]
    for order in (pts, list(reversed(pts))):
        bm.faces.new([bm.verts.new(p) for p in order]).material_index = material


def _lathe(bm, rings: list, sides: int, outer: int, inner: int, chip=None) -> None:
    """A vessel through `rings` (height, radius) with a floor, painted inside and out. With
    `chip` (a random) one or two cells are missing from its rim."""
    gone = {2, 3} if chip is not None else set()
    for sign, material in ((1, outer), (-1, inner)):
        shrink = 0.0 if sign > 0 else 0.012
        loops = [[bm.verts.new((math.cos(math.tau * i / sides) * (r - shrink), math.sin(math.tau * i / sides) * (r - shrink), z + shrink * (k == 0)))
                  for i in range(sides)] for k, (z, r) in enumerate(rings)]
        floor = bm.faces.new(loops[0] if sign < 0 else list(reversed(loops[0])))
        floor.material_index = material
        for k in range(len(loops) - 1):
            for i in range(sides):
                if k == len(loops) - 2 and i in gone:
                    continue
                q = [loops[k][i], loops[k][(i + 1) % sides], loops[k + 1][(i + 1) % sides], loops[k + 1][i]]
                bm.faces.new(q if sign > 0 else list(reversed(q))).material_index = material
