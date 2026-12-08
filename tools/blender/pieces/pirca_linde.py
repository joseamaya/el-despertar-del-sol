"""F12 task 6: the free-standing boundary wall, in 2 m x 1 m modules faced on both sides.

Body variants v0, v1, v2: 2 m long along +X from x = 0, 1 m high from z = 0, 0.5 m thick
and centred on y = 0, both faces leaning in 3 cm towards the top. They share their
courses, so their joints meet side by side, and BlenderKit stacks them to the wall's height.
Cap variants c0, c1, c2: a row of rounded stones laid along the top, base at z = 0, that
BlenderKit puts on the last course without stretching them.
"""

from mathutils import Vector

import bmesh

import kit_common
import stone

LENGTH = 2.0
HEIGHT = 1.0
HALF = 0.25
BATTER = 0.03
COURSES = [0.3, 0.24, 0.24, 0.22]
WIDTHS = (0.3, 0.58)
SEED = 83
GAP = len(stone.TONES)
MATERIALS = stone.TONES + [stone.GAPS]


def build() -> None:
    for v in range(3):
        rand = kit_common.rng(SEED + v * 17)
        bm = bmesh.new()

        def front(z: float) -> float:
            return HALF - BATTER * z / HEIGHT

        for side in (-1.0, 1.0):

            def emit(x0, x1, z0, z1, row, side=side):
                stone.wall_stone(bm, rand, x0, x1, z0, z1, front, rand.choice([0, 1, 1, 2, 2, 3]), side=side, bulge=0.035)

            stone.courses(rand, LENGTH, COURSES, WIDTHS, lambda z: z, emit)
            stone.backing(bm, 0.0, LENGTH, 0.0, HEIGHT, side * (HALF - BATTER - 0.04), side, GAP)
        _core(bm)
        kit_common.new_object("v%d" % v, bm, MATERIALS)

    for v in range(3):
        rand = kit_common.rng(SEED + 100 + v * 17)
        bm = bmesh.new()
        x = 0.0
        while x < LENGTH - 0.1:
            # The last stone fits inside the module, so walls end where they should.
            r = min(rand.uniform(0.2, 0.3), (LENGTH - x) * 0.5 + 0.03)
            if r < 0.12:
                break
            at = Vector((x + r, rand.uniform(-0.03, 0.03), 0.0))
            size = Vector((r, rand.uniform(0.2, 0.25), rand.uniform(0.15, 0.22)))
            stone.hull_rock(bm, rand, size, 9, rand.choice([0, 1]), rand.choice([1, 2, 3]), sink=0.05, at=at, shell=0.8)
            x += r * 1.6
        kit_common.new_object("c%d" % v, bm, MATERIALS)


def _core(bm) -> None:
    """The dark ends and top of the core, seen at the wall's ends and between cap stones."""
    t = HALF - BATTER - 0.04
    b = HALF - 0.04
    quads = [
        [(0.0, -b, 0.0), (0.0, b, 0.0), (0.0, t, HEIGHT), (0.0, -t, HEIGHT)],
        [(LENGTH, b, 0.0), (LENGTH, -b, 0.0), (LENGTH, -t, HEIGHT), (LENGTH, t, HEIGHT)],
        [(0.0, -t, HEIGHT), (0.0, t, HEIGHT), (LENGTH, t, HEIGHT), (LENGTH, -t, HEIGHT)],
    ]
    for q in quads:
        f = bm.faces.new([bm.verts.new(Vector(p)) for p in q])
        f.material_index = GAP
