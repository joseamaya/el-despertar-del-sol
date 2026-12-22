"""F14 task 2: the comunero, a farmer of the valley: a plain unku and a wool manta knotted on
the chest. The base of the other men of the people (tools/blender/commoner.py).
"""

import commoner
import garment_common
import head

OUT_DIR = garment_common.OUT_DIR
WHO = commoner.Commoner(
    face=head.FaceShape(nose=0.019, nose_w=0.03, cheek=0.008, chin=0.006),
    manta=True,
)


def build() -> None:
    commoner.build(WHO)


def export(path: str) -> None:
    garment_common.export(path)
