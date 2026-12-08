"""F12 task 6: one step of the stone stairs (KitWalls.stairs), laid as two or three stones.

Variants s0, s1, s2. 1.8 m wide along X, centred on x = 0; 0.3 m deep, the nosing on
Godot's +Z (Blender y = -0.3) and the back at y = 0; tread on z = 0. The front and sides
run 1.8 m down, so BlenderKit puts each step at its tread height without stretching it:
what is below is hidden by the step under it or by the ground.
"""

from mathutils import Vector

import bmesh

import kit_common
import stone

WIDTH = 1.8
RUN = 0.3
DEPTH = 1.8
SEED = 53
MATERIALS = stone.TONES


def build() -> None:
    for v in range(3):
        rand = kit_common.rng(SEED + v * 11)
        bm = bmesh.new()
        count = 2 + (v % 2)
        cuts = [-WIDTH * 0.5]
        for k in range(1, count):
            cuts.append(-WIDTH * 0.5 + WIDTH * k / count + rand.uniform(-0.12, 0.12))
        cuts.append(WIDTH * 0.5)
        for a, b in zip(cuts, cuts[1:]):
            _stone(bm, rand, a + 0.012, b - 0.012, rand.randrange(len(stone.TONES)))
        kit_common.new_object("s%d" % v, bm, MATERIALS)


def _stone(bm, rand, x0: float, x1: float, material: int) -> None:
    """Tread, a chamfered nosing, front and both sides; no back or bottom."""
    j = 0.01
    top = rand.uniform(-0.015, 0.015)
    ch = rand.uniform(0.025, 0.045)
    y_front = -RUN - rand.uniform(0.0, 0.02)

    def v(x, y, z):
        return bm.verts.new(Vector((x, y, z + rand.uniform(-j, j) * (z > -0.5))))

    back = [v(x0, 0.0, top), v(x1, 0.0, top)]
    edge = [v(x0, y_front + ch, top), v(x1, y_front + ch, top)]
    nose = [v(x0, y_front, top - ch), v(x1, y_front, top - ch)]
    foot = [v(x0, y_front, -DEPTH), v(x1, y_front, -DEPTH)]
    rear = [v(x0, 0.0, -DEPTH), v(x1, 0.0, -DEPTH)]
    faces = [
        [edge[0], edge[1], back[1], back[0]],
        [nose[0], nose[1], edge[1], edge[0]],
        [foot[0], foot[1], nose[1], nose[0]],
        [rear[0], foot[0], nose[0], edge[0], back[0]],
        [foot[1], rear[1], back[1], edge[1], nose[1]],
    ]
    centre = Vector(((x0 + x1) * 0.5, -RUN * 0.5, -0.3))
    for verts in faces:
        f = bm.faces.new(verts)
        f.material_index = material
        if f.normal.dot(f.calc_center_median() - centre) < 0.0:
            f.normal_flip()
