"""F15: a standing llama for levels with ambience, instead of the one made of boxes.

Same frame as KitAnimals.llama: feet on the ground, head towards Godot's +Z (Blender's -Y),
about 1.9 m to the ears. Two materials that are not palette colours, "wool" and "dark": the
game paints them from LlamaPenTuning, so each animal keeps its own coat.
"""

import math

import bmesh
from mathutils import Vector

import kit_common

SEED = 612
MATERIALS = ["wool", "dark"]


def _tube(bm, rings: list, sides: int, material: int, rand, rough: float, caps: bool = True) -> None:
    """Joins `rings`, each (centre, across, half width, half height, up), into a closed tube."""
    loops = []
    for centre, across, w, h, up in rings:
        loop = []
        for k in range(sides):
            a = math.tau * (k + 0.5) / sides
            bump = 1.0 + rand.uniform(-rough, rough)
            loop.append(bm.verts.new(centre + (across * math.cos(a) * w + up * math.sin(a) * h) * bump))
        loops.append(loop)
    faces = []
    for low, high in zip(loops, loops[1:]):
        for k in range(sides):
            n = (k + 1) % sides
            faces.append(bm.faces.new([low[k], low[n], high[n], high[k]]))
    if caps:
        faces.append(bm.faces.new(loops[0][::-1]))
        faces.append(bm.faces.new(loops[-1]))
    for face in faces:
        face.material_index = material


def build() -> None:
    rand = kit_common.rng(SEED)
    bm = bmesh.new()
    x, y, z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))
    # Body, rump (+y) to chest (-y): deep, woolly, a little sagging in the middle.
    body = [(0.62, 1.05, 0.12, 0.14), (0.5, 1.04, 0.24, 0.26), (0.15, 0.99, 0.28, 0.29),
            (-0.22, 0.99, 0.27, 0.3), (-0.48, 1.03, 0.2, 0.26), (-0.6, 1.08, 0.1, 0.16)]
    _tube(bm, [(Vector((0, a, b)), x, w, h, z) for a, b, w, h in body], 8, 0, rand, 0.06)
    # Neck: thick at the chest, leaning forward and upright at the top.
    neck = [(-0.4, 1.06, 0.17, 0.2), (-0.52, 1.28, 0.125, 0.145), (-0.58, 1.5, 0.1, 0.11), (-0.6, 1.7, 0.095, 0.1)]
    _tube(bm, [(Vector((0, a, b)), x, w, h, y) for a, b, w, h in neck], 7, 0, rand, 0.05)
    # Head, back to muzzle.
    head = [(-0.52, 1.72, 0.07, 0.075), (-0.6, 1.75, 0.095, 0.1), (-0.72, 1.72, 0.075, 0.075), (-0.83, 1.68, 0.05, 0.05)]
    _tube(bm, [(Vector((0, a, b)), x, w, h, z) for a, b, w, h in head], 6, 0, rand, 0.03)
    _tube(bm, [(Vector((0, -0.82, 1.68)), x, 0.052, 0.052, z), (Vector((0, -0.87, 1.665)), x, 0.036, 0.034, z)],
          6, 1, rand, 0.02)
    for s in (-1.0, 1.0):
        # Ears: tall and bent inwards, like a pair of brackets.
        _tube(bm, [(Vector((s * 0.055, -0.57, 1.81)), x, 0.026, 0.02, y),
                   (Vector((s * 0.085, -0.57, 1.89)), x, 0.03, 0.018, y),
                   (Vector((s * 0.066, -0.58, 1.98)), x, 0.008, 0.008, y)], 4, 0, rand, 0.0)
        eye = Vector((s * 0.088, -0.655, 1.765))
        _tube(bm, [(eye, y, 0.018, 0.018, z), (eye + x * s * 0.01, y, 0.01, 0.01, z)], 4, 1, rand, 0.0)
        for front, foot_y in ((True, -0.4), (False, 0.42)):
            # Woolly thigh, thin shank, a small dark foot. The hind hock bends back.
            knee = 0.0 if front else 0.06
            at = s * 0.14
            _tube(bm, [(Vector((at, foot_y, 0.95)), x, 0.1, 0.14, y),
                       (Vector((at, foot_y + knee * 0.5, 0.66)), x, 0.07, 0.09, y),
                       (Vector((at, foot_y + knee, 0.45)), x, 0.042, 0.05, y),
                       (Vector((at, foot_y, 0.1)), x, 0.034, 0.038, y)], 5, 0, rand, 0.03)
            _tube(bm, [(Vector((at, foot_y, 0.11)), x, 0.04, 0.045, y),
                       (Vector((at, foot_y - 0.025, 0.0)), x, 0.05, 0.075, y)], 5, 1, rand, 0.0)
    # Tail: a short tuft, hanging.
    _tube(bm, [(Vector((0, 0.6, 1.14)), x, 0.06, 0.05, y), (Vector((0, 0.7, 1.04)), x, 0.075, 0.06, y),
               (Vector((0, 0.7, 0.84)), x, 0.02, 0.02, y)], 5, 0, rand, 0.05)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    kit_common.new_object("llama", bm, MATERIALS)
