"""Hair as sheets of locks (F15), cut as the chroniclers describe each people's: cropped, to
mid-ear, straight all round with a fringe, or long. The texture (hair.png) hangs from the
crown to the edge, where its ends are ragged. In the rest pose; the face looks to -Y.
"""

import math

import numpy as np
from mathutils import Vector

import drape

# The part of the texture with locks; the brows are beside it.
LOCKS = 0.75
COLUMNS = 44

# Height of the edge over the eyes, by the angle from the front (radians): the forehead, the
# temple, the ear and the nape.
CROPPED = [(0.0, 0.078), (0.62, 0.074), (0.95, 0.045), (1.2, 0.0), (1.4, 0.028), (1.95, 0.02), (2.2, -0.05), (3.15, -0.072)]
MID_EAR = [(0.0, 0.078), (0.62, 0.07), (0.95, 0.03), (1.2, -0.02), (1.5, -0.012), (1.95, -0.02), (2.2, -0.075), (3.15, -0.09)]
FRINGE = [(0.0, 0.036), (0.72, 0.033), (0.86, -0.05), (1.0, -0.082), (3.15, -0.095)]
ELDER = [(0.0, 0.036), (0.72, 0.033), (0.86, -0.07), (1.0, -0.115), (3.15, -0.13)]
LONG = [(0.0, 0.056), (0.45, 0.05), (0.72, 0.026), (0.92, -0.06), (1.1, -0.155), (3.15, -0.17)]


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


def falls(paths: list) -> "drape.Cloth":
    """Loose locks: ribbons along paths of ((x, y, z), half width), a little curved across."""
    points, faces, uvs = [], [], []
    for k, (path, facing) in enumerate(paths):
        facing = Vector(facing).normalized()
        line = drape.resample([Vector(p) for p, _w in path], 12)
        widths = np.interp(np.linspace(0, 1, 12), np.linspace(0, 1, len(path)), [w for _p, w in path])
        start = len(points)
        for r, p in enumerate(line):
            down = (line[min(r + 1, 11)] - line[max(r - 1, 0)]).normalized()
            across = down.cross(facing).normalized()
            for c in range(5):
                t = c / 2.0 - 1.0
                points.append(p + across * (t * widths[r]) + facing * (0.012 * (1.0 - t * t)))
                uvs.append((((k * 0.29) % 1.0 + c / 4.0 * max(widths) * 3.0) * LOCKS, 0.05 + 0.9 * r / 11))
        for r in range(11):
            for c in range(4):
                i = start + r * 5 + c
                faces.append([i, i + 1, i + 6, i + 5])
    return _hair(points, faces, uvs)


def braid(path: list, radius: float, turn: float) -> "drape.Cloth":
    """A thin plait: three strands that swell and cross along `path`."""
    count, sides = 22, 6
    line = drape.resample([Vector(p) for p in path], count)
    points, faces, uvs = [], [], []
    for r, p in enumerate(line):
        t = r / (count - 1)
        swell = 0.78 + 0.32 * abs(math.sin(t * math.pi * 7.0 + turn))
        sway = math.sin(t * math.pi * 14.0 + turn) * radius * 0.35
        size = radius * swell * (1.0 - 0.35 * t)
        for s in range(sides):
            a = 2.0 * math.pi * s / sides
            points.append(p + Vector((math.cos(a) * size + sway, math.sin(a) * size, 0.0)))
            uvs.append(((s / sides * 0.12 + t * 0.35 + turn) % 1.0 * LOCKS, 0.05 + 0.8 * t))
    for r in range(count - 1):
        for s in range(sides):
            n = (s + 1) % sides
            faces.append([r * sides + s, r * sides + n, (r + 1) * sides + n, (r + 1) * sides + s])
    return _hair(points, faces, uvs)


def _hair(points: list, faces: list, uvs: list) -> "drape.Cloth":
    out = drape.Cloth([tuple(p) for p in points], faces, [0] * len(faces), [(u, 1.0 - v) for u, v in uvs])
    out.names = ["hair"]
    return out
