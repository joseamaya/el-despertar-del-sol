"""The parts of a one-room house (F12 task 3, split out in F13 task 4): stone footing, adobe or
stone walls with the door on the front (Godot +Z, Blender -Y), a stone lintel, and a thick
roof of ichu in overlapping courses with a rolled ridge. Centred on the origin, base at z = 0.
"""

import math
from dataclasses import dataclass

import bmesh
from mathutils import Matrix, Vector

import kit_common
import stone

RISE = 1.7
WALL = 0.4
FOOTING = 0.6
DOOR = (0.9, 1.7)
LINTEL = 0.14
OVERHANG = 0.4
THATCH = 0.34
COURSES = 3
# The hem of a course, from its top down: how far out (share of the slope) and how deep.
LIP = [(-0.03, 0.02), (0.012, 0.2), (0.012, 0.6)]

# Material slots of an adobe house, in order: PaletteTuning colour names.
# The shade inside (F14 task 7): past stone_dark on the way from stone_light, so that the door
# reads as an opening also when the front is in shadow. The far house uses it too.
SHADE = "stone_light|stone_dark|1.9"
MATERIALS = ["stone_light", "stone_dark", "adobe", "ichu", SHADE]
STONE_LIGHT, STONE_DARK, ADOBE, ICHU, INSIDE = range(5)


@dataclass
class House:
    """Footprint (walls included), height of the walls and how finely the hem is cut."""

    width: float
    depth: float
    wall_top: float
    segments: int = 14
    # Height and width of the footing's stones, from and to.
    footing_course: tuple = (0.17, 0.26)
    footing_stone: tuple = (0.3, 0.5)


NORMAL = House(4.5, 3.6, 2.2)
BIG = House(7.0, 4.2, 2.6, 13, (0.27, 0.33), (0.42, 0.72))


def adobe_house(name: str, house: House, seed: int) -> None:
    rand = kit_common.rng(seed)
    bm = bmesh.new()
    hx, hy = house.width * 0.5, house.depth * 0.5
    _footing(bm, rand, hx, hy, house)
    _walls(bm, rand, hx, hy, house.wall_top)
    _shade_inside(bm, hx, hy, INSIDE)
    _lining(bm, hx, hy, house.wall_top, INSIDE)
    roof(bm, rand, house, ICHU, INSIDE)
    kit_common.new_object(name, bm, MATERIALS)


def _shade_inside(bm, hx: float, hy: float, material: int) -> None:
    """The faces that look into the room take the shade; the door's reveals do not."""
    x, y = hx - WALL + 0.05, hy - WALL + 0.05
    for f in bm.faces:
        c = f.calc_center_median()
        if abs(c.x) < x and abs(c.y) < y:
            f.material_index = material


def _lining(bm, hx: float, hy: float, top: float, material: int) -> None:
    """Smooth walls just before the footing's stones, or light shows between them."""
    x, y = hx - WALL - 0.05, hy - WALL - 0.05
    ring = [(-x, -hy + WALL), (-x, y), (x, y), (x, -hy + WALL)]
    for a, b in zip(ring, ring[1:]):
        pts = [Vector((*a, 0.0)), Vector((*b, 0.0)), Vector((*b, top)), Vector((*a, top))]
        f = bm.faces.new([bm.verts.new(p) for p in pts])
        f.material_index = material
        f.normal_update()
        if f.normal.dot(f.calc_center_median()) > 0.0:  # into the room
            f.normal_flip()


def _footing(bm, rand, hx: float, hy: float, house: House) -> None:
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
        _stone_run(bm, rand, lo, hi, axis, house)


def _stone_run(bm, rand, lo, hi, axis: str, house: House) -> None:
    out = 0.03  # the footing juts out a little from the adobe
    z = 0.0
    row = 0
    while z < FOOTING - 0.04:
        h = min(rand.uniform(*house.footing_course), FOOTING - z)
        a0, a1 = (lo[0], hi[0]) if axis == "x" else (lo[1], hi[1])
        a = a0 - (rand.uniform(0.0, 0.15) if row % 2 else 0.0)
        while a < a1 - 0.04:
            w = rand.uniform(*house.footing_stone)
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


def _walls(bm, rand, hx: float, hy: float, wall_top: float) -> None:
    """Adobe from the footing up, the gables on the sides and a lintel over the door."""
    half_door = DOOR[0] * 0.5
    j = 0.015
    boxes = [
        ((-hx, hy - WALL, FOOTING), (hx, hy, wall_top)),  # back
        ((-hx, -hy, FOOTING), (-half_door, -hy + WALL, wall_top)),  # front left
        ((half_door, -hy, FOOTING), (hx, -hy + WALL, wall_top)),  # front right
        ((-half_door, -hy, DOOR[1] + LINTEL), (half_door, -hy + WALL, wall_top)),  # over the lintel
        ((-hx, -hy + WALL, FOOTING), (-hx + WALL, hy - WALL, wall_top)),  # left
        ((hx - WALL, -hy + WALL, FOOTING), (hx, hy - WALL, wall_top)),  # right
    ]
    for lo, hi in boxes:
        kit_common.add_box(bm, Vector(lo), Vector(hi), ADOBE, j, rand, flat_bottom=True)
    # Lintel: one long flat stone over the door, bedded into the wall on both sides.
    kit_common.add_box(
        bm,
        Vector((-half_door - 0.25, -hy - 0.04, DOOR[1])),
        Vector((half_door + 0.25, -hy + WALL + 0.02, DOOR[1] + LINTEL)),
        STONE_DARK,
        0.015,
        rand,
    )
    for side in (-1.0, 1.0):
        x0, x1 = sorted((side * hx, side * (hx - WALL)))
        _gable(bm, x0, x1, hy, wall_top)
        _end_slab(bm, side, hx, hy, wall_top)


def _end_slab(bm, side: float, hx: float, hy: float, wall_top: float) -> None:
    """One slab of adobe over each gable end, from the footing to the ridge. The blocks behind
    it are cut with some jitter, and the dark room showed through their joints as black
    lines (F15)."""
    y = hy - 0.02
    outline = [(-y, FOOTING), (y, FOOTING), (y, wall_top), (0.0, wall_top + RISE - 0.05), (-y, wall_top)]
    # Proud of the jitter, short of the footing, which juts out 3 cm.
    a = [bm.verts.new(Vector((side * (hx - 0.1), v, z))) for v, z in outline]
    b = [bm.verts.new(Vector((side * (hx + 0.02), v, z))) for v, z in outline]
    faces = [bm.faces.new(a), bm.faces.new(list(reversed(b)))]
    for i in range(5):
        k = (i + 1) % 5
        faces.append(bm.faces.new([a[i], b[i], b[k], a[k]]))
    for f in faces:
        f.material_index = ADOBE
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def _gable(bm, x0: float, x1: float, hy: float, wall_top: float, material: int = ADOBE) -> None:
    """The triangle under the roof at one end of the house."""
    pts = [(-hy, wall_top), (hy, wall_top), (0.0, wall_top + RISE - 0.05)]
    a = [bm.verts.new(Vector((x0, y, z))) for y, z in pts]
    b = [bm.verts.new(Vector((x1, y, z))) for y, z in pts]
    faces = [bm.faces.new(a), bm.faces.new(list(reversed(b)))]
    for i in range(3):
        k = (i + 1) % 3
        faces.append(bm.faces.new([a[i], b[i], b[k], a[k]]))
    for f in faces:
        f.material_index = material
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def roof(bm, rand, house: House, material: int, ceiling_material: int) -> None:
    """Two slopes of thatch in overlapping courses, and the rolled ridge on top."""
    hx, hy, segments = house.width * 0.5, house.depth * 0.5, house.segments
    ridge = house.wall_top + RISE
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

            top = [point(x0 + (x1 - x0) * i / segments, max(u0, 0.0)) for i in range(segments + 1)]
            # A rounded lip that wavers along the roof: the loose ends are cards of straw laid
            # over it (SectorContact), for a hem cut in points read as the teeth of a saw.
            wave = [rand.uniform(0.0, math.tau) for _ in range(3)]
            rows = [[], [], []]
            for i in range(segments + 1):
                x = x0 + (x1 - x0) * i / segments
                droop = 0.03 + 0.012 * sum(math.sin(x * k + w) for k, w in zip((2.3, 4.1, 6.7), wave))
                droop += rand.uniform(-0.006, 0.006)
                for row, (out, down) in zip(rows, LIP):
                    row.append(point(x, u1 + droop + out, -down * THATCH))
            _thick_strip(bm, top, rows, normal, THATCH, material, course == COURSES - 1)
        # The underside of the whole slope, seen beneath the overhang at the gables.
        eave = side * span
        under = [Vector((x, y, ridge + 0.05 - slope * abs(y))) for x, y in [(x0, 0.0), (x0, eave), (x1, eave), (x1, 0.0)]]
        f = bm.faces.new([bm.verts.new(p) for p in (under if side < 0.0 else reversed(under))])
        f.material_index = material
        f.normal_update()
        if f.normal.z > 0.0:
            f.normal_flip()
    # A fin inside the ridge: the sun got in between the roll and the thatch, and drew a bright
    # line across the house's shadow (F15 task 8).
    x, low, high = hx + OVERHANG - 0.05, ridge - 0.1, ridge + THATCH + 0.12
    fin = [(-x, low), (x, low), (x, high), (-x, high)]
    for pts in (fin, fin[::-1]):
        f = bm.faces.new([bm.verts.new(Vector((a, 0.0, z))) for a, z in pts])
        f.material_index = material
    # A ceiling under the thatch, or the sky shows through the door.
    ceiling = [Vector((x, y, house.wall_top)) for x, y in [(-hx, -hy), (-hx, hy), (hx, hy), (hx, -hy)]]
    bm.faces.new([bm.verts.new(p) for p in ceiling]).material_index = ceiling_material
    _ridge_roll(bm, x0 - 0.05, x1 + 0.05, ridge + THATCH + 0.12, material)
    for x in (x0, x1):
        for side in (-1.0, 1.0):
            _verge_roll(bm, x, side, ridge, slope, span, material)


def _verge_roll(bm, x: float, side: float, ridge: float, slope: float, span: float, material: int) -> None:
    """A roll of ichu down the gable edge of one slope, so the end shows thickness."""
    before = set(bm.faces)
    normal = Vector((0.0, side * slope, 1.0)).normalized()
    # Up to the middle, where both rolls meet: no sky between them and the ridge.
    top = Vector((x, 0.0, ridge + THATCH * 0.6 / normal.z))
    low = Vector((x, side * span, ridge - slope * span)) + normal * (THATCH * 0.6)
    axis = low - top
    mid = (top + low) * 0.5
    matrix = Matrix.Translation(mid) @ axis.to_track_quat("Z", "Y").to_matrix().to_4x4()
    bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=6, radius1=0.17, radius2=0.2, depth=axis.length, matrix=matrix
    )
    for f in set(bm.faces) - before:
        f.material_index = material
        f.smooth = len(f.verts) == 4


def _thick_strip(bm, top: list, lip: list, normal: Vector, thickness: float, material: int, under: bool) -> None:
    """A slab from the polyline `top` over the rows of its rounded `lip`, `thickness` deep along
    -normal. Without `under` it has no inner side: the course below hides it."""
    rows = [[bm.verts.new(p) for p in row] for row in [top, *lip]]
    ti = [bm.verts.new(p - normal * thickness) for p in top]
    bi = [bm.verts.new(p - normal * thickness) for p in lip[0]]
    faces = []
    n = len(top) - 1
    for a, b in zip(rows, [*rows[1:], bi]):
        for i in range(n):
            faces.append(bm.faces.new([a[i], b[i], b[i + 1], a[i + 1]]))
    if under:
        for i in range(n):
            faces.append(bm.faces.new([ti[i + 1], bi[i + 1], bi[i], ti[i]]))
    for f in faces:
        f.smooth = True
    for i in (0, n):
        end = [row[i] for row in rows] + [bi[i], ti[i]]
        faces.append(bm.faces.new(end if i else end[::-1]))
    for f in faces:
        f.material_index = material
    bmesh.ops.recalc_face_normals(bm, faces=faces)
    bm.normal_update()
    # An open slab has no inside to tell its normals by: its top looks along `normal`.
    if faces[0].normal.dot(normal) < 0.0:
        bmesh.ops.reverse_faces(bm, faces=faces)


def _ridge_roll(bm, x0: float, x1: float, z: float, material: int) -> None:
    """A thick roll of ichu along the ridge."""
    before = set(bm.faces)
    matrix = Matrix.Translation(Vector(((x0 + x1) * 0.5, 0.0, z))) @ Matrix.Rotation(math.pi * 0.5, 4, "Y")
    bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=8, radius1=0.2, radius2=0.2, depth=x1 - x0, matrix=matrix
    )
    for f in set(bm.faces) - before:
        f.material_index = material
        f.smooth = len(f.verts) == 4


# Material slots of a stone house: the wall stones' tones, the gaps between them and the roof.
STONE_MATERIALS = stone.TONES + [stone.GAPS, "ichu", SHADE]
GAP, STONE_ICHU, STONE_INSIDE = (len(stone.TONES) + i for i in range(3))
# How far the dark core sits behind the face of the stones.
INSET = 0.05


def stone_house(name: str, house: House, seed: int, course: tuple, widths: tuple) -> None:
    """The same house with walls and gables of fieldstone up to the thatch: a dark core with
    dressed stones on the outside, long stones at the corners, big ones at the door."""
    rand = kit_common.rng(seed)
    bm = bmesh.new()
    hx, hy, top = house.width * 0.5, house.depth * 0.5, house.wall_top
    _stone_core(bm, hx, hy, top)
    half_door = DOOR[0] * 0.5
    jamb = 0.3
    heights = _courses(rand, top, course)
    # Each face is laid along +X on the -Y side and turned into place.
    faces = [(0.0, house.width, hy), (math.pi, house.width, hy), (math.pi * 0.5, house.depth, hx), (-math.pi * 0.5, house.depth, hx)]
    for i, (angle, length, out) in enumerate(faces):
        before = set(bm.verts)
        z = 0.0
        for row, h in enumerate(heights):
            spans = [(-length * 0.5, length * 0.5)]
            if i == 0 and z < DOOR[1] + LINTEL - 0.05:
                spans = [(-length * 0.5, -half_door - jamb), (half_door + jamb, length * 0.5)]
            for a, b in spans:
                _stone_row(bm, rand, a, b, z, z + h, out, widths, row)
            z += h
        if i > 1:
            _stone_gable(bm, rand, length * 0.5, top, out, course, widths)
        turn = Matrix.Rotation(angle, 4, "Z")
        for v in bm.verts:
            if v not in before:
                v.co = turn @ v.co
    _door_stones(bm, rand, hy, half_door, jamb)
    _shade_inside(bm, hx, hy, STONE_INSIDE)
    roof(bm, rand, house, STONE_ICHU, STONE_INSIDE)
    bm.normal_update()
    kit_common.new_object(name, bm, STONE_MATERIALS)


def _courses(rand, height: float, course: tuple) -> list:
    """Uneven course heights that add up to `height`."""
    count = max(1, round(height / ((course[0] + course[1]) * 0.5)))
    raw = [rand.uniform(*course) for _ in range(count)]
    return [h * height / sum(raw) for h in raw]


def _stone_row(bm, rand, a: float, b: float, z0: float, z1: float, out: float, widths: tuple, row: int) -> None:
    """One course from `a` to `b` on the -Y face at y = -out."""

    def emit(x0, x1, lo, hi, _row):
        # Darker towards the ground, as a wall that takes the splash of the rain.
        tones = [1, 2, 2, 3, 3] if lo < 0.5 else [0, 1, 1, 2, 2, 3]
        cut = z0 + (z1 - z0) * rand.uniform(0.4, 0.6)
        # Some stones are two thin ones, and beds are not level: fieldstone, not masonry.
        thin = z1 - z0 > 0.3 and rand.random() < 0.22
        for lo_z, hi_z in ((z0, cut), (cut, z1)) if thin else ((z0, z1),):
            stone.wall_stone(bm, rand, a + x0, a + x1, lo_z, hi_z, lambda _z: out, rand.choice(tones), bulge=0.06, chamfer=(0.03, 0.14), jitter=0.025)

    if row % 2:  # courses() staggers odd rows only when it lays them all itself
        first = rand.uniform(widths[0] * 0.5, widths[0])
        emit(0.0, min(first, b - a), z0, z1, row)
        a += first
    if b - a > 0.1:
        stone.courses(rand, b - a, [z1 - z0], widths, lambda z: z0 + z, emit)


def _stone_gable(bm, rand, half: float, base: float, out: float, course: tuple, widths: tuple) -> None:
    """Shorter and shorter courses up to the ridge; their stepped ends hide in the thatch."""
    z = 0.0
    for row, h in enumerate(_courses(rand, RISE - 0.05, course)):
        reach = half * (1.0 - (z + h * 0.5) / RISE)
        if reach > 0.12:
            _stone_row(bm, rand, -reach, reach, base + z, base + z + h, out, widths, 0)
        z += h


def _stone_core(bm, hx: float, hy: float, top: float) -> None:
    half_door = DOOR[0] * 0.5
    x, y = hx - INSET, hy - INSET
    boxes = [
        ((-x, y - WALL, 0.0), (x, y, top)),
        ((-x, -y, 0.0), (-half_door, -y + WALL, top)),
        ((half_door, -y, 0.0), (x, -y + WALL, top)),
        ((-half_door, -y, DOOR[1] + LINTEL), (half_door, -y + WALL, top)),
        ((-x, -y + WALL, 0.0), (-x + WALL, y - WALL, top)),
        ((x - WALL, -y + WALL, 0.0), (x, y - WALL, top)),
    ]
    for lo, hi in boxes:
        kit_common.add_box(bm, Vector(lo), Vector(hi), GAP)
    for side in (-1.0, 1.0):
        x0, x1 = sorted((side * x, side * (x - WALL)))
        _gable(bm, x0, x1, hy, top, GAP)


def _door_stones(bm, rand, hy: float, half_door: float, jamb: float) -> None:
    """Upright blocks at both sides of the door, as deep as the wall, and the lintel."""
    for side in (-1.0, 1.0):
        heights = _courses(rand, DOOR[1], (0.36, 0.5))
        z = 0.0
        for h in heights:
            x0, x1 = sorted((side * half_door, side * (half_door + jamb)))
            lo = Vector((x0, -hy - 0.03, z + 0.008))
            hi = Vector((x1, -hy + WALL, z + h - 0.008))
            kit_common.add_box(bm, lo, hi, rand.choice([0, 1, 2]), 0.012, rand)
            z += h
    lo = Vector((-half_door - jamb - 0.05, -hy - 0.05, DOOR[1]))
    hi = Vector((half_door + jamb + 0.05, -hy + WALL, DOOR[1] + LINTEL + 0.06))
    kit_common.add_box(bm, lo, hi, 0, 0.012, rand)
