"""What people wear over their clothes (F15): sashes, bags, bundles, shields, pins and ear
spools, laid on the draped garments in the standing pose (drape.py). The shapes are those of
F12-F14 (docs/HISTORICAL_REFERENCES.md), fitted to the cloth instead of to a fixed ring.
Angles: 0 is the left side (+X), 90 the back, 270 the front.
"""

import math

import bmesh
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import drape

AXIS_Y = 0.015
# The most a band moves from where it was laid to clear the folds under it.
MOST_LIFT = 0.03


class Surface:
    """The outside of the garments already on."""

    def __init__(self, person, clothes: list) -> None:
        self.trees = [drape.body_tree(person, trunk=True)]
        self.trees += [BVHTree.FromPolygons([Vector(p) for p in c.points], c.faces) for c in clothes]

    def at(self, angle: float, z: float, off: float) -> Vector:
        origin = Vector((0.0, AXIS_Y, z))
        out = Vector((math.cos(angle), math.sin(angle), 0.0))
        return origin + out * (max(drape.ray(t, origin, out, 0.05) for t in self.trees) + off)


def lift(surface: Surface, part: "drape.Cloth", off: float, stiff: int = 2) -> None:
    """Brings a band out to `off` over everything under it, also between its own points: the
    folds of the cloth came through a band laid only on its corners. Then it is evened out
    and lifted again, for a band pulls straight across the hollows."""
    count = len(part.points)
    laid = part.points.copy()
    near = [set() for _ in range(count)]
    for f in part.faces:
        for i, v in enumerate(f):
            near[v].update((f[i - 1], f[(i + 1) % len(f)]))
    for turn in range(stiff + 1):
        if turn:
            part.points = np.array([p * 0.5 + part.points[list(n)].mean(axis=0) * 0.5 if n else p for p, n in zip(part.points, near)])
        for _ in range(3):
            push = np.zeros((count, 3))
            for f in part.faces:
                corners = part.points[f]
                samples = [(corners[k], [k]) for k in range(len(f))]
                samples += [((corners[k] + corners[(k + 1) % len(f)]) / 2, [k, (k + 1) % len(f)]) for k in range(len(f))]
                samples.append((corners.mean(axis=0), list(range(len(f)))))
                for at, owners in samples:
                    move = _out_of(surface, Vector(at), off)
                    if move is None:
                        continue
                    for k in owners:
                        if move.length > np.linalg.norm(push[f[k]]):
                            push[f[k]] = move
            if not push.any():
                break
            part.points = part.points + push
            # Never far from where it was laid: by the neck the cloth folds back on itself.
            gone = part.points - laid
            far = np.linalg.norm(gone, axis=1, keepdims=True)
            part.points = laid + gone * np.minimum(1.0, MOST_LIFT / np.maximum(far, 1e-9))


def _out_of(surface: Surface, at: Vector, off: float) -> Vector | None:
    """How far `at` has to move to stand `off` outside of all the surfaces."""
    worst = None
    for tree in surface.trees:
        hit, normal, _face, far = tree.find_nearest(at, 0.08)
        if hit is None:
            continue
        # Cloth is a single sheet and may be wound either way: out is away from the body.
        out = Vector((at.x, at.y - AXIS_Y, max(0.0, at.z - 1.4) * 2.0)).normalized()
        if normal.dot(out) < 0.0:
            normal = -normal
        height = (at - hit).dot(normal)
        if height < off and (worst is None or off - height > worst.length):
            worst = normal * (off - height)
    return worst


def named(bm, names: list) -> "drape.Cloth":
    """A bmesh built with material indices as a garment."""
    bm.verts.index_update()
    points = [tuple(v.co) for v in bm.verts]
    faces = [[v.index for v in f.verts] for f in bm.faces]
    kinds = [f.material_index for f in bm.faces]
    out = drape.Cloth(points, faces, kinds, [(p[0] - p[1], p[2]) for p in points])
    out.names = names
    bm.free()
    return out


def _grid(rows: list, closed: bool, kind_of_row, names: list, scale: float = 0.17) -> "drape.Cloth":
    cols = len(rows[0])
    points = [tuple(p) for row in rows for p in row]
    pattern = [(2.0 * math.pi * scale * c / cols, row[c].z) for row in rows for c in range(cols)]
    faces, kinds = [], []
    for r in range(len(rows) - 1):
        for c in range(cols if closed else cols - 1):
            n = (c + 1) % cols
            faces.append([r * cols + c, r * cols + n, (r + 1) * cols + n, (r + 1) * cols + c])
            kinds.append(kind_of_row(r))
    out = drape.Cloth(points, faces, kinds, pattern)
    out.names = names
    return out


def sash(surface: Surface, low: float, high: float, names: list, stripes: int = 1) -> "drape.Cloth":
    """A band wound at the waist, a little proud of the cloth, in `stripes` rows."""
    cols, rows = 40, []
    count = max(3, stripes)
    for r in range(count + 3):
        inner = r in (0, count + 2)
        t = min(max(r - 1, 0), count) / count
        z = low + (high - low) * t
        off = 0.0 if inner else 0.008 + 0.003 * math.sin(math.pi * t)
        ring = [surface.at(2.0 * math.pi * c / cols, z, off) for c in range(cols)]
        # A band pulls straight across the hollows of the folds.
        far = np.array([(Vector((p.x, p.y - AXIS_Y, 0.0))).length for p in ring])
        flat = np.maximum(far, (np.roll(far, 1) + np.roll(far, -1) + np.roll(far, 2) + np.roll(far, -2)) / 4.0)
        ring = [Vector((math.cos(2 * math.pi * c / cols) * flat[c], AXIS_Y + math.sin(2 * math.pi * c / cols) * flat[c], z)) for c in range(cols)]
        rows.append(ring)
    return _grid(rows, True, lambda r: min(max(r - 1, 0), count - 1) % len(names), names)


def lapels(surface: Surface, names: list) -> "drape.Cloth":
    """The two sides of a mantle drawn together over the chest: folds that open from the
    knot down, ending before the arms."""
    cols, count, rows = 26, 13, []
    for r in range(count + 1):
        t = r / count
        row = []
        for c in range(cols + 1):
            u = 2.0 * c / cols - 1.0
            angle = math.radians(270.0 + u * (30.0 + 22.0 * min(1.0, t * 2.0)))
            low = 1.0 + 0.05 * u * u
            top = 1.45 + 0.03 * abs(u)
            fold = (0.5 + 0.5 * math.sin(u * 11.0 + 0.7 * math.copysign(1.0, u))) * 0.014 * (0.3 + t)
            # One side lies over the other.
            fold += 0.006 if u > 0.06 else 0.0
            row.append(surface.at(angle, top + (low - top) * t, 0.008 + fold))
        rows.append(row)
    front = _grid(rows, False, lambda r: 1 if r >= count - 1 else 0, names, 0.09)
    lift(surface, front, 0.005, 0)
    return front


def strap(surface: Surface, name: str) -> "drape.Cloth":
    """A band from the left hip across the chest and the back to the right shoulder."""
    cols, rows = 56, [[], [], []]
    for c in range(cols):
        a = 2.0 * math.pi * c / cols
        z = 0.95 + 0.53 * (0.5 - 0.5 * math.cos(a)) ** 0.9
        for k, dz in enumerate((-0.019, 0.0, 0.019)):
            rows[k].append(surface.at(a, z + dz, 0.007))
    band = _grid(rows, True, lambda _r: 0, [name])
    lift(surface, band, 0.007)
    return band


def bag(surface: Surface, names: list) -> list:
    """A woven bag on the left hip (chuspa) and its strap."""
    rows = []
    for z, half, thick in ((0.95, 0.062, 0.012), (0.9, 0.07, 0.024), (0.86, 0.074, 0.03), (0.81, 0.074, 0.032), (0.76, 0.066, 0.02)):
        x0 = surface.at(0.0, z, 0.004).x
        ring = []
        for i in range(14):
            a = 2.0 * math.pi * i / 14
            ring.append(Vector((x0 + thick + math.cos(a) * thick, math.sin(a) * half, z)))
        rows.append(ring)
    rows.append([Vector((p.x * 0.5 + (x0 + 0.02) * 0.5, p.y * 0.3, 0.752)) for p in rows[-1]])
    return [strap(surface, names[1]), _grid(rows, True, lambda r: r % 2, names, 0.05)]


def bundle(surface: Surface, names: list, knot_z: float) -> tuple:
    """A q'epi: belongings in a mantle on the back, its ends over the shoulders, knotted on
    the chest. Returns (bundle, ties)."""
    back = max(surface.at(math.radians(90.0), z, 0.0).y for z in (1.1, 1.2, 1.3, 1.4))
    rng = np.random.default_rng(4)
    ripple = rng.uniform(0.0, 6.28, 4)
    rows = []
    for r in range(13):
        t = r / 12
        fat = math.sin(math.pi * (0.07 + 0.86 * t)) ** 0.42
        ring = []
        for c in range(26):
            a = 2.0 * math.pi * c / 26
            # Folds that gather towards the top, where it is tied.
            fold = 1.0 + 0.05 * math.sin(a * 5 + ripple[0] + t * 3) + 0.035 * math.sin(a * 9 + ripple[1] - t * 4)
            fold += 0.03 * math.sin(t * 9 + ripple[2] + a * 2)
            wide, deep = (0.2 - 0.05 * t) * fat * fold, (0.125 - 0.035 * t) * fat * fold
            ring.append(Vector((math.cos(a) * wide, back + 0.11 - 0.03 * t + math.sin(a) * deep, 1.0 + 0.44 * t + 0.02 * math.sin(a * 2 + ripple[3]))))
        rows.append(ring)
    pack = _grid(rows, True, lambda r: 1 if r in (3, 8) else 0, names, 0.2)
    ties = []
    for side in (-1.0, 1.0):
        path = [Vector((side * 0.1, back + 0.05, 1.41))]
        for y, x in ((0.13, 0.115), (0.05, 0.12), (-0.03, 0.112), (-0.1, 0.09)):
            tops = [t.ray_cast(Vector((side * x, y, 1.7)), Vector((0, 0, -1)), 0.5)[0] for t in surface.trees]
            path.append(Vector((side * x, y, max([h.z for h in tops if h is not None] or [1.5]) + 0.024)))
        path.append(surface.at(math.radians(270.0 + side * 16.0), 1.4, 0.022))
        path.append(surface.at(math.radians(270.0), knot_z, 0.02))
        line = drape.resample(path, 14)
        cols = []
        for i, p in enumerate(line):
            half = 0.052 * (1.0 - 0.55 * (i / 13) ** 2)
            cols.append([p + Vector((d * half, 0.0, -0.012 * abs(d) ** 1.5)) for d in (-1.0, -0.4, 0.3, 1.0)])
        tie = _grid(cols, False, lambda _r: 0, names)
        lift(surface, tie, 0.008)
        ties.append(tie)
    ties.append(knot(surface.at(math.radians(270.0), knot_z, 0.022), 0.03, names[0]))
    return pack, ties


def knot(at: Vector, radius: float, name: str) -> "drape.Cloth":
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=7, radius=radius)
    for v in bm.verts:
        a = math.atan2(v.co.z, v.co.x)
        k = 1.0 + 0.14 * math.sin(a * 3.0 + v.co.y * 60.0)
        v.co = Vector((v.co.x * k, v.co.y * 0.75, v.co.z * k)) + at
    return named(bm, [name])


def shield(surface: Surface) -> "drape.Cloth":
    """A small round shield on the back: palm rods under a cloth, in a hide rim (Cobo)."""
    y0 = max(surface.at(math.radians(90.0 + d), z, 0.0).y for z in (1.1, 1.24, 1.36) for d in (-25, 0, 25)) + 0.006
    at = Vector((0.0, y0, 1.24))
    bm = bmesh.new()
    sides, radius = 28, 0.19
    rings = []
    for r, y in ((0.0, 0.0), (radius, 0.0), (radius * 1.02, 0.016), (radius, 0.032), (radius * 0.9, 0.036), (radius * 0.45, 0.047), (0.0, 0.05)):
        count = sides if r > 0.0 else 1
        rings.append([bm.verts.new(at + Vector((math.cos(2 * math.pi * i / sides) * r, y, math.sin(2 * math.pi * i / sides) * r))) for i in range(count)])
    for k in range(len(rings) - 1):
        a, b = rings[k], rings[k + 1]
        for i in range(sides):
            j = (i + 1) % sides
            f = bm.faces.new([a[0], b[i], b[j]] if len(a) == 1 else [a[j], a[i], b[0]] if len(b) == 1 else [a[i], b[i], b[j], a[j]])
            f.material_index = 1 if k >= 4 else 0
            x = f.calc_center_median().x
            if k >= 4 and 0.04 < abs(x) < 0.085:
                f.material_index = 2
    return named(bm, ["hide", "shield_cloth", "shield_stripe"])


def tupu(at: Vector) -> "drape.Cloth":
    """A copper pin with a flat round head, upright on the chest."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=18, radius1=0.034, radius2=0.03, depth=0.005,
                          matrix=Matrix.Translation(at + Vector((0.0, -0.01, 0.03))) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=6, radius1=0.0015, radius2=0.004, depth=0.11,
                          matrix=Matrix.Translation(at + Vector((0.0, -0.006, -0.05))))
    return named(bm, ["tupu"])


def ear_spool(tree, at: Vector, side: float) -> "drape.Cloth":
    """A noble's gold ear spool: a disc with a raised rim in the lobe."""
    bm = bmesh.new()
    turn = Matrix.Translation(at) @ Matrix.Rotation(math.pi / 2, 4, "Y")
    for radius, depth in ((0.0165, 0.01), (0.009, 0.015)):
        bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=18, radius1=radius, radius2=radius * 0.92, depth=depth, matrix=turn)
    return named(bm, ["ear_spool"])
