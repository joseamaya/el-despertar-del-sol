"""F12 task 6: the apus on the horizon (LowPolyTerrain.mountain), with ridges and gullies.

Variants a0, a1, a2, normalised like mountain(): radius 1 round the origin, base on z = 0,
summit at z = 1. BackdropBuilder scales them to each apu (about 1-2 km wide) and bakes the
sun into their colours, so they only need shape: a radial grid whose height falls from the
summit with a few ridges running down, and a jagged crest.
"""

import math

from mathutils import Vector

import bmesh

import kit_common

SIDES = 28
RINGS = 10
SEED = 41
MATERIALS = ["mountain", "mountain|stone_dark|0.12"]


def build() -> None:
    for v in range(3):
        rand = kit_common.rng(SEED + v * 19)
        bm = bmesh.new()
        ridges = [(k, rand.uniform(0, math.tau), rand.uniform(0.04, 0.1) * 3.0 / k) for k in (3, 5, 8, 13)]
        lean = Vector((rand.uniform(-0.2, 0.2), rand.uniform(-0.12, 0.12)))
        # A second, lower summit on the shoulder, so the crest is not a lone cone.
        a2 = rand.uniform(0, math.tau)
        second = Vector((math.cos(a2), math.sin(a2))) * rand.uniform(0.3, 0.45)
        second_h = rand.uniform(0.18, 0.3)
        rows = []
        for r in range(RINGS + 1):
            t = r / RINGS  # 0 at the summit, 1 at the foot
            row = []
            for i in range(SIDES):
                a = math.tau * i / SIDES
                ridge = sum(amp * math.sin(k * a + ph) for k, ph, amp in ridges)
                radius = t * (1.0 + ridge * 0.8) * rand.uniform(0.95, 1.05)
                xy = Vector((math.cos(a), math.sin(a))) * radius + lean * (1.0 - t)
                h = (1.0 - t) ** 1.6 + ridge * t * (1.0 - t) * 2.2 + rand.uniform(-0.035, 0.035) * t * (1.0 - t) * 4
                h += second_h * math.exp(-(xy - second).length_squared / 0.03)
                h = 0.0 if r == RINGS else min(max(h, 0.02), 0.97)
                row.append(bm.verts.new(Vector((xy.x, xy.y, h))))
            rows.append(row)
        summit = bm.verts.new(Vector((lean.x, lean.y, 1.0)))
        for i in range(SIDES):
            f = bm.faces.new([summit, rows[1][i], rows[1][(i + 1) % SIDES]])
            f.material_index = rand.random() < 0.3
        for r in range(1, RINGS):
            for i in range(SIDES):
                n = (i + 1) % SIDES
                for tri in ([rows[r][i], rows[r + 1][i], rows[r + 1][n]], [rows[r][i], rows[r + 1][n], rows[r][n]]):
                    f = bm.faces.new(tri)
                    f.material_index = rand.random() < 0.3
        bmesh.ops.delete(bm, geom=rows[0], context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        kit_common.new_object("a%d" % v, bm, MATERIALS)
