"""Heads over the UAL1 mannequin's smooth head (F12, style guide §5): a low poly face, a
hair cap, a band wound round the head (the Chanka's cords, the Inca llautu) and ear spools.

The face:

The face is a shell fitted to the mannequin: rays from inside the head find its surface,
and each vertex sits a few millimetres outside it, so the mannequin never shows through.
Only the front is built (the hair cap covers the top, the back and the sides). The shell
is pushed outwards at the brow, cheekbones, chin and jaw. The nose is a wedge, and eyes,
brows, mouth and face paint are thin pieces laid on the shell, each of its own material
and coloured by the GarmentLook: painted details without textures (style guide §2).

A FaceShape tunes the proportions, so the same face serves every character.

The hair cap and the band are fitted over the skull the same way, so neither lets the
mannequin show through, floats, or sinks into the forehead.
"""

import math
from dataclasses import dataclass

import bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import kit_common

# Hair and bands (Blender axes). The skull is measured by rays from SKULL_ORIGIN.
HEAD_CENTRE = Vector((0.0, 0.02, 1.71))
SKULL_ORIGIN = Vector((0.0, 0.0, 1.7))
# The cap's starting shape (the head reaches 1.83 m, 0.09 m wide), before it is fitted.
CAP_RADII = Vector((0.098, 0.122, 0.132))
HAIR = 0.009
# The band's height over HEAD_CENTRE: on the forehead, above the brows.
BAND_Z = 0.058

# Ray origin, inside the mannequin's head (Blender axes; the body faces -Y).
CENTRE = Vector((0.0, 0.0, 1.69))
# How far outside the mannequin's surface the shell sits.
OFFSET = 0.004
SEGMENTS = 32
RINGS = 22
# What is kept of the sphere of directions: the front, from under the chin to the band.
KEEP_BACK = 0.3  # direction y below this (a little past the cheeks)
KEEP_TOP = 0.62  # direction z below this (under the head band)
KEEP_BOTTOM = -0.62  # direction z above this (the neck stays open)
# Painted pieces lie this far over the shell; the eyes and brows over the paint.
PAINT_LIFT = 0.0012
FEATURE_LIFT = 0.0022

MATERIALS = ["skin", "eye", "brow", "lip", "paint_band", "paint_cheek"]
SKIN, EYE, BROW, LIP, PAINT_BAND, PAINT_CHEEK = range(6)


@dataclass
class FaceShape:
    """Proportions, in metres. Heights are absolute (the mannequin's eyes are at ~1.715)."""

    eye_z: float = 1.716
    eye_x: float = 0.03
    eye_w: float = 0.022
    eye_h: float = 0.008
    nose: float = 0.018  # how far the tip stands out
    nose_z: float = 1.676  # the tip
    nose_w: float = 0.026
    brow: float = 0.006
    cheek: float = 0.005
    chin: float = 0.007
    mouth_z: float = 1.645
    mouth_w: float = 0.032
    jaw: float = 0.0  # widening of the lower face (older, heavier faces)
    paint: bool = False  # the Chanka's face paint pieces


def body_tree(body) -> BVHTree:
    """The mannequin's surface in world space, to fit pieces to it."""
    bm = bmesh.new()
    bm.from_mesh(body.data)
    bm.transform(body.matrix_world)
    tree = BVHTree.FromBMesh(bm)
    bm.free()
    return tree


def surface_distance(tree: BVHTree, origin: Vector, direction: Vector, fallback: float) -> float:
    hit = tree.ray_cast(origin, direction)[0]
    return (hit - origin).length if hit is not None else fallback


def build(body, shape: FaceShape) -> "bpy.types.Object":
    """The face object, fitted to `body` (the mannequin mesh, in rest pose)."""
    tree = body_tree(body)
    bm = bmesh.new()
    _shell(bm, tree, shape)
    shell = BVHTree.FromBMesh(bm)
    _nose(bm, shell, shape)
    for side in (-1.0, 1.0):
        _eye(bm, shell, shape, side)
        _brow(bm, shell, shape, side)
        if shape.paint:
            for x in (0.043, 0.055):
                path = [(side * x, shape.eye_z - 0.022), (side * x, shape.mouth_z + 0.002)]
                _strip(bm, shell, path, 0.0075, PAINT_CHEEK, PAINT_LIFT)
    if shape.paint:
        _strip(bm, shell, [(x * 0.01, shape.eye_z) for x in range(-8, 9)], 0.022, PAINT_BAND, PAINT_LIFT)
    _strip(bm, shell, [(-shape.mouth_w * 0.5, shape.mouth_z + 0.001), (0.0, shape.mouth_z - 0.001),
                       (shape.mouth_w * 0.5, shape.mouth_z + 0.001)], 0.0045, LIP, FEATURE_LIFT)
    return kit_common.new_object("Face", bm, MATERIALS)


def _shell(bm, tree: BVHTree, shape: FaceShape) -> None:
    verts = []
    for r in range(1, RINGS):
        polar = math.pi * r / RINGS
        row = []
        for s in range(SEGMENTS):
            az = 2.0 * math.pi * s / SEGMENTS
            d = Vector((math.sin(polar) * math.sin(az), -math.sin(polar) * math.cos(az), math.cos(polar)))
            if not (d.y < KEEP_BACK and KEEP_BOTTOM < d.z < KEEP_TOP):
                row.append(None)
                continue
            p = CENTRE + d * (surface_distance(tree, CENTRE, d, 0.1) + OFFSET)
            row.append(bm.verts.new(p + _bumps(p, d, shape)))
        verts.append(row)
    faces = []
    for r in range(len(verts) - 1):
        for s in range(SEGMENTS):
            k = (s + 1) % SEGMENTS
            quad = [verts[r][s], verts[r + 1][s], verts[r + 1][k], verts[r][k]]
            if all(v is not None for v in quad):
                face = bm.faces.new(quad)
                face.material_index = SKIN
                face.smooth = True
                faces.append(face)
    _outwards(bm, faces)


def _bump(value: float, centre: float, half: float) -> float:
    """1 at `centre`, falling smoothly to 0 at `half` away."""
    t = abs(value - centre) / half
    return 0.0 if t >= 1.0 else 0.5 + 0.5 * math.cos(math.pi * t)


def _bumps(p: Vector, d: Vector, shape: FaceShape) -> Vector:
    """How far a point of the shell moves to shape the face (outwards only)."""
    front = max(0.0, -d.y)
    out = Vector((d.x, d.y, 0.0)).normalized() if abs(d.x) + abs(d.y) > 1e-6 else Vector()
    move = Vector()
    move.y -= shape.brow * _bump(p.z, shape.eye_z + 0.017, 0.012) * _bump(p.x, 0.0, 0.07) * front**2
    move += out * shape.cheek * _bump(p.z, shape.eye_z - 0.022, 0.018) * _bump(abs(p.x), 0.052, 0.025)
    move.y -= shape.chin * _bump(p.z, shape.mouth_z - 0.028, 0.02) * _bump(p.x, 0.0, 0.03) * front**2
    move += out * shape.jaw * _bump(p.z, shape.mouth_z - 0.01, 0.04) * min(1.0, abs(p.x) / 0.05)
    return move


def _on(shell: BVHTree, x: float, z: float, lift: float) -> tuple[Vector, Vector]:
    """The point of the shell seen from the front at (x, z), lifted along its normal."""
    hit, normal, _i, _d = shell.ray_cast(Vector((x, -0.4, z)), Vector((0.0, 1.0, 0.0)))
    if hit is None:
        hit, normal = Vector((x, -0.1, z)), Vector((0.0, -1.0, 0.0))
    if normal.y > 0.0:
        normal = -normal
    return hit + normal * lift, normal


def _strip(bm, shell: BVHTree, path: list, width: float, material: int, lift: float) -> None:
    """A flat ribbon along `path` (front x, z points), `width` across, laid on the shell."""
    pts = [Vector((x, 0.0, z)) for x, z in path]
    rows = []
    for i, p in enumerate(pts):
        a = pts[max(i - 1, 0)]
        b = pts[min(i + 1, len(pts) - 1)]
        along = (b - a).normalized()
        across = Vector((-along.z, 0.0, along.x)) * (width * 0.5)
        rows.append([bm.verts.new(_on(shell, q.x, q.z, lift)[0]) for q in (p - across, p + across)])
    faces = [bm.faces.new([rows[i][0], rows[i + 1][0], rows[i + 1][1], rows[i][1]]) for i in range(len(rows) - 1)]
    for f in faces:
        f.material_index = material
    _outwards(bm, faces)


def _eye(bm, shell: BVHTree, shape: FaceShape, side: float) -> None:
    """An almond: six points round the eye, fanned from its centre."""
    cx, cz = side * shape.eye_x, shape.eye_z
    w, h = shape.eye_w * 0.5, shape.eye_h * 0.5
    ring = [(-w, 0.0), (-w * 0.35, h), (w * 0.45, h * 0.8), (w, 0.0), (w * 0.4, -h * 0.75), (-w * 0.4, -h * 0.8)]
    centre = bm.verts.new(_on(shell, cx, cz, FEATURE_LIFT)[0])
    vs = [bm.verts.new(_on(shell, cx + side * dx, cz + dz, FEATURE_LIFT)[0]) for dx, dz in ring]
    faces = [bm.faces.new([centre, vs[i], vs[(i + 1) % len(vs)]]) for i in range(len(vs))]
    for f in faces:
        f.material_index = EYE
    _outwards(bm, faces)


def _brow(bm, shell: BVHTree, shape: FaceShape, side: float) -> None:
    """A brow, thicker at the inner end and a little arched."""
    z = shape.eye_z + 0.014
    x0, x1 = side * (shape.eye_x - shape.eye_w * 0.55), side * (shape.eye_x + shape.eye_w * 0.6)
    path = [(x0, z), ((x0 + x1) * 0.5, z + 0.003), (x1, z - 0.001)]
    _strip(bm, shell, path, 0.0045, BROW, FEATURE_LIFT)


def _nose(bm, shell: BVHTree, shape: FaceShape) -> None:
    """A wedge from between the eyes to the tip, with flat sides: a low poly nose."""
    top, top_n = _on(shell, 0.0, shape.eye_z - 0.004, 0.0)
    base_z = shape.nose_z - 0.008
    tip = _on(shell, 0.0, shape.nose_z, 0.0)[0] + Vector((0.0, -shape.nose, 0.0))
    under = _on(shell, 0.0, base_z, 0.0)[0] + Vector((0.0, -shape.nose * 0.35, 0.0))
    half = shape.nose_w * 0.5
    left = _on(shell, -half, base_z, 0.0)[0]
    right = _on(shell, half, base_z, 0.0)[0]
    bridge_l = _on(shell, -0.006, shape.eye_z - 0.004, 0.0)[0]
    bridge_r = _on(shell, 0.006, shape.eye_z - 0.004, 0.0)[0]
    # Sunk a little into the shell where it meets it, so no gap shows.
    sink = Vector((0.0, 0.002, 0.0))
    v = [bm.verts.new(p) for p in (top + top_n * 0.001, tip, bridge_l + sink, bridge_r + sink, left + sink,
                                   right + sink, under)]
    t, tp, bl, br, lf, rt, un = v
    faces = [
        bm.faces.new([bl, tp, t]),
        bm.faces.new([t, tp, br]),
        bm.faces.new([bl, lf, tp]),
        bm.faces.new([tp, rt, br]),
        bm.faces.new([lf, un, tp]),
        bm.faces.new([tp, un, rt]),
    ]
    for f in faces:
        f.material_index = SKIN
    _outwards(bm, faces, Vector((0.0, -1.0, 0.0)))


def _outwards(bm, faces: list, facing: Vector | None = None) -> None:
    """Makes `faces` point away from the head (or along `facing`)."""
    bmesh.ops.recalc_face_normals(bm, faces=faces)
    for f in faces:
        want = facing if facing is not None else f.calc_center_median() - CENTRE
        if f.normal.dot(want) < 0.0:
            f.normal_flip()


def hair_cap(
    bm, tree: BVHTree, material: int, low: float = -0.1, ears: float | None = None, hair: float = HAIR
) -> None:
    """A cap of hair fitted over the skull, `hair` thick (a little fuller at the back), with
    the face cut away up to the band. `low` is how far below HEAD_CENTRE it reaches at the
    back. With `ears`, it is cut away round the ears up to that height over HEAD_CENTRE
    (above the ear: short hair; at mid-ear: hair to mid-ear)."""
    before = set(bm.faces)
    cap = bmesh.ops.create_uvsphere(bm, u_segments=14, v_segments=9, radius=1.0)
    for v in cap["verts"]:
        v.co = Vector((v.co.x * CAP_RADII.x, v.co.y * CAP_RADII.y, v.co.z * CAP_RADII.z)) + HEAD_CENTRE
        d = (v.co - SKULL_ORIGIN).normalized()
        skull = surface_distance(tree, SKULL_ORIGIN, d, (v.co - SKULL_ORIGIN).length - hair)
        v.co = SKULL_ORIGIN + d * (skull + hair + 0.006 * max(0.0, d.y))
    cut = []
    for v in cap["verts"]:
        z = v.co.z - HEAD_CENTRE.z
        face_side = z < BAND_Z and v.co.y < HEAD_CENTRE.y - 0.03
        ear = ears is not None and abs(v.co.x) > 0.06 and -0.07 < z < ears and v.co.y < HEAD_CENTRE.y + 0.03
        if face_side or ear or z < low:
            cut.append(v)
    bmesh.ops.delete(bm, geom=cut, context="VERTS")
    for f in set(bm.faces) - before:
        f.material_index = material


def straight_cut(bm, tree: BVHTree, material: int, low: float, fringe: float, hair: float) -> None:
    """Hair cut straight all round, under the band: down to `low` at the sides and the back,
    over the ears, and to `fringe` on the forehead (heights over HEAD_CENTRE). It hangs from
    the widest of the head, so it does not follow the neck in."""
    columns, rows = 20, 4
    top = BAND_Z + 0.027
    before = set(bm.faces)

    def at(i: int, z: float, off: float) -> Vector:
        a = 2.0 * math.pi * (i + 0.5) / columns
        out = Vector((math.cos(a), math.sin(a), 0.0))
        axis = Vector((0.0, HEAD_CENTRE.y, HEAD_CENTRE.z))
        wide = min(surface_distance(tree, axis, out, 0.09), 0.115)
        up = Vector((0.0, 0.0, z))
        own = surface_distance(tree, axis + up, out, wide)
        return axis + up + out * (max(own, wide * 0.94) + off)

    lows = []
    for i in range(columns):
        middle = 2.0 * math.pi * (i + 1.0) / columns
        lows.append(fringe if math.sin(middle) < -0.6 else low)
    for i in range(columns):
        k = (i + 1) % columns
        zs = [top + (lows[i] - top) * r / rows for r in range(rows + 1)]
        outer = [[bm.verts.new(at(c, z, hair)) for z in zs] for c in (i, k)]
        for r in range(rows):
            bm.faces.new([outer[0][r], outer[1][r], outer[1][r + 1], outer[0][r + 1]])
        inner = [bm.verts.new(at(c, zs[-1], 0.002)) for c in (i, k)]
        bm.faces.new([outer[0][-1], outer[1][-1], inner[1], inner[0]])
        # The edge that frames the face, where the sides meet the fringe.
        for side, near in ((0, (i - 1) % columns), (1, k)):
            if lows[near] > lows[i]:
                edge = [bm.verts.new(at((i, k)[side], z, 0.002)) for z in zs]
                for r in range(rows):
                    bm.faces.new([outer[side][r], outer[side][r + 1], edge[r + 1], edge[r]])
    faces = [f for f in bm.faces if f not in before]
    for f in faces:
        f.material_index = material
        f.normal_update()
        mid = f.calc_center_median()
        out = Vector((mid.x, mid.y - HEAD_CENTRE.y, 0.0))
        if abs(f.normal.z) > 0.8:
            out = Vector((0.0, 0.0, -1.0))
        elif abs(f.normal.normalized().dot(out.normalized())) < 0.5:
            out = Vector((0.0, -1.0, 0.0))
        if f.normal.dot(out) < 0.0:
            f.normal_flip()


def band(bm, tree: BVHTree, z: float, tube: float, material: int, tilt: float = -0.12, hair: float = HAIR) -> None:
    """A ring of wound cord round the head at height `z`, a little lower at the back, fitted
    over the skull and the hair."""
    ring_n, tube_n = 20, 5
    rows = []
    for i in range(ring_n):
        a = 2.0 * math.pi * i / ring_n
        c, s = math.cos(a), math.sin(a)
        out = Vector((c, s, 0.0)).normalized()
        zi = z + tilt * max(s, 0.0) * 0.15
        centre = Vector((0.0, HEAD_CENTRE.y, zi))
        around = out * (surface_distance(tree, centre, out, 0.09) + hair + tube * 0.6)
        row = []
        for j in range(tube_n):
            b = 2.0 * math.pi * j / tube_n
            offset = out * (math.cos(b) * tube) + Vector((0.0, 0.0, math.sin(b) * tube))
            row.append(bm.verts.new(centre + around + offset))
        rows.append(row)
    faces = []
    for i in range(ring_n):
        k = (i + 1) % ring_n
        for j in range(tube_n):
            m = (j + 1) % tube_n
            faces.append(bm.faces.new([rows[i][j], rows[k][j], rows[k][m], rows[i][m]]))
    for f in faces:
        f.material_index = material
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def ear_spool(bm, tree: BVHTree, side: float, material: int, radius: float = 0.024) -> None:
    """A noble's ear spool: a short disc in the ear lobe, standing out from the head."""
    origin = Vector((0.0, 0.0, 1.69))
    out = Vector((side, 0.0, 0.0))
    at = origin + out * (surface_distance(tree, origin, out, 0.087) + OFFSET + 0.004)
    matrix = Matrix.Translation(at) @ Matrix.Rotation(math.pi * 0.5, 4, "Y")
    before = set(bm.faces)
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=10, radius1=radius, radius2=radius,
                          depth=0.008, matrix=matrix)
    for f in set(bm.faces) - before:
        f.material_index = material
