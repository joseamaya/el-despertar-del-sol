"""Shapes shared by the weapons (F13 task 10): turned hafts, cord bindings and discs.

A weapon lies along +X, as the hand socket holds it in the game: X is the distance from the
hand's grip. Godot's Y is Blender's Z and Godot's Z is Blender's -Y. Materials are keys of the
weapon's WeaponLook (.tres), which holds the colours. What each weapon is made of comes from
docs/fases/F13-canon-armas.md; sizes keep the game's reach, so no hitbox moves.
"""

import math
import os

import bmesh
from mathutils import Vector, noise

import kit_common

OUT_DIR = os.path.join("assets", "equipment")


def turned(bm, rows: list, sides: int, wobble: float = 0.0, seed: int = 1, squash: float = 1.0) -> None:
    """A closed shape turned round X. `rows` are (x, radius, material of the stretch that
    starts there); a radius of 0 closes to a point. `wobble` nudges each vertex, as hand work."""
    rand = kit_common.rng(seed)
    rings = []
    for x, radius, _m in rows:
        if radius <= 0.0:
            rings.append([bm.verts.new((x, 0.0, 0.0))])
            continue
        ring = []
        for i in range(sides):
            a = 2.0 * math.pi * (i + 0.5) / sides
            r = radius * (1.0 + rand.uniform(-wobble, wobble))
            ring.append(bm.verts.new((x, math.cos(a) * r, math.sin(a) * r * squash)))
        rings.append(ring)
    faces = []
    for k in range(len(rings) - 1):
        a, b = rings[k], rings[k + 1]
        for i in range(sides):
            j = (i + 1) % sides
            if len(a) == 1 and len(b) == 1:
                break
            if len(a) == 1:
                f = bm.faces.new([a[0], b[i], b[j]])
            elif len(b) == 1:
                f = bm.faces.new([a[i], b[0], a[j]])
            else:
                f = bm.faces.new([a[i], b[i], b[j], a[j]])
            f.material_index = rows[k][2]
            faces.append(f)
    for ring, row in ((rings[0], rows[0]), (rings[-1], rows[-2])):
        if len(ring) > 1:
            f = bm.faces.new(ring)
            f.material_index = row[2]
            faces.append(f)
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def binding(bm, x0: float, x1: float, radius: float, turns: int, material: int, sides: int = 8) -> None:
    """Cord wound side by side round a haft of `radius`, from x0 to x1."""
    step = (x1 - x0) / turns
    for t in range(turns):
        x = x0 + step * t
        turned(bm, [(x, radius, material), (x + step * 0.5, radius + step * 0.45, material), (x + step, radius, material)], sides)


def ring(bm, x: float, inner: float, outer: float, half: float, material: int, sides: int, wobble: float, seed: int) -> None:
    """A stone bored through its middle, round and a little flat, its hole along X."""
    turned(
        bm,
        [
            (x - half, inner, material),
            (x - half * 0.92, outer * 0.62, material),
            (x - half * 0.5, outer * 0.92, material),
            (x, outer, material),
            (x + half * 0.5, outer * 0.92, material),
            (x + half * 0.92, outer * 0.62, material),
            (x + half, inner, material),
        ],
        sides, wobble, seed,
    )


def lathe(bm, rows: list, sides: int, lumps: float = 0.0, grain: float = 20.0, seed: int = 1, sway: float = 0.0) -> None:
    """Like `turned`, for things seen close: its unevenness is one soft surface, `lumps` deep
    and `grain` to the metre, and the axis may `sway`, as a branch does."""
    offset = Vector((seed * 7.3, seed * 3.1, seed * 1.7))
    before = set(bm.verts)
    turned(bm, rows, sides)
    for v in set(bm.verts) - before:
        lump = noise.noise(v.co * grain + offset) + 0.5 * noise.noise(v.co * grain * 2.3 + offset)
        out = Vector((0.0, v.co.y, v.co.z))
        v.co += out * lump * lumps
        v.co.y += sway * math.sin(v.co.x * 7.0 + seed)
        v.co.z += sway * math.sin(v.co.x * 5.0 + seed * 2.0)


def cord(bm, x0: float, x1: float, radius: float, turns: int, material: int, sides: int) -> None:
    """A round cord wound tight on a haft of `radius`: `binding`, for things seen close."""
    half = (x1 - x0) / turns * 0.5
    rows = [(x0, radius - 0.004, material)]
    for t in range(turns):
        x = x0 + half * (2 * t + 1)
        rows += [(x + half * math.sin(a), radius + half * 1.5 * math.cos(a), material) for a in (-1.1, 0.0, 1.1)]
    rows.append((x1, radius - 0.004, material))
    turned(bm, rows, sides)


def star(bm, x: float, points: int, root: float, tip: float, half: float, neck: float, material: int, edge: int, seed: int) -> None:
    """A cast star in the plane across X, round a socket of radius `neck`: every point a
    blunted pyramid that falls from the middle to a thin rim, uneven as a casting is. The
    `edge` material is the rim, where it is ground and wears bright."""
    rand = kit_common.rng(seed)
    rim = []
    for p in range(points):
        a0 = 2.0 * math.pi * p / points + rand.uniform(-0.015, 0.015)
        reach = tip * rand.uniform(0.975, 1.0)
        # From one valley to the next: two vertices at the tip, so that the ridge is worn.
        for across, out in ((-1.0, 0.0), (-0.72, 0.13), (-0.4, 0.42), (-0.16, 0.76), (-0.035, 0.995), (0.035, 0.995), (0.16, 0.76), (0.4, 0.42), (0.72, 0.13)):
            rim.append((a0 + across * math.pi / points, root + (reach - root) * out))
    # Share of the way from the socket to the rim, and of the thickness left there.
    profile = ((0.0, 1.0), (0.45, 0.66), (0.87, 0.25), (1.0, 0.07))
    n = len(rim)
    faces = []
    edges = []
    for side in (-1.0, 1.0):
        rings = []
        for t, left in profile:
            ring = []
            for a, r in rim:
                d = neck + (r - neck) * t
                ring.append(bm.verts.new((x + side * half * left * rand.uniform(0.97, 1.03), math.sin(a) * d, math.cos(a) * d)))
            rings.append(ring)
        for k in range(len(rings) - 1):
            for i in range(n):
                j = (i + 1) % n
                f = bm.faces.new([rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]])
                f.material_index = edge if k == len(rings) - 2 else material
                faces.append(f)
        edges.append(rings[-1])
    for i in range(n):
        j = (i + 1) % n
        f = bm.faces.new([edges[0][i], edges[0][j], edges[1][j], edges[1][i]])
        f.material_index = edge
        faces.append(f)
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def at(x: float, y: float, z: float) -> Vector:
    """A point given in the game's axes, in Blender's."""
    return Vector((x, -z, y))
