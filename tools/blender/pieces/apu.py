"""The apus on the horizon (LowPolyTerrain.mountain), cut by the rain (F12 task 6, F15).

Variants a0, a1, a2, normalised like mountain(): radius 1 round the origin, base on z = 0,
summit at z = 1. BackdropBuilder scales them to each apu (about 1-2 km wide), turns them and
bakes the sun into their colours, so they only need shape. Each one is a massif: a crest with
several summits, roughened and then worn by the drops of tools/textures/erosion.py until its
ridges and ravines are those of a mountain.
"""

import os
import sys

import bmesh
import numpy as np
from mathutils import Vector

import kit_common

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "textures"))
import erosion  # noqa: E402

SEED = 41
# Points the rain runs over, and those kept for the mesh, across the 2 m of the piece.
FINE = 225
COARSE = 57
MATERIALS = ["mountain"]
# Summits of each variant: (along the crest, across it, height, reach of its slopes).
MASSIFS = [
    [(0.0, 0.0, 1.0, 0.95), (0.34, 0.06, 0.74, 0.62), (-0.3, -0.08, 0.62, 0.66), (0.6, 0.0, 0.42, 0.4)],
    [(0.0, 0.0, 1.0, 0.8), (-0.24, 0.05, 0.9, 0.74), (-0.52, -0.04, 0.6, 0.48), (0.4, 0.1, 0.5, 0.6)],
    [(0.0, 0.0, 1.0, 1.0), (0.26, -0.1, 0.8, 0.72), (0.52, 0.02, 0.66, 0.48), (-0.42, 0.08, 0.46, 0.56)],
]


def _massif(summits: list, rng) -> np.ndarray:
    line = np.linspace(-1.0, 1.0, FINE)
    x, y = np.meshgrid(line, line)
    size = 256
    cut = np.s_[:FINE, :FINE]
    # The slopes bend and the crest wanders: nothing comes down in a straight line.
    wx = erosion.fractal(rng, size, 3.2, 1, 12)[cut] * 0.07
    wy = erosion.fractal(rng, size, 3.2, 1, 12)[cut] * 0.07
    ridges = 1.0 - np.abs(erosion.fractal(rng, size, 2.6, 2, 40)[cut]).clip(0, 2)
    h = np.zeros_like(x)
    for sx, sy, top, reach in summits:
        d = np.hypot(x + wx - sx, y + wy - sy) / reach
        h = np.maximum(h, top * np.clip(1.0 - d, 0.0, None) ** 1.15)
    h = h + ridges * 0.07 * np.sqrt(h.clip(0, 1))
    edge = np.clip((1.0 - np.hypot(x, y)) / 0.3, 0.0, 1.0)
    h *= edge * edge * (3 - 2 * edge)
    cells = FINE / 2.0 * 0.62  # heights as steep as the apus are drawn, for the drops
    h = erosion.rain(h * cells, rng, 60, 2600, 60, wrap=False) / cells
    return h * (edge > 0)


def build() -> None:
    step = (FINE - 1) // (COARSE - 1)
    for v, summits in enumerate(MASSIFS):
        h = _massif(summits, np.random.default_rng(SEED + v * 19))
        # Each point kept is the mean of those round it: single spikes are left out.
        pad = np.pad(h, step // 2)
        near = [pad[j : j + FINE, i : i + FINE] for j in range(step + 1) for i in range(step + 1)]
        h = np.clip((np.mean(near, axis=0) * 0.7 + h * 0.3)[::step, ::step], 0.0, None)
        top = np.unravel_index(h.argmax(), h.shape)
        h /= h[top]
        line = np.linspace(-1.0, 1.0, COARSE)
        bm = bmesh.new()
        grid = {}
        for j in range(COARSE):
            for i in range(COARSE):
                if np.hypot(line[i], line[j]) <= 1.0:
                    grid[i, j] = bm.verts.new(Vector((line[i], line[j], h[j, i])))
        for (i, j), a in grid.items():
            if any(k not in grid for k in ((i - 1, j), (i + 1, j), (i, j - 1), (i, j + 1))):
                a.co.z = 0.0  # the rim lies on the ground
        for (i, j), a in grid.items():
            b, c, d = (grid.get(k) for k in ((i + 1, j), (i + 1, j + 1), (i, j + 1)))
            if not (b and c and d):
                continue
            # Split along the ridge or the ravine, not across it.
            tris = ((a, b, c), (a, c, d)) if abs(a.co.z - c.co.z) < abs(b.co.z - d.co.z) else ((a, b, d), (b, c, d))
            for tri in tris:
                bm.faces.new(tri).smooth = True
        kit_common.new_object("a%d" % v, bm, MATERIALS)
