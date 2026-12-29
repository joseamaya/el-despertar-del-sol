"""Hair in tufts (docs/DECISIONS/0030): small cards of strands rooted all over the scalp, over
a dark coat that follows the skull, instead of one smooth sheet. Cut as the chroniclers
describe each people's: cropped, or combed down from the band to mid-ear, straight all round
with a fringe, or long. In the rest pose; the face looks to -Y.
"""

import math

import numpy as np
from mathutils import Vector

import drape
import hair

# The cells of tufts.png, one under the other: two short tufts and a lock.
SHORT = (0, 1)
LOCK = 2
CELLS = 3
# What the shader is told of each part, in the blue of its vertices (0: a sheet of locks).
COAT, CARD = 0.5, 1.0
# Heights of the hairline over the eyes by the angle from the front (radians): the forehead,
# the temple, the ear and the nape.
CROPPED = [(0.0, 0.074), (0.5, 0.07), (0.78, 0.05), (0.98, 0.03), (1.12, 0.004), (1.28, 0.012), (1.45, 0.03), (1.8, 0.022), (2.05, -0.02), (2.3, -0.05), (3.15, -0.062)]
HAIRLINE = [(0.0, 0.074), (0.5, 0.07), (0.78, 0.045), (0.98, 0.02), (1.12, 0.0), (1.28, 0.012), (1.45, 0.03), (1.8, 0.022), (2.05, -0.02), (2.3, -0.055), (3.15, -0.07)]
# How far down the combed locks fall.
MID_EAR = [(0.0, 0.07), (0.8, 0.05), (0.95, 0.0), (1.1, -0.026), (1.95, -0.026), (2.2, -0.07), (3.15, -0.085)]
STRAIGHT = [(0.0, 0.034), (0.72, 0.031), (0.86, -0.05), (1.0, -0.082), (3.15, -0.095)]
ELDER = [(0.0, 0.034), (0.72, 0.031), (0.86, -0.07), (1.0, -0.115), (3.15, -0.13)]
LONG = [(0.0, 0.06), (0.62, 0.05), (0.8, 0.0), (0.92, -0.06), (1.1, -0.155), (3.15, -0.17)]
# Where the hair turns round, high on the back of the head.
WHORL = Vector((0.16, 0.62, 0.8)).normalized()


class Scalp:
    """The skull under the hair, by the direction from its middle."""

    def __init__(self, tree, eye_z: float, line: list) -> None:
        self.tree, self.eye_z, self.line = tree, eye_z, line
        self.centre = Vector((0.0, 0.018, eye_z + 0.012))

    def at(self, d: Vector, off: float = 0.0) -> Vector:
        return self.centre + d * (drape.ray(self.tree, self.centre, d, 0.1) + off)

    def above(self, p: Vector) -> float:
        """How far over the hairline a point lies."""
        front = abs(math.atan2(p.x, -(p.y - self.centre.y)))
        return p.z - self.eye_z - float(np.interp(front, *zip(*self.line)))

    def spread(self, count: int) -> list:
        """Directions scattered evenly over the head."""
        turn = math.pi * (3.0 - math.sqrt(5.0))
        out = []
        for i in range(count):
            z = 1.0 - 1.72 * (i + 0.5) / count
            r = math.sqrt(1.0 - z * z)
            out.append(Vector((math.cos(i * turn) * r, math.sin(i * turn) * r, z)))
        return out

    def comb(self, d: Vector) -> Vector:
        """Which way the hair lies: away from the whorl, and round it close by."""
        away = d - WHORL
        away -= d * away.dot(d)
        near = math.exp(-((d - WHORL).length / 0.35) ** 2)
        round_ = WHORL.cross(d)
        way = away.normalized() * (1.0 - near * 0.7) + round_.normalized() * near
        return way.normalized()


class Cards:
    """Cards of hair being gathered: points, faces, texture and the normals of the head."""

    def __init__(self, scalp: Scalp) -> None:
        self.scalp = scalp
        self.points, self.faces, self.uvs, self.normals = [], [], [], []

    def add(self, path: list, widths: list, cell: int, flip: bool, twist: float = 0.0, facing: Vector | None = None) -> None:
        """A card along `path`, from its root, facing out of the head unless told where."""
        start = len(self.points)
        last = len(path) - 1
        for r, p in enumerate(path):
            out = facing or (p - self.scalp.centre).normalized()
            down = (path[min(r + 1, last)] - path[max(r - 1, 0)]).normalized()
            across = (down.cross(out).normalized() + out * twist).normalized()
            for side in (0, 1):
                self.points.append(p + across * (widths[r] * (side - 0.5)))
                u = 1 - side if flip else side
                self.uvs.append((0.03 + 0.94 * u, (cell + 0.02 + 0.95 * r / last) / CELLS))
                # A little of the card's own turn keeps the tufts apart in the light.
                self.normals.append((out + across * ((side - 0.5) * 0.7) + down * 0.12).normalized())
        for r in range(last):
            i = start + r * 2
            self.faces.append([i, i + 1, i + 3, i + 2])

    def cloth(self) -> "drape.Cloth":
        out = hair._hair(self.points, self.faces, self.uvs)
        out.normals = np.array([tuple(n) for n in self.normals])
        out.kind = CARD
        return out


def coat(scalp: Scalp, off: float, band: float, columns: int = 32, rows: int = 12) -> "drape.Cloth":
    """The dark of the roots: a skin over the skull, down to just inside the hairline. `band`:
    how far out it swells behind the cords round the head."""
    points, faces, uvs = [], [], []
    for c in range(columns + 1):
        a = 2.0 * math.pi * c / columns
        out = Vector((math.sin(a), -math.cos(a), 0.0))
        turn = 0.3
        while turn < 2.6:
            d = Vector((0.0, 0.0, 1.0)) * math.cos(turn) + out * math.sin(turn)
            p = scalp.at(d)
            # On the forehead, down behind the cords.
            if scalp.above(p) < 0.004 and p.z < scalp.eye_z + 0.058:
                break
            turn += 0.02
        for r in range(rows + 1):
            t = turn * r / rows
            d = Vector((0.0, 0.0, 1.0)) * math.cos(t) + out * math.sin(t)
            points.append(scalp.at(d, band if _under_the_band(scalp.at(d), scalp.eye_z) else off))
            # Once round: past LOCKS the texture has other things. Down to its ragged ends but
            # on the forehead, where a band covers the edge.
            end = 0.82 if out.y < -0.65 else 0.93
            uvs.append((c / columns * hair.LOCKS, 0.02 + end * r / rows))
    for c in range(columns):
        for r in range(rows):
            i = c * (rows + 1) + r
            quad = [i, i + 1, i + rows + 2, i + rows + 1]
            faces.append(quad if r else quad[1:])
    cloth = hair._hair(points, faces, uvs)
    cloth.normals = np.array([tuple((p - scalp.centre).normalized()) for p in points])
    cloth.kind = COAT
    return cloth


def _under_the_band(p: Vector, eye_z: float) -> bool:
    return eye_z + 0.056 < p.z + 0.09 * max(p.y, 0.0) < eye_z + 0.09


def cropped(tree, eye_z: float, count: int = 1720) -> list:
    """A finger's breadth of hair all over, lying from the whorl outwards."""
    rng = np.random.default_rng(1438)
    scalp = Scalp(tree, eye_z, CROPPED)
    cards = Cards(scalp)
    for d in scalp.spread(count):
        root = scalp.at(d, 0.001)
        inside = scalp.above(root)
        if inside < 0.0 or _under_the_band(root, eye_z):
            continue
        # Shorter and finer at the hairline.
        size = min(1.0, 0.55 + inside / 0.035)
        way = scalp.comb(d) + d.cross(scalp.comb(d)) * rng.normal(0.0, 0.3)
        lift = rng.uniform(0.26, 0.52)
        length = rng.uniform(0.018, 0.025) * size
        tip = root + (way.normalized() * math.cos(lift) + d * math.sin(lift)) * length
        width = rng.uniform(0.014, 0.021) * size
        cards.add([root, tip], [width, width * 1.1], SHORT[rng.integers(2)], rng.random() < 0.5, rng.normal(0.0, 0.25))
    return [coat(scalp, 0.003, 0.0075), cards.cloth()]


def combed(tree, eye_z: float, thick: float, fall: list, hat: bool = False, band_top: float = 0.09) -> list:
    """Hair combed down over the crown, unless a `hat` hides it, and in loose locks from under
    the band, whose upper edge is `band_top` over the eyes, down to `fall`."""
    # Where the forehead shows, no lock hangs over it; long hair hangs straight.
    bare = 0.86 if fall in (MID_EAR, LONG) else 0.0
    close = 0.9 if fall is MID_EAR else 0.955
    rng = np.random.default_rng(1439)
    scalp = Scalp(tree, eye_z, HAIRLINE)
    cards = Cards(scalp)
    for d in scalp.spread(0 if hat else 560):
        p = scalp.at(d, 0.004)
        if p.z + 0.09 * max(p.y, 0.0) < eye_z + band_top - 0.012:
            continue
        way = scalp.comb(d) + d.cross(scalp.comb(d)) * rng.normal(0.0, 0.3)
        length, rise = rng.uniform(0.04, 0.07), rng.uniform(0.003, 0.011)
        path = [p]
        for r in range(1, 4):
            q = p + way.normalized() * (length * r / 3)
            path.append(scalp.at((q - scalp.centre).normalized(), 0.005 + rise * r / 3))
        if path[-1].z < eye_z + band_top - 0.024:
            # It would come out under the band.
            continue
        width = rng.uniform(0.016, 0.026)
        cards.add(path, [width * 0.8, width, width, width * 0.7], LOCK, rng.random() < 0.5, rng.normal(0.0, 0.3))
    for layer, (locks, off) in enumerate(((44, 0.3), (50, 0.62), (46, 0.95))):
        for k in range(locks):
            a = 2.0 * math.pi * (k + rng.uniform(-0.35, 0.35)) / locks
            front = abs((a + math.pi) % (2.0 * math.pi) - math.pi)
            if bare and front < bare + 0.05 * layer:
                continue
            low = eye_z + float(np.interp(front, *zip(*fall))) + rng.normal(0.0, 0.007) + 0.006 * layer
            drift = rng.normal(0.0, 0.05)
            high = eye_z + band_top - 0.02 - 0.02 * math.cos(math.pi - front)
            path = _hanging(scalp, a, drift, high, low, thick * off, close, 0.1 if hat else 0.45)
            width = rng.uniform(0.018, 0.029)
            cards.add(path, [width, width * 1.1, width, width * 0.9, width * 0.6], LOCK, rng.random() < 0.5, rng.normal(0.0, 0.15))
    return [coat(scalp, 0.005, 0.005 if hat else 0.012), cards.cloth()]


def parted(tree, eye_z: float) -> list:
    """Long hair parted in the middle and combed down to both sides, with nothing to hold it:
    over the temples and the ears in front, and straight down the back. `loose` goes on from
    there."""
    rng = np.random.default_rng(1441)
    scalp = Scalp(tree, eye_z, HAIRLINE)
    cards = Cards(scalp)
    for layer in range(4):
        for k in range(30):
            t = (k + rng.uniform(0.0, 1.0)) / 30
            # Along the parting, from the forehead over the crown to the nape.
            lean = -0.86 + 2.5 * t
            for side in (1.0, -1.0):
                start = Vector((side * rng.uniform(0.0, 0.05), math.sin(lean), math.cos(lean))).normalized()
                round_ = min(1.5, max(0.0, 0.25 + 1.25 * t + rng.normal(0.0, 0.07)))
                end = Vector((side * math.cos(round_), math.sin(round_), -0.42)).normalized()
                path = []
                for r in range(7):
                    d = start.slerp(end, 0.985 * r / 6)
                    path.append(scalp.at(d, 0.004 + 0.0035 * layer + 0.007 * math.sin(math.pi * 0.5 * r / 6)))
                foot = path[-1]
                fall = rng.uniform(0.12, 0.19)
                for r in (1, 2):
                    path.append(foot + Vector((side * 0.006 * r, -0.006 * r * (1.0 - 2.0 * t), -fall * r / 2)))
                width = rng.uniform(0.013, 0.021)
                cards.add(path, [width * f for f in (0.6, 0.9, 1.0, 1.0, 1.0, 1.0, 1.0, 0.9, 0.6)], LOCK, rng.random() < 0.5, rng.normal(0.0, 0.16))
    return [coat(scalp, 0.004, 0.006), cards.cloth()]


def loose(tree, eye_z: float, paths: list, lie) -> "drape.Cloth":
    """Very long hair over the shoulders and the back: several locks along each of `paths`,
    given as (((x, y, z), half width)..., the way it faces). `lie(p, facing, off)` brings a
    point out over the clothes."""
    rng = np.random.default_rng(1440)
    cards = Cards(Scalp(tree, eye_z, HAIRLINE))
    for path, facing in paths:
        facing = Vector(facing).normalized()
        line = drape.resample([Vector(p) for p, _w in path], 8)
        half = np.interp(np.linspace(0, 1, 8), np.linspace(0, 1, len(path)), [w for _p, w in path])
        for k in range(5):
            across = (line[-1] - line[0]).cross(facing).normalized()
            side, sway = (k - 2) / 2 * 0.62 + rng.normal(0.0, 0.08), rng.normal(0.0, 0.006)
            card = [p + across * (half[r] * side + sway * r / 7) + facing * (0.004 + 0.007 * (1.0 - side * side) + 0.002 * (k % 2)) for r, p in enumerate(line)]
            card = [lie(p, facing, 0.005 + 0.006 * (1.0 - side * side) + 0.002 * (k % 2)) for p in card]
            # Narrow where they come out of the rest and at their ends.
            cards.add(card, [half[r] * (0.55 + 0.5 * math.sin(math.pi * (0.12 + 0.76 * r / 7))) for r in range(8)], LOCK, rng.random() < 0.5, rng.normal(0.0, 0.12), facing)
    return cards.cloth()


def _hanging(scalp: Scalp, a: float, drift: float, high: float, low: float, off: float, close: float, tucked: float) -> list:
    """From under the band down: over the skull and the ear, then straight. `tucked`: the
    share of `off` it has under the band."""
    path = []
    reach = 0.0
    for r in range(5):
        t = r / 4
        turn = a + drift * t
        out = Vector((math.sin(turn), -math.cos(turn), 0.0))
        axis = Vector((0.0, scalp.centre.y, high + (low - high) * t))
        own = drape.ray(scalp.tree, axis, out, 0.0)
        reach = max(own, reach * close)
        path.append(axis + out * (reach + off * min(1.0, tucked + 1.5 * t) + 0.002 * t))
    return path
