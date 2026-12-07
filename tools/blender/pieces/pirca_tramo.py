"""Test piece for the pipeline (F12 task 2): a 2 m stretch of pirca, 1 m high, 0.5 m thick.

Rows of irregular stones, each a jittered box, alternating the palette's light and dark
stone. Runs along +X from x = 0, base at z = 0 (y = 0 in Godot), like KitWalls.
"""

import bmesh
from mathutils import Vector

import kit_common

LENGTH = 2.0
HEIGHT = 1.0
THICKNESS = 0.5
SEED = 7
GAP = 0.02
JITTER = 0.025


def build() -> None:
    rand = kit_common.rng(SEED)
    bm = bmesh.new()
    z = 0.0
    row = 0
    while z < HEIGHT - 0.05:
        h = min(rand.uniform(0.18, 0.3), HEIGHT - z)
        x = -rand.uniform(0.0, 0.2) if row % 2 else 0.0
        while x < LENGTH - 0.05:
            w = rand.uniform(0.3, 0.55)
            x0 = max(x, 0.0)
            x1 = min(x + w, LENGTH)
            if x1 - x0 > 0.08:
                _stone(bm, rand, x0, x1, z, z + h, rand.random() < 0.5)
            x += w
        z += h
        row += 1
    kit_common.new_object("pirca_tramo", bm, ["stone_light", "stone_dark"])


def _stone(bm: bmesh.types.BMesh, rand, x0: float, x1: float, z0: float, z1: float, dark: bool) -> None:
    half = THICKNESS * 0.5
    lo = Vector((x0 + GAP, -half, z0 + GAP * 0.5))
    hi = Vector((x1 - GAP, half, z1 - GAP * 0.5))
    corners = []
    for cz in (lo.z, hi.z):
        for cy in (lo.y, hi.y):
            for cx in (lo.x, hi.x):
                jitter = Vector((rand.uniform(-1, 1), rand.uniform(-1, 1), rand.uniform(-1, 1))) * JITTER
                if cz == lo.z:
                    jitter.z = 0.0  # the bottom row sits flat on the ground
                corners.append(bm.verts.new(Vector((cx, cy, cz)) + jitter))
    faces = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    for idx in faces:
        face = bm.faces.new([corners[i] for i in idx])
        face.material_index = 1 if dark else 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[-6:])
