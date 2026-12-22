"""F14 task 3: a man of the families who leave: his belongings in a q'epi on the back, tied on
the chest.
"""

import commoner
import garment_common
import head

OUT_DIR = garment_common.OUT_DIR
WHO = commoner.Commoner(
    face=head.FaceShape(eye_h=0.0075, nose=0.018, nose_w=0.028, cheek=0.01, chin=0.006),
    load=True,
)


def build() -> None:
    commoner.build(WHO)


def export(path: str) -> None:
    garment_common.export(path)
