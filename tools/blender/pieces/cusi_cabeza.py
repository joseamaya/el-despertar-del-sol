"""F12 task 5: Cusi Yupanqui's head: a young face, hair cropped one finger long, a llautu
of four colours in four turns and gold ear spools; no borla (the heir is Urco). Canon in
HISTORICAL_REFERENCES.md (Garcilaso, I-XXII and XXIII). See tools/blender/inca_head.py.
"""

import garment_common
import head
import inca_head

OUT_DIR = garment_common.OUT_DIR
SPEC = inca_head.IncaHead(
    face=head.FaceShape(nose=0.016, nose_w=0.024, brow=0.004, cheek=0.004, chin=0.005),
    turns=[1, 2, 3, 4],
    ear_spools=True,
)


def build() -> None:
    inca_head.build(SPEC)


def export(path: str) -> None:
    garment_common.export(path)
