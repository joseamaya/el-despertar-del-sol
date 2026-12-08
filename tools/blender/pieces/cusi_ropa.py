"""F12 task 5: Cusi Yupanqui dressed: an elite unku (GDD §5.1) with a hem band and a band of
tocapus at the waist made of coloured faces (style guide, decision 9.2), and his head.

Head (HISTORICAL_REFERENCES.md, F12 task 5): a young face, hair cropped one finger long, a
llautu of four colours in four turns and gold ear spools; no borla (the heir is Urco).
"""

import bpy

import clothes
import garment_common
import head
import inca_head

OUT_DIR = garment_common.OUT_DIR
SIDES = 24
# The tocapu band: three rows of squares at the waist, between these heights.
TOCAPU = (0.95, 0.995, 1.04, 1.085)
UNKU = ["unku", "unku_band", "tocapu_1", "tocapu_2", "tocapu_3"]
HEAD = inca_head.IncaHead(
    face=head.FaceShape(nose=0.016, nose_w=0.024, brow=0.004, cheek=0.004, chin=0.005),
    turns=[1, 2, 3, 4],
    ear_spools=True,
)


def build() -> None:
    armature, body = garment_common.load_mannequin()
    rings = sorted(clothes.UNKU_RINGS + [clothes.ring_at(clothes.UNKU_RINGS, z) for z in TOCAPU[1:]])
    first = [r[0] for r in rings].index(TOCAPU[0])
    unku = clothes.unku(rings, SIDES, UNKU, lambda row, col: _material(row, col, first))
    clothes.skin(unku, body, armature)
    inca_head.add(HEAD, armature, body)
    bpy.data.objects.remove(body, do_unlink=True)


def export(path: str) -> None:
    garment_common.export(path)


def _material(row: int, col: int, first: int) -> int:
    if row < 1:
        return 1
    band = row - first
    if 0 <= band < len(TOCAPU) - 1:
        # A small repeat of three colours, shifted on each row: a stepped, woven pattern.
        return 2 + (col + band * 2) % 3
    return 0
