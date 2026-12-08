"""F12 tasks 3 and 5: the Chanka warrior's clothes, hair and face, skinned to UAL1.

Canon (HISTORICAL_REFERENCES.md, F12 task 1): a wool unku (Cieza, Crónica, ch. XC), long
hair in fine braids with wool cords that fall below the chin (ch. XC), and a band of wool
cords wound round the head (game licence on ch. XCIII). The face paint is a dark band
across the eyes (game licence, chosen by the developer, task 5). The mantle is left for
later. Face, hair cap and band: tools/blender/head.py; skinning and export:
tools/blender/garment_common.py.
"""

import math

import bmesh
import bpy
from mathutils import Matrix, Vector

import garment_common
import head
import kit_common

SEED = 23
OUT_DIR = garment_common.OUT_DIR

# Unku rings, from the hem up: (height, half width, front y, back y). Blender axes: the
# body faces -Y. Measured on the mannequin with a margin of 2-3 cm.
UNKU_RINGS = [
    (0.55, 0.215, -0.15, 0.13),
    (0.62, 0.21, -0.145, 0.128),
    (0.78, 0.2, -0.135, 0.125),
    (0.95, 0.182, -0.13, 0.142),
    (1.1, 0.168, -0.143, 0.133),
    (1.25, 0.178, -0.158, 0.143),
    (1.36, 0.192, -0.158, 0.18),
    (1.45, 0.205, -0.12, 0.165),
    (1.5, 0.085, -0.07, 0.125),
]
UNKU_SIDES = 18
# The hem band (between the first two rings) takes its own colour.
BAND_RINGS = 1
CROTCH = 0.92


def build() -> None:
    armature, body = garment_common.load_mannequin()
    tree = head.body_tree(body)
    unku = _unku()
    garment_common.skin_from_body(unku, body, armature, blend_below=CROTCH, hem=UNKU_RINGS[0][0])
    hair = _hair(tree)
    garment_common.skin_rigid(hair, armature, "Head")
    face = head.build(body, head.FaceShape(paint=True))
    garment_common.skin_from_body(face, body, armature)
    bpy.data.objects.remove(body, do_unlink=True)


def export(path: str) -> None:
    garment_common.export(path)


def _unku() -> bpy.types.Object:
    """A tube of wool from above the knee to the neck, a little square in section."""
    bm = bmesh.new()
    rings = []
    for z, half_w, y_front, y_back in UNKU_RINGS:
        centre_y = (y_front + y_back) * 0.5
        half_d = (y_back - y_front) * 0.5
        ring = []
        for i in range(UNKU_SIDES):
            a = 2.0 * math.pi * i / UNKU_SIDES
            c, s = math.cos(a), math.sin(a)
            # Superellipse: woven cloth hangs flatter than a cylinder.
            x = half_w * math.copysign(abs(c) ** 0.7, c)
            y = centre_y + half_d * math.copysign(abs(s) ** 0.7, s)
            ring.append(bm.verts.new(Vector((x, y, z))))
        rings.append(ring)
    for r in range(len(rings) - 1):
        for i in range(UNKU_SIDES):
            k = (i + 1) % UNKU_SIDES
            face = bm.faces.new([rings[r][i], rings[r][k], rings[r + 1][k], rings[r + 1][i]])
            face.material_index = 1 if r < BAND_RINGS else 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    # Outward: the first face's normal must point away from the body axis.
    face = bm.faces[0]
    centre = face.calc_center_median()
    if face.normal.dot(Vector((centre.x, centre.y, 0.0))) < 0.0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    obj = kit_common.new_object("Unku", bm, ["unku", "unku_band"])
    solid = obj.modifiers.new("Solidify", "SOLIDIFY")
    solid.thickness = 0.012
    solid.offset = 1.0
    garment_common.apply_modifier(obj, solid.name)
    return obj


def _hair(tree) -> bpy.types.Object:
    """A cap of hair over the skull, braids that fall below the chin and the head band."""
    rand = kit_common.rng(SEED)
    bm = bmesh.new()
    head.hair_cap(bm, tree, 0)
    # Braids: two in front of each ear, three down the back.
    starts = [(-0.085, -0.01), (-0.075, 0.03), (0.085, -0.01), (0.075, 0.03), (-0.04, 0.11), (0.0, 0.12), (0.04, 0.11)]
    for x, y in starts:
        front = y < 0.06
        top = Vector((x, y, head.HEAD_CENTRE.z - 0.02))
        bottom = Vector((x * (1.25 if front else 0.9), y - (0.04 if front else -0.03), 1.5 if front else 1.42))
        _braid(bm, rand, top, bottom)
    head.band(bm, tree, head.HEAD_CENTRE.z + head.BAND_Z, 0.014, 2)
    head.band(bm, tree, head.HEAD_CENTRE.z + head.BAND_Z + 0.021, 0.009, 3)
    return kit_common.new_object("Hair", bm, ["hair", "hair_cord", "cord", "cord_accent"])


def _braid(bm, rand, top: Vector, bottom: Vector) -> None:
    """A plait: a chain of small diamonds that zigzag, tied off with a wool cord."""
    links = 6
    for i in range(links):
        t0, t1 = i / links, (i + 1) / links
        a = top.lerp(bottom, t0)
        b = top.lerp(bottom, t1)
        side = 0.006 if i % 2 else -0.006
        _diamond(bm, a + Vector((side, 0.0, 0.0)), b - Vector((side, 0.0, 0.0)), 0.014, 0)
    # The cord tied at the end, hanging a little further.
    _diamond(bm, bottom, bottom + Vector((0.0, 0.0, -0.06)), 0.009, 1)


def _diamond(bm, a: Vector, b: Vector, radius: float, material: int) -> None:
    axis = b - a
    matrix = Matrix.Translation((a + b) * 0.5) @ axis.to_track_quat("Z", "Y").to_matrix().to_4x4()
    before = set(bm.faces)
    bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=True, segments=4, radius1=radius, radius2=radius * 0.6, depth=axis.length,
        matrix=matrix,
    )
    for f in set(bm.faces) - before:
        f.material_index = material
