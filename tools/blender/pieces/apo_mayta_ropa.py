"""F13 task 7: Apo Mayta dressed: a long unku with two woven bands at the waist and a manta
wrapped under the left arm and tied on the right shoulder. The strategist reads as tall and
narrow, where Cusi is athletic and Vicaquirao broad. The way the manta is worn is a design
interpretation, as the rest of his clothes (HISTORICAL_REFERENCES.md, F9 task 5).

Head: a lean, older face, hair cropped as the Inca's lineage and gold ear spools (F9 task 5),
and a llautu in four turns, each its own material so the GarmentLook decides its colours.
"""

import bpy
from mathutils import Vector

import clothes
import garment_common
import head
import inca_head

OUT_DIR = garment_common.OUT_DIR
SIDES = 18
# The two bands at the waist, between these heights.
BANDS = (0.95, 1.0, 1.05)
# Below the knee: longer than Cusi's, and fuller, or the calves come through behind.
LONG = [(0.4, 0.245, -0.17, 0.215), (0.46, 0.243, -0.168, 0.208), (0.62, 0.23, -0.158, 0.175)]
REST = [r for r in clothes.UNKU_RINGS if r[0] > 0.7]
KNOT = Vector((-0.15, -0.01, 1.5))
HEAD = inca_head.IncaHead(
    face=head.FaceShape(eye_h=0.007, nose=0.021, nose_w=0.025, brow=0.008, cheek=0.009, chin=0.009),
    turns=[1, 2, 3, 4],
    ear_spools=True,
)


def build() -> None:
    armature, body = garment_common.load_mannequin()
    rings = sorted(LONG + REST + [clothes.ring_at(clothes.UNKU_RINGS, z) for z in BANDS[1:]])
    first = [r[0] for r in rings].index(BANDS[0])
    materials = ["unku", "unku_band", "waist_1", "waist_2"]
    unku = clothes.unku(rings, SIDES, materials, lambda row, _col: _material(row, first))
    clothes.skin(unku, body, armature)
    garment_common.keep_off_the_arms(unku)
    manta = clothes.wrap(rings, ["manta", "manta_band"], KNOT, (0.68, 0.56))
    clothes.skin(manta, body, armature)
    garment_common.keep_off_the_arms(manta)
    inca_head.add(HEAD, armature, body)
    bpy.data.objects.remove(body, do_unlink=True)


def export(path: str) -> None:
    garment_common.export(path)


def _material(row: int, first: int) -> int:
    if row < 1:
        return 1
    return 2 + row - first if 0 <= row - first < 2 else 0
