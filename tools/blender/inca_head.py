"""The head of an Inca character over the UAL1 mannequin (F12 task 5): face, short hair, the
llauto wound round the head (GDD §5.1) and, for nobles, gold ear spools
(HISTORICAL_REFERENCES.md: only Cusi and Apo Mayta wear them).

Short hair is a proposal without canon, pending the developer. It goes on top of the
character's look of today (CharacterOutfit) until their clothes are modelled too.
"""

import bmesh
import bpy

import garment_common
import head
import kit_common

MATERIALS = ["hair", "llauto", "llauto_accent", "ear_spool"]
HAIR, LLAUTO, LLAUTO_ACCENT, EAR_SPOOL = range(4)
# Short hair: at the back it reaches this far below the head centre (the nape shows).
SHORT = -0.065


def build(shape: head.FaceShape, ear_spools: bool) -> None:
    armature, body = garment_common.load_mannequin()
    tree = head.body_tree(body)
    bm = bmesh.new()
    head.hair_cap(bm, tree, HAIR, low=SHORT, ears=True)
    z = head.HEAD_CENTRE.z + head.BAND_Z
    # The llauto: three thin turns of cord stacked on the forehead, the middle one in the
    # accent colour, so it reads as a wound band and not as a hat brim.
    for i, material in enumerate((LLAUTO, LLAUTO_ACCENT, LLAUTO)):
        head.band(bm, tree, z - 0.006 + 0.0125 * i, 0.0065, material, tilt=-0.08)
    if ear_spools:
        for side in (-1.0, 1.0):
            head.ear_spool(bm, tree, side, EAR_SPOOL)
    hair = kit_common.new_object("Hair", bm, MATERIALS)
    garment_common.skin_rigid(hair, armature, "Head")
    face = head.build(body, shape)
    garment_common.skin_from_body(face, body, armature)
    bpy.data.objects.remove(body, do_unlink=True)
