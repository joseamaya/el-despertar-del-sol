"""The common people over the UAL1 mannequin (F14 task 2): what the men share, so each one's
piece is only what makes him different. A plain wool unku above the knee, a manta if he wears
one, a black llautu of one colour and the hair cut straight at the mouth, over the ears
(HISTORICAL_REFERENCES.md, F14 task 1; Cobo, XIV-II; Garcilaso, I-XXII).

There are many of them on screen, so they are lighter than the named characters.
"""

from dataclasses import dataclass

import bmesh
import bpy

import clothes
import garment_common
import head
import kit_common

SIDES = 14
# Fuller at the hem than the shared unku, so the thighs stay under it when they walk.
HEM = [(0.55, 0.23, -0.195, 0.155), (0.62, 0.224, -0.187, 0.15), (0.78, 0.207, -0.16, 0.138)]
HAIR = 0.014
MANTA_OFF = 0.014
# How far below the head's centre the hair reaches: the height of the mouth.
HAIR_LOW = -0.066
FRINGE = 0.03


@dataclass
class Commoner:
    face: head.FaceShape
    manta: bool = True


def build(who: Commoner) -> None:
    armature, body = garment_common.load_mannequin()
    rings = HEM + [r for r in clothes.UNKU_RINGS if r[0] > HEM[-1][0]]
    parts = [clothes.unku(rings, SIDES, ["unku", "unku_band"], lambda row, _c: 1 if row < 1 else 0)]
    if who.manta:
        manta = clothes.manta(["manta", "manta_band"])
        clothes.loosen(manta, MANTA_OFF)
        parts.append(manta)
    for part in parts:
        clothes.skin(part, body, armature)
        garment_common.keep_off_the_arms(part)
    tree = head.body_tree(body)
    bm = bmesh.new()
    head.hair_cap(bm, tree, 0, low=0.03, hair=HAIR)
    head.straight_cut(bm, tree, 0, HAIR_LOW, FRINGE, HAIR)
    z = head.HEAD_CENTRE.z + head.BAND_Z
    for i in range(3):
        head.band(bm, tree, z - 0.007 + 0.0125 * i, 0.0068, 1, tilt=-0.08, hair=HAIR)
    top = kit_common.new_object("Hair", bm, ["hair", "llautu"])
    garment_common.skin_rigid(top, armature, "Head")
    face = head.build(body, who.face)
    garment_common.skin_from_body(face, body, armature)
    bpy.data.objects.remove(body, do_unlink=True)
