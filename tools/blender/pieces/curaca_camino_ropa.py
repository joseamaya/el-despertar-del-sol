"""F13 task 8: the curaca of the road, the youngest: a short green unku with a yellow waist
and a red llautu with three blue feathers standing over the brow (F9 task 5).
"""

import curaca
import garment_common
import head
import headdress

OUT_DIR = garment_common.OUT_DIR


def _headdress(bm, tree, hair: float) -> None:
    for i in range(3):
        head.band(bm, tree, headdress.BASE_Z - 0.008 + 0.014 * i, 0.0075, 1, tilt=-0.08, hair=hair)
    headdress.feathers(bm, tree, 2, 3, hair)


WHO = curaca.Curaca(
    face=head.FaceShape(eye_h=0.009, nose=0.016, nose_w=0.028, brow=0.004, cheek=0.006, chin=0.005),
    headdress=_headdress,
    head_materials=["llautu", "feather", "feather_tip"],
)


def build() -> None:
    curaca.build(WHO)


def export(path: str) -> None:
    garment_common.export(path)
