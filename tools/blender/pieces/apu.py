"""F12 task 6: the apus on the horizon (LowPolyTerrain.mountain), with ridges and gullies.

Variants a0, a1, a2, normalised like mountain(): radius 1 round the origin, base on z = 0,
summit at z = 1. BackdropBuilder scales them to each apu (about 1-2 km wide), turns them and
bakes the sun into their colours, so they only need shape. Since F15 each one is a massif: a
crest with several summits and passes between them, instead of a lone cone.
"""

import math

from mathutils import Vector

import bmesh

import kit_common

SIDES = 30
RINGS = 10
SEED = 41
MATERIALS = ["mountain", "mountain|stone_dark|0.12"]
# Summits of each variant: (along the crest, across it, height, reach of its slopes).
MASSIFS = [
    [(0.0, 0.0, 1.0, 0.95), (0.34, 0.06, 0.74, 0.62), (-0.3, -0.08, 0.62, 0.66), (0.6, 0.0, 0.42, 0.4)],
    [(0.0, 0.0, 1.0, 0.8), (-0.24, 0.05, 0.9, 0.74), (-0.52, -0.04, 0.6, 0.48), (0.4, 0.1, 0.5, 0.6)],
    [(0.0, 0.0, 1.0, 1.0), (0.26, -0.1, 0.8, 0.72), (0.52, 0.02, 0.66, 0.48), (-0.42, 0.08, 0.46, 0.56)],
]


def height(at: Vector, summits: list, ridges: list) -> float:
    """The highest of the slopes that come down from every summit, cut by gullies."""
    best = 0.0
    for n, (x, y, top, reach) in enumerate(summits):
        off = at - Vector((x, y))
        a = math.atan2(off.y, off.x)
        cut = sum(amp * math.sin(k * a + ph + n) for k, ph, amp in ridges)
        d = off.length / reach * (1.0 - cut)
        best = max(best, top * max(1.0 - d, 0.0) ** 1.25)
    return best


def build() -> None:
    for v, summits in enumerate(MASSIFS):
        rand = kit_common.rng(SEED + v * 19)
        bm = bmesh.new()
        ridges = [(k, rand.uniform(0, math.tau), amp) for k, amp in ((3, 0.1), (5, 0.08), (9, 0.05))]
        rows = []
        for r in range(1, RINGS + 1):
            t = r / RINGS
            row = []
            for i in range(SIDES):
                a = math.tau * (i + rand.uniform(-0.25, 0.25)) / SIDES
                xy = Vector((math.cos(a), math.sin(a))) * t * (1.0 if r == RINGS else rand.uniform(0.96, 1.04))
                h = height(xy, summits, ridges) * (1.0 - t**4) + rand.uniform(-0.02, 0.02) * (1.0 - t)
                row.append(bm.verts.new(Vector((xy.x, xy.y, 0.0 if r == RINGS else min(max(h, 0.0), 0.97)))))
            rows.append(row)
        summit = bm.verts.new(Vector((0.0, 0.0, 1.0)))
        for i in range(SIDES):
            f = bm.faces.new([summit, rows[0][i], rows[0][(i + 1) % SIDES]])
            f.material_index = rand.random() < 0.3
        for near, far in zip(rows, rows[1:]):
            for i in range(SIDES):
                n = (i + 1) % SIDES
                for tri in ([near[i], far[i], far[n]], [near[i], far[n], near[n]]):
                    f = bm.faces.new(tri)
                    f.material_index = rand.random() < 0.3
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        kit_common.new_object("a%d" % v, bm, MATERIALS)
