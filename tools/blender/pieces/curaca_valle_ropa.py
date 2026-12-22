"""F13 task 8: the curaca of the valley, a stout older farmer lord: a long brown unku, a wool
manta knotted on the chest, a yellow bag across the body and a red turban (F9 task 5).
"""

import curaca
import garment_common
import head
import headdress

OUT_DIR = garment_common.OUT_DIR
WHO = curaca.Curaca(
    face=head.FaceShape(eye_h=0.007, nose=0.02, nose_w=0.034, brow=0.008, cheek=0.01, chin=0.006, jaw=0.009),
    headdress=lambda bm, tree, hair: headdress.turban(bm, tree, 1, 2, hair),
    head_materials=["turban", "turban_fold"],
    hem=[(0.46, 0.238, -0.17, 0.19), (0.52, 0.234, -0.167, 0.185), (0.64, 0.225, -0.16, 0.165)],
    manta=True,
    bag=True,
)


def build() -> None:
    curaca.build(WHO)


def export(path: str) -> None:
    garment_common.export(path)
