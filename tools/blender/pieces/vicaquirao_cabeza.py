"""F12 task 5: Vicaquirao's head: a veteran's face, hair longer than the Inca's, to mid-ear,
and a black llautu of one colour, as Garcilaso says of honoured vassals (I-XXII); no ear
spools. That he is not of the Inca's lineage is a game licence (HISTORICAL_REFERENCES.md).
See tools/blender/inca_head.py.
"""

import garment_common
import head
import inca_head

OUT_DIR = garment_common.OUT_DIR
SPEC = inca_head.IncaHead(
    face=head.FaceShape(eye_h=0.0065, nose=0.022, nose_w=0.031, brow=0.01, cheek=0.007, chin=0.009, jaw=0.006),
    turns=[1, 1, 1, 1],
    hair=0.016,
    ears_cut_to=-0.012,
)


def build() -> None:
    inca_head.build(SPEC)


def export(path: str) -> None:
    garment_common.export(path)
