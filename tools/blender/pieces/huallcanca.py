"""F13 task 10: Cusi's round huallcanca: palm rods behind, deer hide over them and round the
rim, and a woven cloth on the face (materials from Cobo, XIV-IX; the round shape and the
pattern are the game's licence, DECISIONS/0015). 50 cm across; the face looks to the game's
+Z and the forearm runs along Y behind it, held by two straps."""

import math

import bmesh

import kit_common
import weapon

OUT_DIR = weapon.OUT_DIR
HIDE, CLOTH, MOTIF, DARK, PALM = range(5)
SIDES = 24
RADIUS = 0.25
# The forearm's axis behind the board, and how thick the arm is (huallcanca_rodela.tres).
ARM_Z = -0.057
ARM_R = 0.056


def build() -> None:
    bm = bmesh.new()
    _board(bm)
    _pattern(bm)
    # The rods show at the back, inside the rim.
    for i in range(9):
        x = (i - 4) * 0.046
        half = math.sqrt(0.212**2 - x * x)
        _box(bm, (x - 0.017, -half, -0.031), (x + 0.017, half, -0.02), PALM)
    for y in (-0.075, 0.07):
        _strap(bm, y)
    kit_common.new_object("Huallcanca", bm, ["hide", "cloth", "motif", "motif_dark", "palm"])


def _board(bm) -> None:
    """The disc: a rolled hide rim, and the cloth face, a little domed."""
    # (radius, height in the game's Z, material of the stretch that starts there)
    rows = [(0.215, -0.024, HIDE), (0.24, -0.03, HIDE), (RADIUS, -0.012, HIDE), (0.243, 0.008, HIDE), (0.222, 0.01, CLOTH), (0.12, 0.016, CLOTH), (0.0, 0.018, CLOTH)]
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


def _pattern(bm) -> None:
    """The four squares the shield already had, now between two woven stripes."""
    side = 0.073
    for i in range(4):
        x = (i - 1.5) * side
        _box(bm, (x - side * 0.45, -side * 0.45, 0.008), (x + side * 0.45, side * 0.45, 0.0205), MOTIF if i % 2 == 0 else DARK)
    for y in (-0.062, 0.062):
        half = math.sqrt(0.212**2 - y * y)
        _box(bm, (-half, y - 0.009, 0.004), (half, y + 0.009, 0.0185), MOTIF)


def _strap(bm, y: float) -> None:
    """Half a loop of hide round the forearm, its ends on the board."""
    pts = [(-ARM_R, -0.024)]
    pts += [(-math.cos(math.pi * i / 6) * ARM_R, ARM_Z - math.sin(math.pi * i / 6) * ARM_R) for i in range(7)]
    pts += [(ARM_R, -0.024)]
    rows = []
    for x, z in pts:
        # The outer face; the inner one lies on the arm and is never seen.
        rows.append([bm.verts.new(weapon.at(x, y + d, z)) for d in (-0.016, 0.016)])
    for k in range(len(rows) - 1):
        f = bm.faces.new([rows[k][0], rows[k][1], rows[k + 1][1], rows[k + 1][0]])
        f.material_index = HIDE
        f.normal_update()
        mid = f.calc_center_median()
        if f.normal.dot(mid - weapon.at(0.0, y, ARM_Z)) < 0.0:
            f.normal_flip()


def _box(bm, lo: tuple, hi: tuple, material: int) -> None:
    a, b = weapon.at(*lo), weapon.at(*hi)
    low, high = a.copy(), b.copy()
    low.y, high.y = min(a.y, b.y), max(a.y, b.y)
    kit_common.add_box(bm, low, high, material)


def _angles() -> list:
    return [2.0 * math.pi * i / SIDES for i in range(SIDES)]
