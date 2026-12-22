"""Stones for the scenery kit (F12 task 6): dressed pirca stones and faceted rocks.

Blender axes, Z up; Godot's +Z (the front of a wall, downhill) is Blender's -Y. Each stone
shows only the faces that can be seen: a wall stone is a rounded front sunk at its edges,
on a dark backing that reads as the gaps between stones. Rocks
are convex hulls of a few points, flat planes like split granite.

Colours are palette names (kit_common), and "a|b|t" is palette colour a mixed towards b by
t (KitGlb.color_for), so the stones of one wall are not all the same two tones.
"""

import math

import bmesh
from mathutils import Vector

# Wall stone tones, from light to dark, and the gaps between stones.
TONES = ["stone_light", "stone_light|stone_dark|0.3", "stone_light|stone_dark|0.6", "stone_dark"]
GAPS = "stone_dark|earth|0.25"


def wall_stone(bm, rand, x0: float, x1: float, z0: float, z1: float, front, material: int,
               side: float = -1.0, bulge: float = 0.045, chamfer: tuple = (0.01, 0.07),
               jitter: float = 0.014) -> None:
    """One fieldstone of a wall face, filling x0..x1 and z0..z1 less a gap. `front(z)` is the
    face's distance along `side` (-1: the -Y face, Godot's front; +1: the back). Its outline
    has eight corners, each chamfered at random, sunk 3 cm into the wall; its centre bulges
    out by about `bulge`. Eight smooth triangles: a rounded stone, not a box."""
    gap = 0.008
    a, b = x0 + gap, x1 - gap
    lo, hi = z0 + gap, z1 - gap
    c = [rand.uniform(*chamfer) for _ in range(4)]
    w, h = b - a, hi - lo
    c = [min(ci, w * 0.35, h * 0.35) for ci in c]
    ring2d = [
        (a + c[0], lo), (b - c[1], lo), (b, lo + c[1]), (b, hi - c[2]),
        (b - c[2], hi), (a + c[3], hi), (a, hi - c[3]), (a, lo + c[0]),
    ]
    out = Vector((0.0, side, 0.0))
    ring = []
    for x, z in ring2d:
        x += rand.uniform(-1, 1) * jitter
        z += rand.uniform(-1, 1) * jitter
        ring.append(bm.verts.new(Vector((x, side * (front(z) - 0.03), z))))
    cx = (a + b) * 0.5 + rand.uniform(-0.15, 0.15) * w
    cz = (lo + hi) * 0.5 + rand.uniform(-0.15, 0.15) * h
    centre = bm.verts.new(Vector((cx, side * (front(cz) + bulge * rand.uniform(0.6, 1.2)), cz)))
    for i in range(8):
        f = bm.faces.new([ring[i], ring[(i + 1) % 8], centre])
        f.material_index = material
        f.smooth = True
        f.normal_update()  # a new face has no normal yet
        if f.normal.dot(out) < 0.0:
            f.normal_flip()


def backing(bm, x0: float, x1: float, z0: float, z1: float, y: float, side: float, material: int) -> None:
    """The dark plane behind the stones, seen through the gaps."""
    quad = [Vector((x0, y, z0)), Vector((x1, y, z0)), Vector((x1, y, z1)), Vector((x0, y, z1))]
    if side > 0:
        quad.reverse()
    f = bm.faces.new([bm.verts.new(p) for p in quad])
    f.material_index = material


def courses(rand, length: float, heights: list, widths: tuple, z_of, emit) -> None:
    """Lays stones course by course over `length`, staggering the joints. `emit(x0, x1, z0,
    z1, row)` builds each stone; stones are cut at 0 and `length`, so modules tile."""
    z = 0.0
    for row, h in enumerate(heights):
        joints = [0.0]
        x = rand.uniform(widths[0] * 0.4, widths[1]) if row % 2 else rand.uniform(*widths)
        while x < length:
            joints.append(x)
            x += rand.uniform(*widths)
        # A sliver at the end goes into the last stone.
        if length - joints[-1] < widths[0] * 0.5 and len(joints) > 1:
            joints.pop()
        joints.append(length)
        for a, b in zip(joints, joints[1:]):
            emit(a, b, z_of(z), z_of(z + h), row)
        z += h


def hull_rock(bm, rand, size: Vector, points: int, top_material: int, side_material: int,
              sink: float = 0.05, flat: float = 0.35, at: Vector = Vector((0.0, 0.0, 0.0)),
              shell: float = 0.0) -> None:
    """A rock of split planes: the convex hull of `points` random points in an ellipsoid of
    half-extents `size`, its lower part cut flat and sunk `sink` below its base, at `at`.
    Faces looking up take `top_material`, the rest `side_material`. A `shell` towards 1 pushes
    the points out to the ellipsoid's surface: a rounder stone, fewer spikes."""
    before = set(bm.faces)
    verts = []
    for _ in range(points):
        while True:
            p = Vector((rand.uniform(-1, 1), rand.uniform(-1, 1), rand.uniform(-1, 1)))
            if 0.05 < p.length <= 1.0:
                break
        if shell > 0.0:
            p *= (shell + (1.0 - shell) * p.length) / p.length
        p = Vector((p.x * size.x, p.y * size.y, (p.z * 0.5 + 0.5) * size.z))
        # The lower part flattened onto the ground, as a boulder settles.
        p.z = max(p.z, size.z * flat * rand.uniform(0.0, 0.3)) - sink
        verts.append(bm.verts.new(p + at))
    for v in _base_ring(bm, size, sink, at):
        verts.append(v)
    result = bmesh.ops.convex_hull(bm, input=verts)
    unused = list({g for g in result.get("geom_unused", []) + result.get("geom_interior", []) if isinstance(g, bmesh.types.BMVert)})
    if unused:
        bmesh.ops.delete(bm, geom=unused, context="VERTS")
    new_faces = [f for f in bm.faces if f not in before]
    bmesh.ops.recalc_face_normals(bm, faces=new_faces)
    for f in new_faces:
        f.material_index = top_material if f.normal.z > 0.55 else side_material


def _base_ring(bm, size: Vector, sink: float, at: Vector) -> list:
    """Six points round the foot, so every rock sits on a broad base."""
    out = []
    for i in range(6):
        a = math.tau * i / 6.0 + 0.3
        out.append(bm.verts.new(at + Vector((math.cos(a) * size.x * 0.85, math.sin(a) * size.y * 0.85, -sink))))
    return out
