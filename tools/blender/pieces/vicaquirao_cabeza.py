"""F12 task 5: Vicaquirao's head (face, short hair, llauto; no ear spools, style guide 9.4).

A veteran's face: heavy brow, broad nose, marked cheekbones, chin and jaw, and narrower
eyes (style guide §5). See tools/blender/inca_head.py.
"""

import garment_common
import head
import inca_head

OUT_DIR = garment_common.OUT_DIR
SHAPE = head.FaceShape(
    eye_h=0.0065, nose=0.022, nose_w=0.031, brow=0.01, cheek=0.007, chin=0.009, jaw=0.006
)


def build() -> None:
    inca_head.build(SHAPE, ear_spools=False)


def export(path: str) -> None:
    garment_common.export(path)
