"""F12 task 5: Vicaquirao dressed: an ochre unku with a red hem band and a wool manta over
the shoulders, knotted on the chest, that makes him broader and heavier than Cusi (style
guide §4; the manta, as Apo Mayta's, is a design interpretation), and his head.

Head (HISTORICAL_REFERENCES.md, F12 task 5): a veteran's face, hair to mid-ear and a black
llautu of one colour, as honoured vassals wore them (Garcilaso, I-XXII); no ear spools.
"""

import bpy

import clothes
import garment_common
import head
import inca_head

OUT_DIR = garment_common.OUT_DIR
SIDES = 18
HEAD = inca_head.IncaHead(
    face=head.FaceShape(eye_h=0.0065, nose=0.022, nose_w=0.031, brow=0.01, cheek=0.007, chin=0.009, jaw=0.006),
    turns=[1, 1, 1, 1],
    hair=0.016,
    ears_cut_to=-0.012,
)


def build() -> None:
    armature, body = garment_common.load_mannequin()
    unku = clothes.unku(clothes.UNKU_RINGS, SIDES, ["unku", "unku_band"], lambda row, _col: 1 if row < 1 else 0)
    clothes.skin(unku, body, armature)
    manta = clothes.manta(["manta", "manta_band"])
    clothes.skin(manta, body, armature)
    inca_head.add(HEAD, armature, body)
    bpy.data.objects.remove(body, do_unlink=True)


def export(path: str) -> None:
    garment_common.export(path)
