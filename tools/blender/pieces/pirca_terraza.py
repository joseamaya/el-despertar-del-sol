"""F12 task 6: the retaining wall of a terrace, in 2 m modules that tile along a wall.

Three variants (objects v0, v1, v2) with the same courses, so their joints meet. Each is
2 m long and 1.6 m high (Carmenca's terraces), coping included, and 1 m thick: front face
on Godot's +Z (Blender -Y) at y = -0.5, leaning back 5 cm towards the top as Inca terraces
do, and a coping of flat slabs that juts out a little. Runs along +X from x = 0, base at
z = 0. Only the front is modelled: the back is buried in the terrace. BlenderKit stretches
it to other heights and lengths.
"""

import bmesh
from mathutils import Vector

import kit_common
import stone

LENGTH = 2.0
BODY = 1.48
COPING = 0.12
HALF = 0.5
BATTER = 0.05
COURSES = [0.4, 0.3, 0.26, 0.28, 0.24]
WIDTHS = (0.3, 0.62)
SEED = 61
# Wide stones split in two courses, at most, per module: each costs 16 triangles more.
SPLITS = 3
MATERIALS = stone.TONES + [stone.GAPS]


def build() -> None:
    for v in range(3):
        rand = kit_common.rng(SEED + v * 13)
        bm = bmesh.new()
        splits = [0]

        def front(z: float) -> float:
            return HALF - BATTER * min(z, BODY) / BODY

        def emit(x0, x1, z0, z1, row):
            # Some wide stones are two flat ones, so the courses do not read as rows of bricks.
            if row and x1 - x0 > 0.45 and splits[0] < SPLITS and rand.random() < 0.35:
                splits[0] += 1
                mid = z0 + (z1 - z0) * rand.uniform(0.4, 0.6)
                cut = x0 + (x1 - x0) * rand.uniform(-0.2, 1.2)
                cut = min(max(cut, x0), x1)
                for a, b, lo, hi in ((x0, x1, z0, mid), (x0, cut, mid, z1), (cut, x1, mid, z1)):
                    if b - a > 0.12:
                        stone.wall_stone(bm, rand, a, b, lo, hi, front, rand.choice([0, 1, 2, 3]))
                return
            tone = rand.choice([0, 1, 1, 2, 2, 3]) if row else rand.choice([1, 2, 3])
            stone.wall_stone(bm, rand, x0, x1, z0, z1, front, tone)

        stone.courses(rand, LENGTH, COURSES, WIDTHS, lambda z: z, emit)
        stone.backing(bm, 0.0, LENGTH, 0.0, BODY, -(HALF - BATTER - 0.05), -1.0, len(stone.TONES))
        _coping(bm, rand)
        kit_common.new_object("v%d" % v, bm, MATERIALS)


def _coping(bm, rand) -> None:
    """Flat slabs along the top: their top, front and ends; the rest is under the ground."""
    x = 0.0
    while x < LENGTH - 0.05:
        w = min(rand.uniform(0.5, 0.85), LENGTH - x)
        if LENGTH - (x + w) < 0.2:
            w = LENGTH - x
        jut = rand.uniform(0.03, 0.1)
        lo = Vector((x + 0.02, -(HALF - BATTER) - jut, BODY - rand.uniform(0.0, 0.03)))
        hi = Vector((x + w - 0.02, HALF, BODY + COPING * rand.uniform(0.8, 1.25)))
        _slab(bm, rand, lo, hi, rand.choice([0, 0, 1]))
        x += w


def _slab(bm, rand, lo: Vector, hi: Vector, material: int) -> None:
    j = 0.012

    def p(x, y, z, fixed_y=False):
        return bm.verts.new(Vector((x + rand.uniform(-j, j), y if fixed_y else y + rand.uniform(-j, j), z + rand.uniform(-j, j))))

    # Corners: front-bottom, front-top, back-top (left then right).
    fb = [p(lo.x, lo.y, lo.z), p(hi.x, lo.y, lo.z)]
    ft = [p(lo.x, lo.y, hi.z), p(hi.x, lo.y, hi.z)]
    bt = [p(lo.x, hi.y, hi.z, True), p(hi.x, hi.y, hi.z, True)]
    bb = [p(lo.x, hi.y, lo.z, True), p(hi.x, hi.y, lo.z, True)]
    faces = [
        [fb[0], fb[1], ft[1], ft[0]],  # front
        [ft[0], ft[1], bt[1], bt[0]],  # top
        [fb[0], ft[0], bt[0], bb[0]],  # left end
        [fb[1], bb[1], bt[1], ft[1]],  # right end
    ]
    made = []
    for verts in faces:
        f = bm.faces.new(verts)
        f.material_index = material
        made.append(f)
    centre = (lo + hi) * 0.5
    for f in made:
        if f.normal.dot(f.calc_center_median() - centre) < 0.0:
            f.normal_flip()
