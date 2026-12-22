"""F14 task 3: the elder: longer hair, grey, and the mantle closed over the chest.
"""

import commoner
import garment_common
import head

OUT_DIR = garment_common.OUT_DIR
WHO = commoner.Commoner(
    face=head.FaceShape(eye_h=0.006, nose=0.022, nose_w=0.03, brow=0.007, cheek=0.012, chin=0.01, mouth_w=0.028),
    manta=True,
    closed=True,
    hair_low=-0.085,
)


def build() -> None:
    commoner.build(WHO)


def export(path: str) -> None:
    garment_common.export(path)
