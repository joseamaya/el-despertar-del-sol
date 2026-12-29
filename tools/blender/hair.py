"""Plaits, and the sheet over the skull that hats are made from (F15); the hair itself is in
tufts.py. The texture (hair.png) hangs from the crown to the edge. In the rest pose; the
face looks to -Y.
"""

import math

import numpy as np
from mathutils import Vector

import drape

# The part of the texture with locks; the brows are beside it.
LOCKS = 0.75
COLUMNS = 44


def cap(tree, eye_z: float, edge: list, thick: float, rows: int = 13, layers: int = 2) -> "drape.Cloth":
    """Hair combed down from the crown all round, fitted over the skull."""
    centre = Vector((0.0, 0.018, eye_z + 0.012))
    points, faces, uvs = [], [], []
    for layer in range(layers):
        start = len(points)
        off = thick * (0.45 + 0.55 * layer / max(layers - 1, 1))
        for c in range(COLUMNS + 1):
            a = 2.0 * math.pi * c / COLUMNS
            front = abs((a + math.pi) % (2.0 * math.pi) - math.pi)
            low = eye_z + float(np.interp(front, *zip(*edge))) - (0.006 if layer == 0 else 0.0)
            out = Vector((math.sin(a), -math.cos(a), 0.0))
            line = _comb(tree, centre, out, low, off, rows)
            for r, p in enumerate(line):
                points.append(p)
                shift = 0.37 * layer
                uvs.append((((c / COLUMNS) * 2.0 + shift) * LOCKS, 0.02 + 0.93 * r / rows))
        for c in range(COLUMNS):
            for r in range(rows):
                i = start + c * (rows + 1) + r
                quad = [i, i + 1, i + rows + 2, i + rows + 1]
                faces.append(quad if r else quad[1:])
    return _hair(points, faces, uvs)


def _comb(tree, centre: Vector, out: Vector, low: float, off: float, rows: int) -> list:
    """One lock from the crown: over the skull, then straight down from its widest."""
    wide = drape.ray(tree, centre, out, 0.09)
    line = []
    turns = 24
    for k in range(turns + 1):
        angle = math.pi * 0.5 * k / turns
        d = (Vector((0.0, 0.0, 1.0)) * math.cos(angle) + out * math.sin(angle)).normalized()
        line.append(centre + d * (drape.ray(tree, centre, d, 0.1) + off))
    z = centre.z
    while z > low - 0.02:
        z -= 0.01
        axis = Vector((0.0, centre.y, z))
        own = drape.ray(tree, axis, out, 0.0)
        # Over the ears, never following the neck in; nor out over the shoulders.
        r = max(min(own, wide * 1.12), wide * 0.95)
        line.append(axis + out * (r + off))
    cut = [p for p in line if p.z >= low]
    if len(cut) < 2:
        cut = line[:2]
    return drape.resample(cut, rows + 1)


def braid(path: list, facing: list, radius: float, turn: float) -> "drape.Cloth":
    """A thin plait along `path`, lying flat against what it `facing`s away from: three strands
    that cross in turn, closing at the end."""
    count, sides, crossings = 17, 3, 3.0
    line = drape.resample([Vector(p) for p in path], count)
    points, faces, uvs, normals = [], [], [], []
    for k in range(3):
        start = len(points)
        for r, p in enumerate(line):
            t = r / (count - 1)
            down = (line[min(r + 1, count - 1)] - line[max(r - 1, 0)]).normalized()
            out = facing[min(int(t * len(facing)), len(facing) - 1)]
            out = (out - down * out.dot(down)).normalized()
            across = down.cross(out)
            a = 2.0 * math.pi * (t * crossings + k / 3.0) + turn
            size = radius * (1.0 - 0.3 * t) * (1.0 if t < 0.9 else 1.0 - 6.0 * (t - 0.9))
            # It comes out of the rest of the hair little by little.
            size *= min(1.0, 0.35 + t * 5.0)
            at = p + across * (math.sin(a) * size * 0.72) + out * (math.sin(2.0 * a) * size * 0.4)
            for s in range(sides):
                b = 2.0 * math.pi * (s + 0.5) / sides
                n = across * math.cos(b) + out * math.sin(b)
                points.append(at + across * (math.cos(b) * size * 0.72) + out * (math.sin(b) * size * 0.6))
                normals.append(tuple(n))
                uvs.append(((s * 0.05 + k * 0.23 + turn) % 1.0 * LOCKS, 0.05 + 0.8 * t))
        for r in range(count - 1):
            for s in range(sides):
                n = (s + 1) % sides
                a, b = start + r * sides, start + (r + 1) * sides
                faces.append([a + s, a + n, b + n, b + s])
    cloth = _hair(points, faces, uvs)
    cloth.normals = np.array(normals)
    # Not a sheet: no strand of it parts with the wear (person_hair.gdshader).
    cloth.kind = 0.5
    return cloth


def _hair(points: list, faces: list, uvs: list) -> "drape.Cloth":
    out = drape.Cloth([tuple(p) for p in points], faces, [0] * len(faces), [(u, 1.0 - v) for u, v in uvs])
    out.names = ["hair"]
    return out
