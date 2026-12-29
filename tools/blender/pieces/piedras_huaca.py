"""F15, the vision at the huaca of Carmenca: "huaca", its weathered rock, about 2.9 m high; and
g0, g1, g2, the standing stones of the slope, about 2.2 m high.

Each standing stone is two shapes of one mesh: at rest, a boulder on end; with its shape key
"guerrero", a warrior of the same stone, without a face, on the foot of the rock it came from.
The warrior's body is the boulder's own grid pushed to another outline; his helmet, his club
and his shield are shrunk inside the boulder until he shows. His front is -Y (Godot +Z).
Their form is licence of the game.
"""

import math

import bmesh
import bpy
from mathutils import Vector, noise

import kit_common
from pieces.canto import _planes, boulder

SEED = 1977
MATERIALS = ["huaca_stone|stone_dark|0.35"]
KEY = "guerrero"
ROWS = 44
COLUMNS = 30
HEIGHT = 2.35
SINK = 0.25

# Half width, half depth and how square (2: an ellipse) of the warrior at each share of his
# height: the rock he stands on, the legs, the tunic, the waist, the chest, shoulders, head.
BODY = (
    (0.00, 0.62, 0.52, 2.2),
    (0.11, 0.50, 0.42, 2.2),
    (0.17, 0.29, 0.20, 2.3),
    (0.31, 0.25, 0.16, 2.4),
    (0.335, 0.39, 0.27, 2.8),
    (0.50, 0.345, 0.225, 2.7),
    (0.62, 0.36, 0.225, 2.7),
    (0.72, 0.41, 0.22, 2.7),
    (0.765, 0.37, 0.20, 2.5),
    (0.795, 0.19, 0.16, 2.2),
    (0.815, 0.12, 0.125, 2.0),
    (0.835, 0.13, 0.15, 2.0),
    (0.885, 0.150, 0.175, 2.0),
    (0.900, 0.185, 0.205, 2.0),
    (0.935, 0.180, 0.200, 2.0),
    (0.975, 0.125, 0.145, 2.0),
    (1.00, 0.0, 0.0, 2.0),
)
# Per stone: seed of the rock, lean, the right arm (shoulder, elbow, hand), its club (foot,
# head), the left arm and the shield it holds (centre, radius).
SHOULDER = 0.36
STONES = (
    (
        "g0", 3, 0.02,
        ((0.50, -0.02, 1.08), (0.40, -0.34, 1.20)), ((0.38, -0.36, 0.90), (0.50, -0.30, 2.05)),
        ((-0.52, -0.06, 1.10), (-0.36, -0.34, 1.05)), ((-0.33, -0.42, 1.08), 0.34),
    ),
    (
        "g1", 11, -0.04,
        ((0.54, 0.02, 1.06), (0.56, -0.10, 0.76)), ((0.55, -0.02, 0.92), (0.62, -0.34, 0.08)),
        ((-0.52, -0.10, 1.12), (-0.24, -0.36, 1.16)), ((-0.24, -0.44, 1.16), 0.37),
    ),
    (
        "g2", 23, 0.04,
        ((0.64, -0.10, 1.26), (0.58, -0.26, 1.60)), ((0.55, -0.30, 1.28), (0.70, -0.06, 2.32)),
        ((-0.54, 0.02, 1.06), (-0.50, -0.20, 0.80)), ((-0.56, -0.24, 0.84), 0.33),
    ),
)


def _profile(t: float) -> tuple:
    for a, b in zip(BODY, BODY[1:]):
        if t <= b[0]:
            k = (t - a[0]) / (b[0] - a[0])
            k = k * k * (3.0 - 2.0 * k)
            return tuple(a[i] + (b[i] - a[i]) * k for i in range(1, 4))
    return BODY[-1][1:]


def _rows() -> list:
    """Shares of the height, closer together at the shoulders and the head."""
    out = [0.72 * (i / (ROWS * 0.5)) for i in range(ROWS // 2)]
    return out + [0.72 + 0.28 * i / (ROWS - ROWS // 2 - 1) for i in range(ROWS - ROWS // 2)]


def _warrior(t: float, a: float, lean: float, offset: Vector) -> Vector:
    wide, deep, square = _profile(t)
    c, s = math.cos(a), math.sin(a)
    r = (abs(c) ** square + abs(s) ** square) ** (-1.0 / square)
    x, y = c * r * wide, s * r * deep
    if 0.15 < t < 0.325:
        # The legs, two under the tunic, a step apart.
        y *= 1.0 - 0.75 * math.exp(-((x / 0.08) ** 2))
        y += 0.06 * (1.0 if x > 0.0 else -1.0) * min(1.0, abs(x) / 0.1)
    z = t * HEIGHT - SINK
    p = Vector((x + lean * z, y, z))
    # Worn as the rock is: more at the foot, where he is still half of it.
    rough = 0.05 + 0.10 * max(0.0, 1.0 - t / 0.25)
    n = noise.noise(p * 3.1 + offset) * 0.6 + noise.noise(p * 7.3 + offset) * 0.4
    small = min(1.0, wide / 0.25)
    return p + Vector((c, s, 0.0)) * n * rough * small


def _rock(t: float, a: float, planes: list, size: Vector, offset: Vector) -> Vector:
    z = max(-1.0, min(1.0, 2.0 * t - 1.0))
    ring = math.sqrt(max(0.0, 1.0 - z * z))
    # A broad foot: it stands, it does not balance.
    if z < 0.0:
        ring = max(ring, 0.86)
    d = Vector((math.cos(a) * ring, math.sin(a) * ring, z))
    d.normalize()
    k = sum(max(0.0, d.dot(n)) ** 14.0 / dist**14.0 for n, dist in planes)
    r = min(1.25, k ** (-1.0 / 14.0)) if k > 0.0 else 1.25
    r *= 1.0 + 0.10 * noise.noise(d * 2.1 + offset) + 0.04 * noise.noise(d * 5.7 + offset)
    foot = 1.0 + 0.5 * max(0.0, 1.0 - t / 0.35)
    return Vector((d.x * r * size.x * foot, d.y * r * size.y * foot, (d.z * r * 0.5 + 0.5) * size.z - SINK - 0.45 * max(0.0, 1.0 - t / 0.12)))


class _Shapes:
    """Vertices with their two places."""

    def __init__(self) -> None:
        self.bm = bmesh.new()
        self.shown: list = []

    def vert(self, rest: Vector, shown: Vector):
        self.shown.append(shown)
        return self.bm.verts.new(rest)

    def face(self, verts: list) -> None:
        f = self.bm.faces.new(verts)
        f.smooth = True

    def part(self, build, centre: Vector) -> None:
        """A part of the warrior alone: at rest it is a grain at `centre`, inside the rock."""
        own = bmesh.new()
        build(own)
        own.normal_update()
        made = {v: self.vert(centre + (v.co - centre) * 0.02, v.co.copy()) for v in own.verts}
        for f in own.faces:
            self.face([made[v] for v in f.verts])
        own.free()


def _stone(name: str, seed: int, lean: float, right, club, left, shield) -> None:
    rand = kit_common.rng(SEED + seed)
    offset = Vector((rand.uniform(0, 50), rand.uniform(0, 50), rand.uniform(0, 50)))
    planes = _planes(rand, 11, 0.72)
    size = Vector((rand.uniform(0.62, 0.74), rand.uniform(0.5, 0.6), HEIGHT * rand.uniform(0.94, 1.04)))
    shapes = _Shapes()
    grid = []
    rows = _rows()
    for t in rows[:-1]:
        ring = []
        for j in range(COLUMNS):
            a = math.tau * j / COLUMNS
            ring.append(shapes.vert(_rock(t, a, planes, size, offset), _warrior(t, a, lean, offset)))
        grid.append(ring)
    top = shapes.vert(_rock(1.0, 0.0, planes, size, offset), _warrior(1.0, 0.0, lean, offset))
    for low, high in zip(grid, grid[1:]):
        for j in range(COLUMNS):
            k = (j + 1) % COLUMNS
            shapes.face([low[j], low[k], high[k], high[j]])
    for j in range(COLUMNS):
        shapes.face([grid[-1][j], grid[-1][(j + 1) % COLUMNS], top])
    heart = Vector((0.0, 0.0, HEIGHT * 0.45))
    _helmet(shapes, lean, heart)
    _club(shapes, Vector(club[0]), Vector(club[1]), offset, heart)
    _shield(shapes, Vector(shield[0]), shield[1], offset, heart)
    _arm(shapes, 1.0, right, lean, offset, heart)
    _arm(shapes, -1.0, left, lean, offset, heart)
    _link(name, shapes)


def _helmet(shapes: _Shapes, lean: float, heart: Vector) -> None:
    """The crest of the helmet, a low ridge from brow to nape."""
    z = 0.95 * HEIGHT - SINK
    at = Vector((lean * z, 0.0, z))

    def build(bm) -> None:
        bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
        for v in bm.verts:
            v.co = at + Vector((v.co.x * 0.055, v.co.y * 0.225, v.co.z * 0.15))

    shapes.part(build, heart)


def _arm(shapes: _Shapes, side: float, bend, lean: float, offset: Vector, heart: Vector) -> None:
    """From the shoulder to the hand, as thick as carved stone."""
    elbow, hand = Vector(bend[0]), Vector(bend[1])
    shoulder = Vector((side * SHOULDER + lean * 1.45, 0.0, 1.45))
    line = [
        (shoulder - (elbow - shoulder) * 0.18, 0.05), (shoulder, 0.125), (shoulder.lerp(elbow, 0.5), 0.112),
        (elbow, 0.098), (elbow.lerp(hand, 0.55), 0.080), (hand, 0.082), (hand + (hand - elbow) * 0.22, 0.045),
    ]

    def build(bm) -> None:
        rings = []
        for i, (at, r) in enumerate(line):
            a, b = line[max(i - 1, 0)][0], line[min(i + 1, len(line) - 1)][0]
            along = (b - a).normalized()
            across = along.cross(Vector((0.0, 1.0, 0.2))).normalized()
            other = along.cross(across)
            ring = []
            for k in range(12):
                t = math.tau * k / 12
                p = at + (across * math.cos(t) + other * math.sin(t)) * r
                ring.append(bm.verts.new(p + (p - at) * noise.noise(p * 6.0 + offset) * 0.35))
            rings.append(ring)
        for lo, hi in zip(rings, rings[1:]):
            for i in range(12):
                k = (i + 1) % 12
                bm.faces.new([lo[i], lo[k], hi[k], hi[i]])
        bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    shapes.part(build, heart)


def _club(shapes: _Shapes, foot: Vector, head: Vector, offset: Vector, heart: Vector) -> None:
    """A staff with a lobed head of stone, both thick: they are carved, not held."""
    up = (head - foot).normalized()
    across = up.orthogonal().normalized()
    other = up.cross(across)
    long = (head - foot).length
    outline = [(-0.10, 0.0), (-0.09, 0.036), (long * 0.5, 0.034), (long - 0.13, 0.04)]
    outline += [(long - 0.10, 0.075), (long - 0.04, 0.125), (long + 0.02, 0.125), (long + 0.08, 0.07), (long + 0.11, 0.0)]

    def build(bm) -> None:
        rings = []
        for h, r in outline:
            if r == 0.0:
                rings.append([bm.verts.new(foot + up * h)])
                continue
            ring = []
            for i in range(12):
                a = math.tau * i / 12
                lobe = 1.0 + (0.22 * math.cos(a * 6.0) if r > 0.1 else 0.0)
                p = foot + up * h + (across * math.cos(a) + other * math.sin(a)) * r * lobe
                ring.append(bm.verts.new(p + across * noise.noise(p * 6.0 + offset) * 0.02))
            rings.append(ring)
        for lo, hi in zip(rings, rings[1:]):
            for i in range(12):
                k = (i + 1) % 12
                loop = [lo[i % len(lo)], lo[k % len(lo)], hi[k % len(hi)], hi[i % len(hi)]]
                bm.faces.new(list(dict.fromkeys(loop)))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    shapes.part(build, heart)


def _shield(shapes: _Shapes, at: Vector, radius: float, offset: Vector, heart: Vector) -> None:
    """A round shield before the arm, domed and chipped."""
    face = Vector((at.x * 0.5, -1.0, 0.05)).normalized()
    side = Vector((0.0, 0.0, 1.0)).cross(face).normalized()
    up = face.cross(side)
    outline = [(-0.05, 0.0), (-0.05, 0.92), (0.0, 1.0), (0.03, 0.94), (0.045, 0.5), (0.085, 0.24), (0.10, 0.0)]

    def build(bm) -> None:
        rings = []
        for h, r in outline:
            if r == 0.0:
                rings.append([bm.verts.new(at + face * h)])
                continue
            ring = []
            for i in range(20):
                a = math.tau * i / 20
                chip = 1.0 + 0.10 * noise.noise(Vector((math.cos(a), math.sin(a), 0.0)) * 2.0 + offset)
                ring.append(bm.verts.new(at + face * h + (side * math.cos(a) + up * math.sin(a)) * radius * r * chip))
            rings.append(ring)
        for lo, hi in zip(rings, rings[1:]):
            for i in range(20):
                k = (i + 1) % 20
                loop = [lo[i % len(lo)], lo[k % len(lo)], hi[k % len(hi)], hi[i % len(hi)]]
                bm.faces.new(list(dict.fromkeys(loop)))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    shapes.part(build, heart)


def _link(name: str, shapes: _Shapes) -> None:
    obj = kit_common.new_object(name, shapes.bm, MATERIALS)
    obj.shape_key_add(name="Basis")
    key = obj.shape_key_add(name=KEY)
    for i, p in enumerate(shapes.shown):
        key.data[i].co = p


def _huaca() -> None:
    """The huaca itself: a great split rock and a smaller one at its foot."""
    rand = kit_common.rng(SEED + 2)
    bm = bmesh.new()
    boulder(bm, rand, Vector((0.05, 0.0, 1.05)), Vector((1.18, 0.98, 1.95)), _planes(rand, 13, 0.7), 5, 0.09, 22.0)
    boulder(bm, rand, Vector((-0.95, 0.35, 0.3)), Vector((0.6, 0.55, 0.75)), _planes(rand, 10, 0.7), 3, 0.08, 18.0)
    offset = Vector((rand.uniform(0, 50), 0.0, 0.0))
    for v in bm.verts:
        # Weathered, with a few deep cracks that run down it.
        n = noise.noise(v.co * 1.6 + offset) * 0.09 + noise.noise(v.co * 5.0 + offset) * 0.03
        crack = abs(noise.noise(Vector((v.co.x * 1.3, v.co.y * 1.3, v.co.z * 0.35)) + offset))
        n -= 0.10 * max(0.0, 1.0 - crack / 0.05)
        flat = Vector((v.co.x, v.co.y, 0.0))
        if flat.length > 0.01:
            v.co += flat.normalized() * n
    kit_common.new_object("huaca", bm, ["huaca_stone"])


def build() -> None:
    _huaca()
    for one in STONES:
        _stone(*one)


def export(path: str) -> None:
    # Shape keys do not survive applied modifiers; there are none here.
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", export_yup=True, export_apply=False,
        export_materials="EXPORT", export_cameras=False, export_lights=False,
        export_extras=False, export_animations=False, export_morph=True, export_morph_normal=True,
    )
