"""The head of an Inca character over the UAL1 mannequin (F12 task 5): face, hair, the
llautu wound round the head (GDD §5.1) and, for nobles, gold ear spools.

Canon (HISTORICAL_REFERENCES.md, F12 task 5; Garcilaso, Comentarios reales, I-XXII and
XXIII): the Inca's lineage wore the hair cropped one finger long and a llautu of many
colours wound four or five times round the head; honoured vassals, a black llautu of one
colour and longer hair, never as short as the Inca's. Only the Inca's nobles wear ear spools.

It goes on top of the character's look of today (CharacterOutfit) until their clothes are
modelled too.
"""

from dataclasses import dataclass, field

import bmesh
import bpy

import garment_common
import head
import kit_common

MATERIALS = ["hair", "llautu", "llautu_2", "llautu_3", "llautu_4", "ear_spool"]
HAIR = 0
EAR_SPOOL = 5


@dataclass
class IncaHead:
    """What makes one Inca's head his own."""

    face: head.FaceShape
    # The llautu's turns, bottom up, as material indices (1-4).
    turns: list = field(default_factory=lambda: [1, 2, 3, 4])
    ear_spools: bool = False
    hair: float = head.HAIR  # thickness: one finger for the Inca's lineage
    ears_cut_to: float = 0.03  # over HEAD_CENTRE: above the ear (cropped) or mid-ear


def build(spec: IncaHead) -> None:
    armature, body = garment_common.load_mannequin()
    tree = head.body_tree(body)
    bm = bmesh.new()
    head.hair_cap(bm, tree, HAIR, low=-0.065, ears=spec.ears_cut_to, hair=spec.hair)
    z = head.HEAD_CENTRE.z + head.BAND_Z
    # Thin turns of braid stacked on the forehead, like a garland (Garcilaso, I-XXII).
    for i, material in enumerate(spec.turns):
        head.band(bm, tree, z - 0.009 + 0.0115 * i, 0.006, material, tilt=-0.08, hair=spec.hair)
    if spec.ear_spools:
        for side in (-1.0, 1.0):
            head.ear_spool(bm, tree, side, EAR_SPOOL)
    hair = kit_common.new_object("Hair", bm, MATERIALS)
    garment_common.skin_rigid(hair, armature, "Head")
    face = head.build(body, spec.face)
    garment_common.skin_from_body(face, body, armature)
    bpy.data.objects.remove(body, do_unlink=True)
