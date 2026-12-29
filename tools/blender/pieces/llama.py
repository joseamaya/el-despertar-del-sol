"""F15: a standing llama, for levels with ambience.

Same frame as KitAnimals.llama: feet on the ground, head towards Godot's +Z (Blender's -Y),
about 1.9 m to the ears. Three objects: "body", one skin grown over the bones and muscles
below; "eyes", with the nostrils and toenails; and "wool", cards of fleece (tufts.png, as
people's hair) rooted over trunk, neck and thighs, and none on the face or the shanks. The
game paints them from LlamaPenTuning, and its shader moves the legs (llama_coat.gdshader).
"""

import math

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

import kit_common

SEED = 612
CELL = 0.021
TRIANGLES = 5200
CARDS = 1900
# Cells of tufts.png, one under the other: two short tufts and a lock.
CELLS = 3

# Chains of (point, radius), how much narrower across than deep, and how softly they join.
# With "both", mirrored to the other side.
TRUNK = [
    ([((0, 0.50, 1.02), 0.205), ((0, 0.30, 1.01), 0.262), ((0, 0.0, 0.98), 0.272), ((0, -0.28, 1.0), 0.262), ((0, -0.46, 1.05), 0.20)], 1.12, 0.05, False),
    ([((0, -0.42, 1.12), 0.185), ((0, -0.55, 1.29), 0.138), ((0, -0.625, 1.48), 0.108), ((0, -0.655, 1.66), 0.088)], 1.12, 0.07, False),
    ([((0, 0.62, 1.12), 0.075), ((0, 0.72, 1.05), 0.075), ((0, 0.755, 0.93), 0.055), ((0, 0.75, 0.84), 0.018)], 1.0, 0.04, False),
]
HEAD = [
    ([((0, -0.640, 1.715), 0.088), ((0, -0.715, 1.735), 0.078), ((0, -0.80, 1.705), 0.058), ((0, -0.885, 1.665), 0.043)], 1.02, 0.03, False),
    # Jaw, and the split lip.
    ([((0, -0.68, 1.672), 0.05), ((0, -0.80, 1.645), 0.036), ((0, -0.875, 1.635), 0.026)], 0.9, 0.025, False),
    ([((0.014, -0.905, 1.668), 0.030), ((0.016, -0.905, 1.640), 0.022)], 1.0, 0.014, True),
    # The bone over the eye.
    ([((0.052, -0.70, 1.765), 0.026), ((0.045, -0.75, 1.755), 0.020)], 1.0, 0.02, True),
    ([((0.050, -0.630, 1.785), 0.026), ((0.078, -0.618, 1.850), 0.030), ((0.080, -0.622, 1.905), 0.024), ((0.056, -0.635, 1.955), 0.007)], 1.0, 0.018, True),
]
LEGS = [
    ([((0.115, -0.37, 0.95), 0.150), ((0.135, -0.36, 0.74), 0.092), ((0.13, -0.355, 0.60), 0.060), ((0.125, -0.375, 0.445), 0.045), ((0.125, -0.365, 0.38), 0.036), ((0.125, -0.368, 0.18), 0.029), ((0.125, -0.375, 0.095), 0.038), ((0.125, -0.405, 0.05), 0.034)], 1.0, 0.045, True),
    ([((0.110, 0.40, 0.98), 0.185), ((0.140, 0.36, 0.76), 0.125), ((0.135, 0.44, 0.58), 0.066), ((0.125, 0.525, 0.465), 0.044), ((0.125, 0.515, 0.40), 0.036), ((0.125, 0.495, 0.18), 0.030), ((0.125, 0.485, 0.095), 0.038), ((0.125, 0.455, 0.05), 0.034)], 1.0, 0.045, True),
    # Two toes to each foot.
    ([((0.108, -0.40, 0.036), 0.030), ((0.106, -0.455, 0.024), 0.023)], 1.0, 0.012, True),
    ([((0.142, -0.40, 0.036), 0.030), ((0.146, -0.455, 0.024), 0.023)], 1.0, 0.012, True),
    ([((0.108, 0.46, 0.036), 0.030), ((0.106, 0.405, 0.024), 0.023)], 1.0, 0.012, True),
    ([((0.142, 0.46, 0.036), 0.030), ((0.146, 0.405, 0.024), 0.023)], 1.0, 0.012, True),
]


def build() -> None:
    rand = kit_common.rng(SEED)
    verts, faces = _surface()
    body = _skin(verts, faces)
    _wool(rand, body)
    _details()


def _field(p: np.ndarray) -> np.ndarray:
    """Distance to the llama from the points `p` (n, 3), negative inside."""
    out = np.full(len(p), 9.0)
    for chain, narrow, soft, both in TRUNK + LEGS + HEAD:
        for side in (1.0, -1.0) if both else (1.0,):
            q = p * np.array([narrow, 1.0, 1.0])
            d = np.full(len(p), 9.0)
            for (a, ra), (b, rb) in zip(chain, chain[1:]):
                a = np.array(a) * (side * narrow, 1, 1)
                b = np.array(b) * (side * narrow, 1, 1)
                ab = b - a
                t = np.clip(((q - a) @ ab) / (ab @ ab), 0.0, 1.0)
                d = np.minimum(d, np.linalg.norm(q - a - t[:, None] * ab, axis=1) - (ra + (rb - ra) * t))
            h = np.clip(0.5 + 0.5 * (out - d) / soft, 0.0, 1.0)
            out = out * (1.0 - h) + d * h - soft * h * (1.0 - h)
    return out


def _surface() -> tuple:
    """The skin of the field, as quads (surface nets)."""
    low, high = np.array([-0.40, -1.02, -0.04]), np.array([0.40, 0.88, 2.04])
    size = np.ceil((high - low) / CELL).astype(int) + 1
    axes = [low[i] + np.arange(size[i]) * CELL for i in range(3)]
    grid = np.stack(np.meshgrid(*axes, indexing="ij"), axis=-1)
    f = _field(grid.reshape(-1, 3)).reshape(size)
    inside = f < 0.0
    total, count = np.zeros((*(size - 1), 3)), np.zeros(size - 1)
    corners = [(x, y, z) for x in (0, 1) for y in (0, 1) for z in (0, 1)]
    cut = lambda c: tuple(slice(c[i], size[i] - 1 + c[i]) for i in range(3))
    for a in corners:
        for axis in range(3):
            if a[axis]:
                continue
            b = tuple(1 if i == axis else a[i] for i in range(3))
            fa, fb = f[cut(a)], f[cut(b)]
            crossed = (fa < 0.0) != (fb < 0.0)
            t = np.where(crossed, fa / np.where(crossed, fa - fb, 1.0), 0.0)
            at = np.array(a, float)[None, None, None] + t[..., None] * (np.array(b) - np.array(a))
            total += at * crossed[..., None]
            count += crossed
    index = np.full(size - 1, -1)
    used = count > 0
    index[used] = np.arange(used.sum())
    cells = np.argwhere(used)
    verts = low + (cells + total[used] / count[used][:, None]) * CELL
    faces = []
    for axis in range(3):
        u, v = (axis + 1) % 3, (axis + 2) % 3
        step = np.eye(3, dtype=int)[axis]
        head = inside[tuple(slice(0, size[i] - step[i]) for i in range(3))]
        tail = inside[tuple(slice(step[i], size[i]) for i in range(3))]
        for e in np.argwhere(head != tail):
            if e[u] == 0 or e[v] == 0:
                continue
            du, dv = np.eye(3, dtype=int)[u], np.eye(3, dtype=int)[v]
            quad = [index[tuple(e - du - dv)], index[tuple(e - dv)], index[tuple(e)], index[tuple(e - du)]]
            faces.append(quad if inside[tuple(e)] else quad[::-1])
    return verts, faces


def _skin(verts: np.ndarray, faces: list) -> bpy.types.Object:
    bm = bmesh.new()
    made = [bm.verts.new(v) for v in verts]
    for f in faces:
        bm.faces.new([made[i] for i in f])
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    obj = kit_common.new_object("raw", bm, ["wool"])
    thin = obj.modifiers.new("thin", "DECIMATE")
    thin.ratio = TRIANGLES / len(obj.data.polygons)
    seen = bpy.context.evaluated_depsgraph_get()
    mesh = bpy.data.meshes.new_from_object(obj.evaluated_get(seen))
    bpy.data.objects.remove(obj)
    mesh.name = "body"
    mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
    body = bpy.data.objects.new("body", mesh)
    bpy.context.scene.collection.objects.link(body)
    return body


def _fleece(p: Vector) -> float:
    """How woolly it is at `p`: 0 on the face, the ears and the shanks."""
    if p.y < -0.60 and p.z > 1.60:
        return 0.0
    if p.z < 0.66:
        return 0.0
    if p.y < -0.5 and p.z > 1.2:
        return 0.62
    return 0.75 if p.z < 0.8 else 1.0


def _wool(rand, body: bpy.types.Object) -> None:
    mesh = body.data
    mesh.calc_loop_triangles()
    tree = BVHTree.FromPolygons([v.co for v in mesh.vertices], [t.vertices for t in mesh.loop_triangles])
    areas = np.cumsum([t.area for t in mesh.loop_triangles])
    points, faces, uvs, normals = [], [], [], []
    count = 0
    while count < CARDS:
        tri = mesh.loop_triangles[min(int(np.searchsorted(areas, rand.uniform(0, areas[-1]))), len(areas) - 1)]
        a, b = rand.random(), rand.random()
        if a + b > 1.0:
            a, b = 1.0 - a, 1.0 - b
        p0, p1, p2 = (mesh.vertices[i].co for i in tri.vertices)
        root = p0 + (p1 - p0) * a + (p2 - p0) * b
        thick = _fleece(root)
        if thick <= 0.0:
            continue
        count += 1
        out = tri.normal
        # It hangs, and lies towards the rump; on the back it parts to both sides.
        way = Vector((math.copysign(0.55, root.x) if abs(root.x) > 0.01 else 0.0, 0.35, -1.0))
        way += Vector((rand.uniform(-0.45, 0.45), rand.uniform(-0.45, 0.45), 0.0))
        way = (way - out * way.dot(out)).normalized()
        across = way.cross(out).normalized()
        long = rand.uniform(0.11, 0.18) * thick
        wide = rand.uniform(0.05, 0.08) * (0.5 + 0.5 * thick)
        cell = rand.randrange(CELLS)
        start = len(points)
        for r in range(3):
            t = r / 2
            p = root + way * long * t
            hit = tree.find_nearest(p)
            # Over the skin, lifted at the tip.
            p = hit[0] + hit[1] * (0.004 + 0.022 * thick * t)
            n = (hit[1] + way * 0.15).normalized()
            for side in (0, 1):
                points.append(p + across * wide * (side - 0.5) * (1.0 - 0.25 * t))
                uvs.append((0.03 + 0.94 * side, (cell + 0.02 + 0.95 * t) / CELLS))
                normals.append((n + across * (side - 0.5) * 0.6).normalized())
        for r in range(2):
            i = start + r * 2
            faces.append((i, i + 1, i + 3, i + 2))
    mesh = bpy.data.meshes.new("wool")
    mesh.from_pydata(points, [], faces)
    layer = mesh.uv_layers.new(name="UVMap")
    for loop in mesh.loops:
        u, v = uvs[loop.vertex_index]
        layer.data[loop.index].uv = (u, 1.0 - v)
    mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
    mesh.normals_split_custom_set_from_vertices([tuple(n) for n in normals])
    mesh.materials.append(kit_common.palette_material("wool"))
    obj = bpy.data.objects.new("wool", mesh)
    bpy.context.scene.collection.objects.link(obj)


def _details() -> None:
    bm = bmesh.new()

    def ball(at, size, turn=0.0) -> None:
        for v in bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)["verts"]:
            p = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
            c, s = math.cos(turn), math.sin(turn)
            v.co = Vector(at) + Vector((p.x * c - p.y * s, p.x * s + p.y * c, p.z))

    for s in (-1.0, 1.0):
        ball((s * 0.068, -0.725, 1.742), (0.017, 0.026, 0.021), s * 0.35)
        ball((s * 0.017, -0.934, 1.672), (0.004, 0.006, 0.010), s * 0.5)
        for y in (-0.474, 0.386):
            for x in (0.106, 0.146):
                ball((s * x, y, 0.020), (0.013, 0.016, 0.014))
    ball((0.0, -0.905, 1.643), (0.026, 0.024, 0.003))
    for f in bm.faces:
        f.smooth = True
    kit_common.new_object("eyes", bm, ["dark"])
