"""F13 task 10: Cusi's round huallcanca: palm rods behind, deer hide over them and round the
rim, and a woven cloth on the face (materials from Cobo, XIV-IX; the round shape and the
pattern are the game's licence, DECISIONS/0015). 50 cm across; the face looks to the game's
+Z and the forearm runs along Y behind it, held by two straps."""

import math

import bmesh
from mathutils import Vector

import kit_common
import weapon

OUT_DIR = weapon.OUT_DIR
HIDE, CLOTH, MOTIF, DARK, PALM = range(5)
SIDES = 48
RADIUS = 0.25
# The forearm's axis behind the board, and how thick the arm is (huallcanca_rodela.tres).
ARM_Z = -0.057
ARM_R = 0.056


def build() -> None:
    bm = bmesh.new()
    _board(bm)
    _pattern(bm)
    for i in range(11):
        _rod(bm, (i - 5) * 0.0385, 0.0185)
    for y in (-0.075, 0.07):
        _strap(bm, y)
    kit_common.soften(bm)
    kit_common.new_object("Huallcanca", bm, ["hide", "cloth", "motif", "motif_dark", "palm"])


def _board(bm) -> None:
    """The disc: a rolled hide rim, and the cloth face, a little domed."""
    # (radius, height in the game's Z, material of the stretch that starts there)
    rows = [(0.212, -0.022, HIDE), (0.22, -0.03, HIDE), (0.232, -0.033, HIDE), (0.244, -0.027, HIDE), (RADIUS, -0.012, HIDE), (0.247, 0.002, HIDE), (0.238, 0.011, HIDE), (0.228, 0.0125, HIDE), (0.221, 0.008, HIDE)]
    rows += [(r, _face(r), CLOTH) for r in (0.219, 0.18, 0.135, 0.09, 0.045)] + [(0.0, _face(0.0), CLOTH)]
    rings = [[bm.verts.new(weapon.at(0.0, 0.0, rows[0][1]))]]
    for r, z, _m in rows[:-1]:
        rings.append([bm.verts.new(weapon.at(math.cos(a) * r, math.sin(a) * r, z)) for a in _angles()])
    rings.append([bm.verts.new(weapon.at(0.0, 0.0, rows[-1][1]))])
    materials = [HIDE] + [m for _r, _z, m in rows]
    faces = []
    for k in range(len(rings) - 1):
        a, b = rings[k], rings[k + 1]
        for i in range(SIDES):
            j = (i + 1) % SIDES
            quad = [a[0], b[i], b[j]] if len(a) == 1 else [a[i], b[0], a[j]] if len(b) == 1 else [a[i], b[i], b[j], a[j]]
            f = bm.faces.new(quad)
            f.material_index = materials[k]
            faces.append(f)
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def _face(r: float) -> float:
    """Height of the domed cloth at a radius."""
    return 0.008 + 0.012 * (1.0 - (r / 0.219) ** 2)


def _pattern(bm) -> None:
    """The four squares the shield already had, between two stripes, woven in the cloth."""
    side = 0.073
    for i in range(4):
        x = (i - 1.5) * side
        _woven(bm, x - side * 0.45, x + side * 0.45, -side * 0.45, side * 0.45, 4, MOTIF if i % 2 == 0 else DARK)
    for y in (-0.062, 0.062):
        half = math.sqrt(0.216**2 - (abs(y) + 0.009) ** 2)
        _woven(bm, -half, half, y - 0.009, y + 0.009, 20, MOTIF)


def _woven(bm, x0: float, x1: float, y0: float, y1: float, columns: int, material: int) -> None:
    """A patch of the cloth in another colour, lying on the dome."""
    rows = [[bm.verts.new(weapon.at(x, y, _face(math.hypot(x, y)) + 0.0014)) for y in (y0, (y0 + y1) / 2, y1)]
            for x in (x0 + (x1 - x0) * c / columns for c in range(columns + 1))]
    for a, b in zip(rows, rows[1:]):
        for k in range(2):
            f = bm.faces.new([a[k], b[k], b[k + 1], a[k + 1]])
            f.material_index = material
            f.normal_update()
            if f.normal.y > 0.0:
                f.normal_flip()


def _rod(bm, x: float, half: float) -> None:
    """A split palm rod across the back, its round side out; its ends go under the rim."""
    long = math.sqrt(0.222**2 - x * x)
    arc = [math.pi * k / 5 for k in range(6)]
    ends = [[bm.verts.new(weapon.at(x - math.cos(a) * half, y, -0.0195 - math.sin(a) * 0.0125)) for a in arc] for y in (-long, 0.0, long)]
    for a, b in zip(ends, ends[1:]):
        for k in range(5):
            f = bm.faces.new([a[k], a[k + 1], b[k + 1], b[k]])
            f.material_index = PALM
            f.normal_update()
            if f.normal.dot(f.calc_center_median() - weapon.at(x, 0.0, -0.0195) - Vector((0, 0, f.calc_center_median().z))) < 0.0:
                f.normal_flip()


def _strap(bm, y: float) -> None:
    """Half a loop of thick hide round the forearm, its ends on the board."""
    pts = [(1.0, -0.024)] + [(math.cos(math.pi * i / 12), ARM_Z - math.sin(math.pi * i / 12) * ARM_R) for i in range(13)] + [(-1.0, -0.024)]
    rows = []
    for k, (x, z) in enumerate(pts):
        # Across the strap: the outer face with its edges rounded over, and back inside.
        out = Vector((x, -(z - ARM_Z) / ARM_R if 0 < k < 14 else 0.0, 0.0)).normalized()
        mid = weapon.at(x * ARM_R, y, z)
        rows.append([bm.verts.new(mid + out * h + Vector((0, 0, d))) for d, h in ((-0.017, 0.0), (-0.015, 0.0035), (0.0, 0.0045), (0.015, 0.0035), (0.017, 0.0), (0.0, 0.0002))])
    faces = []
    for a, b in zip(rows, rows[1:]):
        for k in range(6):
            j = (k + 1) % 6
            f = bm.faces.new([a[k], a[j], b[j], b[k]])
            f.material_index = HIDE
            faces.append(f)
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def _angles() -> list:
    return [2.0 * math.pi * i / SIDES for i in range(SIDES)]
