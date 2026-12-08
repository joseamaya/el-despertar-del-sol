"""F12 tasks 3 and 5: the Chanka warrior's clothes, hair and face, skinned to UAL1.

Canon (HISTORICAL_REFERENCES.md, F12 task 1): a wool unku (Cieza, Crónica, ch. XC), long
hair in fine braids with wool cords that fall below the chin (ch. XC), and a band of wool
cords wound round the head (game licence on ch. XCIII). The face paint is a dark band
across the eyes (game licence, chosen by the developer, task 5). The mantle is left for
later. Unku: tools/blender/clothes.py; face, hair cap and band: tools/blender/head.py;
skinning and export: tools/blender/garment_common.py.
"""


import bmesh
import bpy
from mathutils import Matrix, Vector

import clothes
import garment_common
import head
import kit_common

SEED = 23
OUT_DIR = garment_common.OUT_DIR

SIDES = 18


def build() -> None:
    armature, body = garment_common.load_mannequin()
    tree = head.body_tree(body)
    # The hem band (the first row of faces) takes its own colour.
    unku = clothes.unku(clothes.UNKU_RINGS, SIDES, ["unku", "unku_band"], lambda row, _col: 1 if row < 1 else 0)
    garment_common.skin_from_body(unku, body, armature, blend_below=clothes.CROTCH, hem=clothes.UNKU_RINGS[0][0])
    hair = _hair(tree)
    garment_common.skin_rigid(hair, armature, "Head")
    face = head.build(body, head.FaceShape(paint=True))
    garment_common.skin_from_body(face, body, armature)
    bpy.data.objects.remove(body, do_unlink=True)


def export(path: str) -> None:
    garment_common.export(path)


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
