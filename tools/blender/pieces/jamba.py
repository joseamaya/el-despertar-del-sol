"""F13 task 4: a gate post, the end of a kancha's wall beside its opening. Variants j0, j1,
j2: 0.7 m along X, 0.85 m thick and 1.7 m high (SectorLayout's `gate_post_height`), centred
on the origin with the base at z = 0: rough blocks, one or two to a course, their
edges worn.
"""

import bmesh
from mathutils import Matrix, Vector

import kit_common
import stone

HEIGHT = 1.7
WIDTH = 0.7
THICKNESS = 0.85
SEED = 173
MATERIALS = stone.TONES


def build() -> None:
    for v in range(3):
        rand = kit_common.rng(SEED + v * 11)
        bm = bmesh.new()
        raw = [rand.uniform(0.26, 0.46) for _ in range(5)]
        z = 0.0
        for i, h in enumerate(h * HEIGHT / sum(raw) for h in raw):
            # Every other course is two stones side by side, so the post bonds like a wall.
            tones = [1, 2, 2, 3] if i < 2 else [0, 1, 1, 2]
            spread = THICKNESS * rand.uniform(0.94, 1.0)
            cut = spread * rand.uniform(0.4, 0.6) if (i + v) % 2 else 0.0
            for lo, hi in ((0.0, cut), (cut, spread)) if cut else ((0.0, spread),):
                w = WIDTH * rand.uniform(0.92, 1.0)
                at = Vector((rand.uniform(-0.02, 0.02), (lo + hi) * 0.5 - spread * 0.5, z))
                _block(bm, rand, at, Vector((w, hi - lo - 0.01, h)), rand.choice(tones))
            z += h
        kit_common.new_object("j%d" % v, bm, MATERIALS)


def _block(bm, rand, at: Vector, size: Vector, material: int) -> None:
    """A stone with its edges bevelled and its corners a little out of true."""
    before = set(bm.faces)
    matrix = Matrix.Translation(at + Vector((0, 0, size.z * 0.5))) @ Matrix.Diagonal((*size, 1.0))
    cube = bmesh.ops.create_cube(bm, size=1.0, matrix=matrix)
    for vert in cube["verts"]:
        vert.co += Vector((rand.uniform(-1, 1), rand.uniform(-1, 1), rand.uniform(-0.6, 0.6))) * 0.035
    edges = list({e for vert in cube["verts"] for e in vert.link_edges})
    bmesh.ops.bevel(bm, geom=edges, offset=0.04, segments=1, affect="EDGES", profile=0.5)
    for f in set(bm.faces) - before:
        f.material_index = material
