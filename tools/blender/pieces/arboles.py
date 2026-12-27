"""F15, the sample of the gorge: trees of the high valleys, in metres, base at z = 0.

a0, a1, a2: aliso (Alnus acuminata), 6 to 8 m: one to three straight grey stems and a narrow
crown, as it grows by the streams. q0, q1, q2: queñua (Polylepis), 3 to 4 m: twisted trunks of
reddish bark that peels, and small dense tufts of dull green. With an "l" at the end, the same
tree with few and larger leaves, for afar.

The leaves are single quads whose normals follow the crown, not the leaf: a crown is lit as a
volume. Bark is painted from tagged colours (stone, earth) and leaves from plain ones, which is
how the shader (tree_wind) tells them apart.
"""

import math

import bmesh
import bpy
from mathutils import Vector

import kit_common

SEED = 2203
ALISO = ["stone_light|earth|0.3", "stone_dark|earth|0.35", "shrub|field_green|0.35", "shrub|field_green|0.7", "field_green|field_ochre|0.25"]
QUENUA = ["earth|inca_red|0.1", "earth|stone_dark|0.45", "shrub|mountain|0.12", "shrub|field_green|0.2", "shrub|ichu_grass|0.25"]


class Plant:
    def __init__(self) -> None:
        self.bm = bmesh.new()
        self.normals = []  # one per corner, in the order of the faces

    def tube(self, path: list, radii: list, sides: int, material: int) -> None:
        rings = []
        for i, (p, r) in enumerate(zip(path, radii)):
            along = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
            x = along.cross(Vector((0.13, 0.97, 0.2))).normalized()
            y = along.cross(x)
            ring = []
            for k in range(sides):
                a = math.tau * k / sides
                out = x * math.cos(a) + y * math.sin(a)
                ring.append((self.bm.verts.new(p + out * r), out))
            rings.append(ring)
        for a, b in zip(rings, rings[1:]):
            for k in range(sides):
                n = (k + 1) % sides
                corners = [a[k], a[n], b[n], b[k]]
                f = self.bm.faces.new([c[0] for c in corners])
                f.material_index = material
                self.normals += [c[1] for c in corners]

    def leaf(self, at: Vector, along: Vector, side: Vector, length: float, width: float, normal: Vector, material: int) -> None:
        points = [at, at + along * length * 0.5 + side * width * 0.5, at + along * length, at + along * length * 0.45 - side * width * 0.5]
        f = self.bm.faces.new([self.bm.verts.new(p) for p in points])
        f.material_index = material
        self.normals += [normal] * 4

    def done(self, name: str, materials: list) -> None:
        for f in self.bm.faces:
            f.smooth = True
        obj = kit_common.new_object(name, self.bm, materials)
        obj.data.normals_split_custom_set([tuple(n) for n in self.normals])


def _tuft(plant: Plant, rand, at: Vector, size: Vector, heart: Vector, count: int, length: float, tones: list) -> None:
    """Leaves over a small ellipsoid, facing out of it and out of the whole crown."""
    for i in range(count):
        z = 1.0 - 2.0 * (i + 0.5) / count
        a = i * 2.39996 + rand.uniform(-0.5, 0.5)
        r = math.sqrt(1.0 - z * z)
        d = Vector((r * math.cos(a), r * math.sin(a), z))
        p = at + Vector((d.x * size.x, d.y * size.y, d.z * size.z)) * rand.uniform(0.55, 1.05)
        # They hang outwards, each its own way.
        along = (Vector((d.x, d.y, d.z * 0.4 - 0.25)) + Vector((rand.uniform(-1, 1), rand.uniform(-1, 1), rand.uniform(-1, 1))) * 0.75).normalized()
        side = along.cross(Vector((rand.uniform(-1, 1), rand.uniform(-1, 1), 0.6))).normalized()
        n = (d * 0.8 + (p - heart).normalized() + Vector((0, 0, 0.45))).normalized()
        # The lower ones are the shaded ones.
        tone = tones[0] if d.z < -0.2 else tones[2] if d.z > 0.62 and rand.random() < 0.6 else tones[1]
        s = length * rand.uniform(0.75, 1.25)
        plant.leaf(p - along * s * 0.5, along, side, s, s * 0.62, n, tone)


def _bend(rand, start: Vector, end: Vector, wild: float, steps: int) -> list:
    out = [start]
    for i in range(1, steps):
        t = i / steps
        out.append(start.lerp(end, t) + Vector((rand.uniform(-1, 1), rand.uniform(-1, 1), rand.uniform(-0.4, 0.4))) * wild)
    return out + [end]


def _aliso(name: str, seed: int, far: bool) -> None:
    rand = kit_common.rng(seed)
    plant = Plant()
    stems = [1, 3, 2][seed % 3]
    for s in range(stems):
        a = rand.uniform(0, math.tau) if stems == 1 else math.tau * s / stems + rand.uniform(-0.4, 0.4)
        foot = Vector((math.cos(a), math.sin(a), 0)) * (0.0 if stems == 1 else 0.16)
        tall = rand.uniform(6.2, 7.8) * (1.0 if s == 0 else rand.uniform(0.72, 0.9))
        top = Vector((math.cos(a), math.sin(a), 0)) * (0.35 if stems == 1 else rand.uniform(0.9, 1.4)) + Vector((0, 0, tall))
        trunk = _bend(rand, foot - Vector((0, 0, 0.25)), top, 0.09, 6)
        thick = rand.uniform(0.12, 0.15) * (1.0 if stems == 1 else 0.85)
        plant.tube(trunk, [thick * (1.0 - 0.9 * i / 6) + 0.012 + (0.05 if i == 0 else 0) for i in range(7)], 3 if far else 6, 0)
        heart = foot.lerp(top, 0.68)
        limbs = 13 if stems == 1 else 9
        for k in range(limbs):
            t = 0.33 + 0.67 * (k + 0.5) / limbs
            i = min(5, int(t * 6))
            root = trunk[i].lerp(trunk[i + 1], t * 6 - i)
            b = k * 2.39996 + rand.uniform(-0.4, 0.4)
            # A narrow crown, widest under its middle.
            reach = (1.5 if stems == 1 else 1.2) * math.sin(math.pi * min(1.0, 0.24 + (1.0 - t) * 1.1)) ** 0.8 * rand.uniform(0.75, 1.1)
            tip = root + Vector((math.cos(b), math.sin(b), 0)) * reach + Vector((0, 0, reach * rand.uniform(0.35, 0.7)))
            if not far:
                plant.tube([root, root.lerp(tip, 0.55) + Vector((0, 0, -0.06)), tip], [0.032, 0.02, 0.008], 3, 1)
            spread = 0.34 + reach * 0.24
            count, length = (9, 0.74) if far else (40, 0.29)
            _tuft(plant, rand, root.lerp(tip, 0.82), Vector((spread, spread, spread * 0.72)), heart, count, length, [2, 3, 4])
            if not far and reach > 0.8:
                _tuft(plant, rand, root.lerp(tip, 0.42), Vector((spread, spread, spread * 0.6)) * 0.8, heart, 20, length, [2, 2, 3])
        _tuft(plant, rand, top, Vector((0.3, 0.3, 0.5)), heart, 7 if far else 28, 0.65 if far else 0.28, [2, 3, 4])
    plant.done(name, ALISO)


def _quenua(name: str, seed: int, far: bool) -> None:
    rand = kit_common.rng(seed)
    plant = Plant()
    stems = 2 + seed % 2
    for s in range(stems):
        a = math.tau * s / stems + rand.uniform(-0.5, 0.5)
        out = Vector((math.cos(a), math.sin(a), 0))
        top = out * rand.uniform(0.7, 1.25) + Vector((0, 0, rand.uniform(1.9, 2.6)))
        trunk = _bend(rand, out * 0.1 - Vector((0, 0, 0.25)), top, 0.17, 5)
        plant.tube(trunk, [0.19, 0.15, 0.13, 0.11, 0.085, 0.06], 4 if far else 6, 0)
        heart = Vector((0, 0, 2.1))
        for k in range(6):
            t = 0.5 + 0.5 * (k + 0.5) / 6
            i = min(4, int(t * 5))
            root = trunk[i].lerp(trunk[i + 1], t * 5 - i)
            b = a + (k - 2.5) * 0.8 + rand.uniform(-0.3, 0.3)
            reach = rand.uniform(0.6, 1.15)
            tip = root + Vector((math.cos(b), math.sin(b), 0)) * reach + Vector((0, 0, rand.uniform(0.25, 0.95)))
            if not far:
                plant.tube(_bend(rand, root, tip, 0.08, 3), [0.05, 0.036, 0.024, 0.012], 4, 0 if k % 2 else 1)
            spread = rand.uniform(0.5, 0.7)
            count, length = (13, 0.62) if far else (68, 0.23)
            _tuft(plant, rand, tip, Vector((spread, spread, spread * 0.55)), heart, count, length, [2, 3, 4])
    plant.done(name, QUENUA)


def build() -> None:
    for i in range(3):
        for far in (False, True):
            _aliso("a%d%s" % (i, "l" if far else ""), SEED + i * 13, far)
            _quenua("q%d%s" % (i, "l" if far else ""), SEED + 500 + i * 13, far)
    for obj in bpy.context.scene.objects:
        obj.data.calc_loop_triangles()
        print("  %s: %d" % (obj.name, len(obj.data.loop_triangles)))
