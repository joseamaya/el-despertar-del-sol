"""F12 task 5: Cusi Yupanqui's head (face, short hair, llauto and gold ear spools).

A young face: light brow and chin, a slim nose (style guide §5). See tools/blender/inca_head.py.
"""

import garment_common
import head
import inca_head

OUT_DIR = garment_common.OUT_DIR
SHAPE = head.FaceShape(nose=0.016, nose_w=0.024, brow=0.004, cheek=0.004, chin=0.005)


def build() -> None:
    inca_head.build(SHAPE, ear_spools=True)


def export(path: str) -> None:
    garment_common.export(path)
