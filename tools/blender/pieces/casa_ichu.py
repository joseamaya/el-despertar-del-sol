"""F12 task 3: a house with an ichu roof, the same size as the code kit's house.

4.5 m x 3.6 m, walls 2.2 m high, ridge 1.7 m above them (KitBuildings.house): a stone
footing, adobe walls with the door on the front (Godot +Z, Blender -Y), a stone lintel and
a thick thatched roof in three overlapping courses with a ragged hem, and a rolled ridge.
Centred on the origin, base at z = 0.
"""

import math

import bmesh
from mathutils import Matrix, Vector

import kit_common

WIDTH = 4.5
DEPTH = 3.6
WALL_TOP = 2.2
RISE = 1.7
WALL = 0.4
FOOTING = 0.6
DOOR = (0.9, 1.7)
OVERHANG = 0.4
THATCH = 0.34
COURSES = 3
SEGMENTS = 26
SEED = 11

# Material slots, in order: PaletteTuning colour names.
MATERIALS = ["stone_light", "stone_dark", "adobe", "ichu"]
STONE_LIGHT, STONE_DARK, ADOBE, ICHU = range(4)


def build() -> None:
    rand = kit_common.rng(SEED)
    bm = bmesh.new()
    hx, hy = WIDTH * 0.5, DEPTH * 0.5
    _footing(bm, rand, hx, hy)
    _walls(bm, rand, hx, hy)
    _roof(bm, rand, hx, hy)
    kit_common.new_object("casa_ichu", bm, MATERIALS)


def _footing(bm, rand, hx: float, hy: float) -> None:
    """Rows of stones under the adobe, all round, with the door gap on the front."""
    half_door = DOOR[0] * 0.5
    runs = [
        ((-hx, hy - WALL), (hx, hy), "x"),  # back
        ((-hx, -hy), (-half_door, -hy + WALL), "x"),  # front, left of the door
        ((half_door, -hy), (hx, -hy + WALL), "x"),  # front, right of the door
        ((-hx, -hy + WALL), (-hx + WALL, hy - WALL), "y"),  # left side
        ((hx - WALL, -hy + WALL), (hx, hy - WALL), "y"),  # right side
    ]
    for lo, hi, axis in runs:
        _stone_run(bm, rand, lo, hi, axis)


def _stone_run(bm, rand, lo, hi, axis: str) -> None:
    out = 0.03  # the footing juts out a little from the adobe
    z = 0.0
    row = 0
    while z < FOOTING - 0.04:
        h = min(rand.uniform(0.17, 0.26), FOOTING - z)
        a0, a1 = (lo[0], hi[0]) if axis == "x" else (lo[1], hi[1])
        a = a0 - (rand.uniform(0.0, 0.15) if row % 2 else 0.0)
        while a < a1 - 0.04:
            w = rand.uniform(0.3, 0.5)
            s0, s1 = max(a, a0), min(a + w, a1)
            if s1 - s0 > 0.08:
                if axis == "x":
                    box_lo = Vector((s0 + 0.015, lo[1] - out, z + 0.01))
                    box_hi = Vector((s1 - 0.015, hi[1] + out, z + h - 0.01))
                else:
                    box_lo = Vector((lo[0] - out, s0 + 0.015, z + 0.01))
                    box_hi = Vector((hi[0] + out, s1 - 0.015, z + h - 0.01))
                mat = STONE_DARK if rand.random() < 0.45 else STONE_LIGHT
                kit_common.add_box(bm, box_lo, box_hi, mat, 0.02, rand)
            a += w
        z += h
        row += 1


def _walls(bm, rand, hx: float, hy: float) -> None:
    """Adobe from the footing up, the gables on the sides and a lintel over the door."""
    half_door = DOOR[0] * 0.5
    j = 0.015
    boxes = [
        ((-hx, hy - WALL, FOOTING), (hx, hy, WALL_TOP)),  # back
        ((-hx, -hy, FOOTING), (-half_door, -hy + WALL, WALL_TOP)),  # front left
        ((half_door, -hy, FOOTING), (hx, -hy + WALL, WALL_TOP)),  # front right
        ((-half_door, -hy, DOOR[1] + 0.14), (half_door, -hy + WALL, WALL_TOP)),  # over the lintel
        ((-hx, -hy + WALL, FOOTING), (-hx + WALL, hy - WALL, WALL_TOP)),  # left
        ((hx - WALL, -hy + WALL, FOOTING), (hx, hy - WALL, WALL_TOP)),  # right
    ]
    for lo, hi in boxes:
        kit_common.add_box(bm, Vector(lo), Vector(hi), ADOBE, j, rand, flat_bottom=True)
    # Lintel: one long flat stone over the door, bedded into the wall on both sides.
    kit_common.add_box(
        bm,
        Vector((-half_door - 0.25, -hy - 0.04, DOOR[1])),
        Vector((half_door + 0.25, -hy + WALL + 0.02, DOOR[1] + 0.14)),
        STONE_DARK,
        0.015,
        rand,
    )
    for side in (-1.0, 1.0):
        x0, x1 = sorted((side * hx, side * (hx - WALL)))
        _gable(bm, x0, x1, hy)


def _gable(bm, x0: float, x1: float, hy: float) -> None:
    """The adobe triangle under the roof at one end of the house."""
    pts = [(-hy, WALL_TOP), (hy, WALL_TOP), (0.0, WALL_TOP + RISE - 0.05)]
    a = [bm.verts.new(Vector((x0, y, z))) for y, z in pts]
    b = [bm.verts.new(Vector((x1, y, z))) for y, z in pts]
    faces = [bm.faces.new(a), bm.faces.new(list(reversed(b)))]
    for i in range(3):
        k = (i + 1) % 3
        faces.append(bm.faces.new([a[i], b[i], b[k], a[k]]))
    for f in faces:
        f.material_index = ADOBE
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def _roof(bm, rand, hx: float, hy: float) -> None:
    """Two slopes of thatch in overlapping courses, and the rolled ridge on top."""
    ridge = WALL_TOP + RISE
    slope = RISE / hy
    span = hy + OVERHANG
    x0, x1 = -hx - OVERHANG, hx + OVERHANG
    for side in (-1.0, 1.0):
        normal = Vector((0.0, side * slope, 1.0)).normalized()
        for course in range(COURSES):
            u0 = course / COURSES - (0.06 if course else 0.0)
            u1 = (course + 1) / COURSES
            lift = 0.05 * (COURSES - course)  # the upper course lies over the lower

            def point(x: float, u: float, extra: float = 0.0) -> Vector:
                y = side * u * span
                return Vector((x, y, ridge - slope * abs(y))) + normal * (THATCH + lift + extra)

            top = [point(x0 + (x1 - x0) * i / SEGMENTS, max(u0, 0.0)) for i in range(SEGMENTS + 1)]
            hem = []
            for i in range(SEGMENTS + 1):
                x = x0 + (x1 - x0) * i / SEGMENTS + rand.uniform(-0.05, 0.05)
                # Ichu ends hang in tufts: every other point droops further.
                ragged = (rand.uniform(0.05, 0.11) if i % 2 else rand.uniform(0.0, 0.03)) if 0 < i < SEGMENTS else 0.03
                hem.append(point(x, u1 + ragged, -rand.uniform(0.02, 0.08)))
            _thick_strip(bm, top, hem, normal, THATCH, ICHU)
    _ridge_roll(bm, x0 - 0.05, x1 + 0.05, ridge + THATCH + 0.12)
    for x in (x0, x1):
        for side in (-1.0, 1.0):
            _verge_roll(bm, x, side, ridge, slope, span)


def _verge_roll(bm, x: float, side: float, ridge: float, slope: float, span: float) -> None:
    """A roll of ichu down the gable edge of one slope, so the end shows thickness."""
    before = set(bm.faces)
    normal = Vector((0.0, side * slope, 1.0)).normalized()
    top = Vector((x, 0.0, ridge)) + normal * (THATCH * 0.6)
    low = Vector((x, side * span, ridge - slope * span)) + normal * (THATCH * 0.6)
    axis = low - top
    mid = (top + low) * 0.5
    matrix = Matrix.Translation(mid) @ axis.to_track_quat("Z", "Y").to_matrix().to_4x4()
    bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=6, radius1=0.17, radius2=0.2, depth=axis.length, matrix=matrix
    )
    for f in set(bm.faces) - before:
        f.material_index = ICHU


def _thick_strip(bm, top: list, bottom: list, normal: Vector, thickness: float, material: int) -> None:
    """A closed slab between two polylines, `thickness` deep along -normal."""
    to = [bm.verts.new(p) for p in top]
    bo = [bm.verts.new(p) for p in bottom]
    ti = [bm.verts.new(p - normal * thickness) for p in top]
    bi = [bm.verts.new(p - normal * thickness) for p in bottom]
    faces = []
    n = len(top) - 1
    for i in range(n):
        faces.append(bm.faces.new([to[i], bo[i], bo[i + 1], to[i + 1]]))
        faces.append(bm.faces.new([ti[i + 1], bi[i + 1], bi[i], ti[i]]))
        faces.append(bm.faces.new([bo[i], bi[i], bi[i + 1], bo[i + 1]]))
        faces.append(bm.faces.new([ti[i], to[i], to[i + 1], ti[i + 1]]))
    faces.append(bm.faces.new([to[0], ti[0], bi[0], bo[0]]))
    faces.append(bm.faces.new([bo[n], bi[n], ti[n], to[n]]))
    for f in faces:
        f.material_index = material
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def _ridge_roll(bm, x0: float, x1: float, z: float) -> None:
    """A thick roll of ichu along the ridge."""
    before = set(bm.faces)
    matrix = Matrix.Translation(Vector(((x0 + x1) * 0.5, 0.0, z))) @ Matrix.Rotation(math.pi * 0.5, 4, "Y")
    bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=8, radius1=0.2, radius2=0.2, depth=x1 - x0, matrix=matrix
    )
    for f in set(bm.faces) - before:
        f.material_index = ICHU
