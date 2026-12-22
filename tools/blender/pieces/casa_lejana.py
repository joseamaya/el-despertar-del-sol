"""F13 task 4: the ichu house seen from afar, for the ones Cusi cannot walk to (KitBuildings
.far_house, F10): the same outline, with thick thatch that overhangs and a rolled ridge, in
about a hundred triangles. Variants l0, l1, l2, whose thatch differs in tone and wear.
"""

import bmesh
from mathutils import Matrix, Vector

import house
import kit_common

SEED = 251
THATCHES = ["ichu", "ichu|earth|0.15", "ichu|earth|0.3"]
# Past stone_dark on the way from stone_light: the shade inside the door.
DOORWAY = "stone_light|stone_dark|1.9"
# How much further the near house's thatch hangs, from its thickness and its tufts.
HEM = 0.3
STONE, ADOBE, DARK, ICHU = range(4)


def build() -> None:
    h = house.NORMAL
    hx, hy = h.width * 0.5, h.depth * 0.5
    ridge = h.wall_top + house.RISE
    slope = house.RISE / hy
    for v, thatch in enumerate(THATCHES):
        rand = kit_common.rng(SEED + v)
        bm = bmesh.new()
        foot = house.FOOTING
        _sides(bm, hx + 0.03, hy + 0.03, 0.0, foot, STONE)
        _sides(bm, hx, hy, foot, h.wall_top, ADOBE)
        for side in (-1.0, 1.0):
            tri = [Vector((side * hx, -side * hy, h.wall_top)), Vector((side * hx, side * hy, h.wall_top)), Vector((side * hx, 0.0, ridge))]
            _face(bm, tri, ADOBE)
        d, top = house.DOOR[0] * 0.5, house.DOOR[1]
        y = -hy - 0.05
        _face(bm, [Vector((-d, y, 0.0)), Vector((d, y, 0.0)), Vector((d, y, top)), Vector((-d, y, top))], DARK)
        _thatch(bm, rand, hx + house.OVERHANG, hy + house.OVERHANG + HEM, ridge, slope)
        kit_common.new_object("l%d" % v, bm, ["stone_light|stone_dark|0.5", "adobe", DOORWAY, thatch])


def _face(bm, pts: list, material: int) -> None:
    f = bm.faces.new([bm.verts.new(p) for p in pts])
    f.material_index = material


def _sides(bm, x: float, y: float, z0: float, z1: float, material: int) -> None:
    """Four walls, no top or bottom: neither is ever seen."""
    ring = [(-x, -y), (x, -y), (x, y), (-x, y)]
    for i in range(4):
        a, b = ring[i], ring[(i + 1) % 4]
        _face(bm, [Vector((*a, z0)), Vector((*b, z0)), Vector((*b, z1)), Vector((*a, z1))], material)


def _thatch(bm, rand, x: float, span: float, ridge: float, slope: float) -> None:
    """Two thick slopes with an uneven hem, closed below so the eaves cast, and the roll."""
    start = set(bm.faces)
    cuts = 4
    lift = house.THATCH + 0.1
    for side in (-1.0, 1.0):
        before = set(bm.faces)
        rows = []
        for i in range(cuts + 1):
            px = -x + 2.0 * x * i / cuts
            low = ridge - slope * span + rand.uniform(-0.08, 0.04)
            rows.append([
                Vector((px, 0.0, ridge + lift * 1.3)), Vector((px, side * span, low + lift * 1.3)),
                Vector((px, side * (span - 0.1), low)), Vector((px, 0.0, ridge)),
            ])
        for a, b in zip(rows, rows[1:]):
            for k in range(3):
                _face(bm, [a[k], a[k + 1], b[k + 1], b[k]], ICHU)
        for end in (rows[0], rows[-1]):
            _face(bm, end, ICHU)
        # The faces share no vertices: turn each away from the middle of the slope.
        middle = sum((p for row in rows for p in row), Vector()) / (len(rows) * 4)
        for f in set(bm.faces) - before:
            f.normal_update()
            if f.normal.dot(f.calc_center_median() - middle) < 0.0:
                f.normal_flip()
    matrix = Matrix.Translation(Vector((0.0, 0.0, ridge + lift * 1.3))) @ Matrix.Rotation(1.5707963, 4, "Y")
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=6, radius1=0.2, radius2=0.2, depth=2.0 * x + 0.1, matrix=matrix)
    for f in set(bm.faces) - start:
        f.material_index = ICHU
