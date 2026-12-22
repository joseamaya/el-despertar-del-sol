"""F13 task 8: the curaca of the Quilescachis, upright and severe: a red unku with a black
waist and a tall dark hat with a silver plaque (F9 task 5). No manta: the hat is his outline.
"""

import curaca
import garment_common
import head
import headdress

OUT_DIR = garment_common.OUT_DIR
WHO = curaca.Curaca(
    face=head.FaceShape(eye_h=0.0065, nose=0.023, nose_w=0.027, brow=0.011, cheek=0.007, chin=0.011, jaw=0.003),
    headdress=lambda bm, tree, hair: headdress.tall_hat(bm, tree, 1, 2, 3, hair),
    head_materials=["hat", "hat_band", "plaque"],
)


def build() -> None:
    curaca.build(WHO)


def export(path: str) -> None:
    garment_common.export(path)
