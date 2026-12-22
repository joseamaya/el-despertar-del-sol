"""F14 task 3: one of the few warriors who stay with Cusi: a red sash and a small round shield
on the back, as Cobo (XIV-IX) describes it.
"""

import commoner
import garment_common
import head

OUT_DIR = garment_common.OUT_DIR
WHO = commoner.Commoner(
    face=head.FaceShape(eye_h=0.007, nose=0.022, brow=0.01, cheek=0.007, chin=0.01, jaw=0.005),
    sash=True,
    shield=True,
)


def build() -> None:
    commoner.build(WHO)


def export(path: str) -> None:
    garment_common.export(path)
