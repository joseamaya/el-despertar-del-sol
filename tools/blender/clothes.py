"""Clothes over the UAL1 mannequin (F12 tasks 3 and 5): the unku and the manta.

Blender axes: the body faces -Y. Measurements come from the mannequin with a margin of
2-3 cm. Weights are copied from the body (garment_common.skin_from_body), with the hem
pulled towards the pelvis so it swings with the hips.
"""

import math

import bmesh
from mathutils import Vector

import garment_common
import kit_common

# Unku rings, from the hem up: (height, half width, front y, back y).
UNKU_RINGS = [
    (0.55, 0.215, -0.15, 0.13),
    (0.62, 0.21, -0.145, 0.128),
    (0.78, 0.2, -0.135, 0.125),
    (0.95, 0.182, -0.13, 0.142),
    (1.1, 0.168, -0.143, 0.133),
    (1.25, 0.178, -0.158, 0.143),
    (1.36, 0.192, -0.158, 0.18),
    (1.45, 0.205, -0.12, 0.165),
    (1.5, 0.085, -0.07, 0.125),
]
CROTCH = 0.92
THICKNESS = 0.012
# Where a load on the back starts: just behind the unku.
LOAD_BACK = 0.16


def ring_at(rings: list, z: float) -> tuple:
    """A ring interpolated between the two around height `z`."""
    for lo, hi in zip(rings, rings[1:]):
        if lo[0] <= z <= hi[0]:
            t = (z - lo[0]) / (hi[0] - lo[0])
            return tuple(a + (b - a) * t for a, b in zip(lo, hi))
    raise ValueError(z)


def unku(rings: list, sides: int, materials: list, material_at, name: str = "Unku"):
    """A tube of wool from above the knee to the neck, a little square in section.
    `material_at(row, column)` gives each face's material index (row 0 is the hem)."""
    bm = bmesh.new()
    verts = []
    for z, half_w, y_front, y_back in rings:
        centre_y = (y_front + y_back) * 0.5
        half_d = (y_back - y_front) * 0.5
        ring = []
        for i in range(sides):
            a = 2.0 * math.pi * i / sides
            c, s = math.cos(a), math.sin(a)
            # Superellipse: woven cloth hangs flatter than a cylinder.
            x = half_w * math.copysign(abs(c) ** 0.7, c)
            y = centre_y + half_d * math.copysign(abs(s) ** 0.7, s)
            ring.append(bm.verts.new(Vector((x, y, z))))
        verts.append(ring)
    for r in range(len(verts) - 1):
        for i in range(sides):
            k = (i + 1) % sides
            face = bm.faces.new([verts[r][i], verts[r][k], verts[r + 1][k], verts[r + 1][i]])
            face.material_index = material_at(r, i)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    face = bm.faces[0]
    centre = face.calc_center_median()
    if face.normal.dot(Vector((centre.x, centre.y, 0.0))) < 0.0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    return solid(kit_common.new_object(name, bm, materials))


# The manta, from the collar down: (height, [(x, y) of the right half, from its front edge
# round to the middle of the back]). Below the shoulders it hangs behind the arms.
MANTA_RINGS = [
    (1.535, [(0.075, -0.055), (0.095, 0.03), (0.0, 0.12)]),
    (1.455, [(0.175, -0.105), (0.24, 0.02), (0.15, 0.17), (0.0, 0.205)]),
    (1.33, [(0.15, 0.075), (0.18, 0.13), (0.0, 0.215)]),
    (1.05, [(0.145, 0.1), (0.18, 0.16), (0.0, 0.21)]),
    (0.8, [(0.162, 0.1), (0.2, 0.165), (0.0, 0.215)]),
    (0.74, [(0.165, 0.1), (0.205, 0.165), (0.0, 0.215)]),
]
MANTA_COLUMNS = 17
KNOT = Vector((0.0, -0.185, 1.415))


def manta(materials: list, band_rows: int = 1, name: str = "Manta", shape: list = MANTA_RINGS, knot_at: Vector = KNOT):
    """A wool mantle over the shoulders and down the back, its two front corners knotted on
    the chest at `knot_at`. Material 0 is the cloth; material 1, a band along the hem."""
    bm = bmesh.new()
    rows = []
    for z, half in shape:
        path = [Vector((x, y)) for x, y in half] + [Vector((-x, y)) for x, y in reversed(half[:-1])]
        rows.append([bm.verts.new(Vector((p.x, p.y, z))) for p in _resample(path, MANTA_COLUMNS)])
    count = len(rows)
    for r in range(count - 1):
        for c in range(MANTA_COLUMNS - 1):
            face = bm.faces.new([rows[r][c], rows[r][c + 1], rows[r + 1][c + 1], rows[r + 1][c]])
            # Rows run from the collar down: the band is at the bottom.
            face.material_index = 1 if r >= count - 1 - band_rows else 0
    # The front corners, drawn in to the knot.
    knot_hi = bm.verts.new(knot_at + Vector((0.0, 0.0, 0.03)))
    knot_lo = bm.verts.new(knot_at + Vector((0.0, 0.0, -0.03)))
    for c in (0, MANTA_COLUMNS - 1):
        bm.faces.new([rows[0][c], rows[1][c], knot_lo, knot_hi]).material_index = 0
    knot = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.028)
    for v in knot["verts"]:
        v.co = Vector((v.co.x, v.co.y * 0.7, v.co.z)) + knot_at
    for f in {f for v in knot["verts"] for f in v.link_faces}:
        f.material_index = 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    for f in bm.faces:
        out = f.calc_center_median() - Vector((0.0, 0.02, f.calc_center_median().z))
        if f.normal.dot(out) < 0.0:
            f.normal_flip()
    return solid(kit_common.new_object(name, bm, materials))


# The wrap (a manta worn under the right arm): how far it stands off the unku, its columns and
# rows, and the angle left open on the left side. Angles as in `unku`: 0 is the left side
# (+X), 90 the back, 180 the right side, 270 the front.
WRAP_OFF = 0.022
WRAP_COLUMNS = 22
WRAP_ROWS = 6
WRAP_OPEN_DEG = 24.0


def wrap(rings: list, materials: list, knot: Vector, hem: tuple, name: str = "Manta"):
    """A mantle wrapped round the body under the right arm, its two top corners tied on the
    left shoulder at `knot` and open down the left side (Cobo, XIV-II). `rings` are the unku's under it;
    `hem` its height (front, back). Material 0 is the cloth; 1, a band along the hem."""
    bm = bmesh.new()
    rows = []
    for r in range(WRAP_ROWS + 1):
        row = []
        for c in range(WRAP_COLUMNS + 1):
            u = c / WRAP_COLUMNS
            a = math.radians(WRAP_OPEN_DEG + (360.0 - 2.0 * WRAP_OPEN_DEG) * u)
            # 0 at the shoulder's two corners, 1 under the right arm.
            across = 0.5 - 0.5 * math.cos(a)
            top = 1.47 - 0.2 * across**0.8
            back = 0.5 + 0.5 * math.sin(a)
            low = hem[0] + (hem[1] - hem[0]) * back
            # The last row is the band.
            t = r / (WRAP_ROWS - 1) if r < WRAP_ROWS else 1.0
            z = top + (low + 0.05 - top) * t if r < WRAP_ROWS else low
            _z, half_w, y_front, y_back = ring_at(rings, z)
            off = WRAP_OFF + 0.012 * t
            c_, s = math.cos(a), math.sin(a)
            x = (half_w + off) * math.copysign(abs(c_) ** 0.7, c_)
            y = (y_front + y_back) * 0.5 + ((y_back - y_front) * 0.5 + off) * math.copysign(abs(s) ** 0.7, s)
            row.append(bm.verts.new(Vector((x, y, z))))
        rows.append(row)
    for r in range(WRAP_ROWS):
        for c in range(WRAP_COLUMNS):
            face = bm.faces.new([rows[r][c], rows[r][c + 1], rows[r + 1][c + 1], rows[r + 1][c]])
            face.material_index = 1 if r == WRAP_ROWS - 1 else 0
    # The two corners, drawn up over the shoulder to the knot.
    for c, k in ((0, 1), (WRAP_COLUMNS, WRAP_COLUMNS - 1)):
        tie = bm.verts.new(knot)
        bm.faces.new([rows[0][c], rows[0][k], tie])
    ball = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.03)
    for v in ball["verts"]:
        v.co = Vector((v.co.x, v.co.y, v.co.z * 0.7)) + knot
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    for f in bm.faces:
        at = f.calc_center_median()
        out = at - knot if (at - knot).length < 0.032 else Vector((at.x, at.y - 0.01, max(0.0, at.z - 1.4)))
        if f.normal.dot(out) < 0.0:
            f.normal_flip()
    return solid(kit_common.new_object(name, bm, materials))


def strap(bm, rings: list, material: int) -> None:
    """A band from the left hip across the chest and the back to the right shoulder."""
    columns = 24
    band = []
    for c in range(columns):
        a = 2.0 * math.pi * c / columns
        z = 0.93 + 0.53 * (0.5 - 0.5 * math.cos(a)) ** 0.9
        band.append([bm.verts.new(over(rings, a, z + dz, THICKNESS + 0.004)) for dz in (-0.018, 0.018)])
    for c in range(columns):
        k = (c + 1) % columns
        f = bm.faces.new([band[c][0], band[k][0], band[k][1], band[c][1]])
        f.material_index = material
        _face_out(f, Vector((0.0, 0.0, f.calc_center_median().z)))


def closed_front(rings: list, materials: list, low: float, name: str = "MantaFront"):
    """The two ends of a mantle worn closed, hanging over the chest down to `low`, inside the
    arms. Goes under `manta`, whose corners cover its top. Material 1 is its hem band."""
    bm = bmesh.new()
    for side in (-1.0, 1.0):
        rows = []
        for z in (1.45, 1.36, 1.25, 1.12, low + 0.05, low):
            # From a little past the middle, so the two ends overlap, to the side.
            angles = [math.radians(270.0 + side * d) for d in (-4.0, 14.0, 34.0, 56.0)]
            rows.append([bm.verts.new(over(rings, a, z, 0.02 + 0.004 * side)) for a in angles])
        for k in range(len(rows) - 1):
            for c in range(3):
                f = bm.faces.new([rows[k][c], rows[k][c + 1], rows[k + 1][c + 1], rows[k + 1][c]])
                f.material_index = 1 if k == len(rows) - 2 else 0
                _face_out(f, Vector((0.0, 0.05, f.calc_center_median().z)))
    return solid(kit_common.new_object(name, bm, materials))


def load(materials: list, seed: int = 4, out: float = 0.0, knot_z: float = 1.37) -> tuple:
    """A q'epi: a bundle of belongings in a mantle on the back, its two ends over the
    shoulders and knotted on the chest, as mothers carried their children (Cobo, XIV-VI).
    Returns (bundle, ties): the bundle is rigid; the ties follow the shoulders. Material 0 is
    the cloth; 1, its woven stripes. `out` moves it away from the body, over a mantle, and
    `knot_z` is the knot's height."""
    rand = kit_common.rng(seed)
    bm = bmesh.new()
    sides = 12
    # (height, half width, how far it stands out behind the back)
    outline = [(1.0, 0.07, 0.07), (1.04, 0.15, 0.17), (1.14, 0.2, 0.24), (1.17, 0.205, 0.25), (1.33, 0.2, 0.235), (1.36, 0.185, 0.22), (1.48, 0.1, 0.13)]
    rows = []
    for z, half_w, deep in outline:
        row = []
        for i in range(sides):
            a = 2.0 * math.pi * i / sides
            k = 1.0 + rand.uniform(-0.09, 0.09)
            row.append(bm.verts.new((math.cos(a) * half_w * k, LOAD_BACK + out + deep * 0.5 + math.sin(a) * deep * 0.5 * k, z)))
        rows.append(row)
    for r in range(len(rows) - 1):
        for i in range(sides):
            j = (i + 1) % sides
            f = bm.faces.new([rows[r][i], rows[r][j], rows[r + 1][j], rows[r + 1][i]])
            f.material_index = 1 if r in (2, 4) else 0
    for row in (rows[0], rows[-1]):
        bm.faces.new(row)
    middle = Vector((0.0, LOAD_BACK + out + 0.12, 1.24))
    for f in bm.faces:
        _face_out(f, middle)
    bundle = kit_common.new_object("Qepi", bm, materials)
    bm = bmesh.new()
    for side in (-1.0, 1.0):
        up = out * 0.25
        path = [(0.1, 0.25 + out, 1.44), (0.115, 0.16 + out, 1.525 + up), (0.11, 0.04, 1.555 + up), (0.105, -0.07 - up, 1.525 + up), (0.08, -0.145 - up, 1.45), (0.0, -0.192 - up, knot_z + 0.005)]
        rows = []
        for i, (x, y, z) in enumerate(path):
            half = 0.045 if i < len(path) - 1 else 0.02
            rows.append([bm.verts.new((side * (x + d), y, z - abs(d) * 0.2)) for d in (-half, 0.0, half)])
        for k in range(len(rows) - 1):
            for c in range(2):
                f = bm.faces.new([rows[k][c], rows[k][c + 1], rows[k + 1][c + 1], rows[k + 1][c]])
                _face_out(f, Vector((0.0, 0.03, 1.36)))
    _knot(bm, Vector((0.0, -0.2 - out * 0.25, knot_z)))
    return bundle, solid(kit_common.new_object("QepiTies", bm, materials))


def over(rings: list, a: float, z: float, off: float) -> tuple:
    """The point at angle `a` and height `z`, `off` metres outside the clothes `rings`."""
    _z, half_w, y_front, y_back = ring_at(rings, z)
    c, s = math.cos(a), math.sin(a)
    x = (half_w + off) * math.copysign(abs(c) ** 0.7, c)
    y = (y_front + y_back) * 0.5 + ((y_back - y_front) * 0.5 + off) * math.copysign(abs(s) ** 0.7, s)
    return (x, y, z)


def _face_out(face, middle: Vector) -> None:
    face.normal_update()
    if face.normal.dot(face.calc_center_median() - middle) < 0.0:
        face.normal_flip()


def _knot(bm, at: Vector) -> None:
    ball = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.028)
    for v in ball["verts"]:
        v.co = Vector((v.co.x, v.co.y * 0.7, v.co.z)) + at
    for f in {f for v in ball["verts"] for f in v.link_faces}:
        _face_out(f, at)


def bag(rings: list, materials: list, name: str = "Chuspa"):
    """A woven bag on the left hip, its strap across the chest and the back to the right
    shoulder. Material 0 is the cloth; 1, the stripes. `rings` are the unku's under it."""
    bm = bmesh.new()
    strap(bm, rings, 1)
    # The bag: three rows of cloth, the middle one striped, fuller at the bottom.
    rows = []
    for z, half, thick in ((0.93, 0.06, 0.018), (0.875, 0.07, 0.028), (0.82, 0.075, 0.034), (0.75, 0.066, 0.02)):
        x0 = ring_at(rings, z)[1] + THICKNESS + 0.004
        rows.append([bm.verts.new((x, y - 0.03, z)) for x, y in ((x0, -half), (x0 + thick * 2.0, -half * 0.8), (x0 + thick * 2.0, half * 0.8), (x0, half))])
    faces = []
    for r in range(3):
        for i in range(4):
            j = (i + 1) % 4
            f = bm.faces.new([rows[r][i], rows[r][j], rows[r + 1][j], rows[r + 1][i]])
            f.material_index = 1 if r == 1 else 0
            faces.append(f)
    faces += [bm.faces.new(rows[0]), bm.faces.new(rows[3])]
    middle = sum((v.co for row in rows for v in row), Vector()) / 16.0
    for f in faces:
        f.normal_update()
        if f.normal.dot(f.calc_center_median() - middle) < 0.0:
            f.normal_flip()
    return kit_common.new_object(name, bm, materials)


def skin(obj, body, armature) -> None:
    """Weights from the body, the hem swinging with the hips."""
    lowest = min(v.co.z for v in obj.data.vertices)
    garment_common.skin_from_body(obj, body, armature, blend_below=CROTCH, hem=lowest)


# Where a long skirt starts to follow the legs, where it does so fully, and the knee.
SKIRT = (0.95, 0.66)
SKIRT_LEGS = 0.92
KNEE = (0.62, 0.42)


def skin_long(obj, body, armature) -> None:
    """Weights for cloth that reaches the calves: each half goes with its leg, thigh and calf,
    and the middle with both, so the shins stay inside at every step and the cloth folds over
    the knees when she sits. They depend only on the place, so layers do not cross."""
    garment_common.skin_from_body(obj, body, armature)
    groups = obj.vertex_groups
    for v in obj.data.vertices:
        legs = _ease(SKIRT[0], SKIRT[1], v.co.z)
        if legs <= 0.0:
            continue
        for g in v.groups:
            g.weight *= 1.0 - legs
        left = _ease(-0.11, 0.11, v.co.x)
        calf = _ease(KNEE[0], KNEE[1], v.co.z)
        groups["pelvis"].add([v.index], legs * (1.0 - SKIRT_LEGS), "ADD")
        for side, share in (("_l", left), ("_r", 1.0 - left)):
            groups["thigh" + side].add([v.index], legs * SKIRT_LEGS * share * (1.0 - calf), "ADD")
            groups["calf" + side].add([v.index], legs * SKIRT_LEGS * share * calf, "ADD")


def _ease(start: float, end: float, value: float) -> float:
    t = max(0.0, min(1.0, (value - start) / (end - start)))
    return t * t * (3.0 - 2.0 * t)


def _resample(path: list, count: int) -> list:
    """`count` points evenly spaced along the polyline `path`."""
    lengths = [0.0]
    for a, b in zip(path, path[1:]):
        lengths.append(lengths[-1] + (b - a).length)
    total = lengths[-1]
    out = []
    for i in range(count):
        d = total * i / (count - 1)
        for k in range(len(path) - 1):
            if lengths[k] <= d <= lengths[k + 1] or k == len(path) - 2:
                span = lengths[k + 1] - lengths[k]
                t = 0.0 if span == 0.0 else min(1.0, (d - lengths[k]) / span)
                out.append(path[k].lerp(path[k + 1], t))
                break
    return out


def loosen(obj, off: float) -> None:
    """Moves the cloth away from the body's axis by `off` metres."""
    for v in obj.data.vertices:
        away = Vector((v.co.x, v.co.y - 0.01, 0.0))
        # Less at the front, where the knot would stand off the chest.
        v.co += away.normalized() * (off * 0.65 if v.co.y < -0.1 else off)


def solid(obj):
    solid = obj.modifiers.new("Solidify", "SOLIDIFY")
    solid.thickness = THICKNESS
    solid.offset = 1.0
    garment_common.apply_modifier(obj, solid.name)
    return obj
