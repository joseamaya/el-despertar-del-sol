"""F14 task 3: the comunero who comes to fight: no mantle, so his arms are free. His champi is the look's weapon (CharacterLook.weapon).
"""

import commoner
import garment_common
import head

OUT_DIR = garment_common.OUT_DIR
WHO = commoner.Commoner(
    face=head.FaceShape(nose=0.021, nose_w=0.027, brow=0.009, cheek=0.006, chin=0.009, jaw=0.003),
)


def build() -> None:
    commoner.build(WHO)


def export(path: str) -> None:
    garment_common.export(path)
