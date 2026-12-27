"""F15, the sample of the gorge: weathered boulders and crags for wild ground.

s0, s1: small stones; b0, b1, b2: boulders; all of radius 1, their base about z = -0.4, so
they sit half buried. c0, c1, c2: crags about 1 m high, stepped by their tilted beds.

A boulder is a sphere cut by a few planes with their edges worn off: broad faces as granite
splits, but round where the rocks of F12 (rocas.py) had knife edges.
"""

import math

import bmesh
import numpy as np
from mathutils import Vector, noise

import kit_common

SEED = 1511
# One tone each: a change of colour between faces would draw facets. The relief is the shader's.
MATERIALS = ["stone_light|stone_dark|0.4"]
CRAG = ["stone_dark|stone_light|0.45"]
# How worn the edges are: low, a pebble; high, a fresh break.
WEAR = 9.0


def _planes(rand, count: int, low: float) -> list:
    out = []
    for i in range(count):
        z = 1.0 - 2.0 * (i + 0.5) / count
        a = i * 2.39996 + rand.uniform(-0.6, 0.6)
        r = math.sqrt(1.0 - z * z)
        n = Vector((r * math.cos(a), r * math.sin(a), z + rand.uniform(-0.25, 0.25))).normalized()
        out.append((n, rand.uniform(low, 1.0)))
    return out


def boulder(bm, rand, at: Vector, size: Vector, planes: list, detail: int, rough: float, wear: float = WEAR) -> list:
    """A stone of half-extents `size` at `at`, cut by `planes` (normal, distance)."""
    new = bmesh.ops.create_icosphere(bm, subdivisions=detail, radius=1.0)["verts"]
    offset = Vector((rand.uniform(0, 50), rand.uniform(0, 50), rand.uniform(0, 50)))
    for v in new:
        d = v.co.normalized()
        # The nearest plane that way, smoothly: a p-norm rounds the edges between them.
        k = sum(max(0.0, d.dot(n)) ** wear / dist**wear for n, dist in planes)
        r = min(1.35, k ** (-1.0 / wear)) if k > 0.0 else 1.35
        r *= 1.0 + rough * noise.noise(d * 2.3 + offset)
        p = Vector((d.x * r * size.x, d.y * r * size.y, d.z * r * size.z))
        v.co = p + at
    for f in {f for v in new for f in v.link_faces}:
        f.smooth = True
        f.material_index = 0
    return new


def _outcrop(bm, rand) -> None:
    """One broken mass of rock, its sides stepped by the tilted beds it is made of, with two
    smaller ones leaning on it."""
    dip = Vector((rand.uniform(0.25, 0.5) * rand.choice([-1, 1]), rand.uniform(-0.2, 0.2), 1.0)).normalized()
    masses = [((0.0, 0.0), (0.62, 0.44, 0.62), 4), ((0.5, 0.08), (0.36, 0.34, 0.4), 2), ((-0.46, -0.12), (0.32, 0.36, 0.28), 2)]
    for (x, y), size, detail in masses:
        planes = [(Vector((dip.x * 0.8, dip.y, 1.0)).normalized(), rand.uniform(0.75, 0.9))]
        for a in range(7):
            t = a * math.tau / 7 + rand.uniform(-0.35, 0.35)
            planes.append((Vector((math.cos(t), math.sin(t), rand.uniform(-0.05, 0.5))).normalized(), rand.uniform(0.68, 1.0)))
        new = boulder(bm, rand, Vector((x, y, size[2] * 0.42)), Vector(size), planes, detail, 0.12, 26.0)
        offset = Vector((rand.uniform(0, 50), 0, 0))
        for v in new:
            # Each bed juts out over the softer one below it.
            t = v.co.dot(dip) / 0.17 + noise.noise(v.co * 2.0 + offset) * 0.6
            k = t - math.floor(t)
            pull = 0.13 * (1.0 - min(1.0, k / 0.75)) if k < 0.75 else 0.13 * (k - 0.75) / 0.25
            v.co.x += (x - v.co.x) * pull
            v.co.y += (y - v.co.y) * pull


def build() -> None:
    for i, (name, count, detail, tall) in enumerate(
        [("s0", 8, 1, 0.7), ("s1", 9, 1, 0.8), ("b0", 10, 3, 0.78), ("b1", 9, 3, 0.95), ("b2", 12, 3, 0.66)]
    ):
        rand = kit_common.rng(SEED + i * 17)
        bm = bmesh.new()
        size = Vector((1.0, rand.uniform(0.72, 0.92), tall))
        boulder(bm, rand, Vector((0, 0, tall * 0.55)), size, _planes(rand, count, 0.66), detail, 0.07)
        kit_common.new_object(name, bm, MATERIALS)
    for i in range(3):
        rand = kit_common.rng(SEED + 400 + i * 29)
        bm = bmesh.new()
        _outcrop(bm, rand)
        kit_common.new_object("c%d" % i, bm, CRAG)
