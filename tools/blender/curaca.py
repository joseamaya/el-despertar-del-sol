"""The curacas of the hub over the UAL1 mannequin (F13 task 8): what the three share, so each
one's piece (pieces/curaca_*_ropa.py) is only his measurements. An unku with a waist band, a
manta or a bag if he wears them, his face, his hair and his headdress. They are not Incas: no
ear spools, and hair to mid-ear, never as short as the Inca's (Garcilaso, I-XXII).
"""

from dataclasses import dataclass, field
from typing import Callable

import bmesh
import bpy
from mathutils import Vector

import clothes
import garment_common
import head
import kit_common

UNKU = ["unku", "unku_band", "waist"]
HAIR = 0.016
EARS = -0.012
WAIST = (0.95, 1.01)
# How far the manta stands off, so the bag's strap and the unku stay under it.
MANTA_OFF = 0.02


@dataclass
class Curaca:
    face: head.FaceShape
    # Adds the headdress to a bmesh: (bm, tree, hair). Its materials start at index 1.
    headdress: Callable
    head_materials: list
    hem: list = field(default_factory=list)  # rings under the shared ones, for a longer unku
    sides: int = 18
    manta: bool = False
    bag: bool = False


def build(who: Curaca) -> None:
    armature, body = garment_common.load_mannequin()
    shared = [r for r in clothes.UNKU_RINGS if not who.hem or r[0] > 0.7]
    rings = sorted(who.hem + shared + [clothes.ring_at(clothes.UNKU_RINGS, WAIST[1])])
    waist = [r[0] for r in rings].index(WAIST[0])
    parts = [clothes.unku(rings, who.sides, UNKU, lambda row, _c: 1 if row < 1 else 2 if row == waist else 0)]
    if who.bag:
        parts.append(clothes.bag(rings, ["bag", "bag_band"]))
    if who.manta:
        manta = clothes.manta(["manta", "manta_band"])
        _loosen(manta, MANTA_OFF)
        parts.append(manta)
    for part in parts:
        clothes.skin(part, body, armature)
        garment_common.keep_off_the_arms(part)
    tree = head.body_tree(body)
    bm = bmesh.new()
    head.hair_cap(bm, tree, 0, low=-0.075, ears=EARS, hair=HAIR)
    who.headdress(bm, tree, HAIR)
    top = kit_common.new_object("Hair", bm, ["hair"] + who.head_materials)
    garment_common.skin_rigid(top, armature, "Head")
    face = head.build(body, who.face)
    garment_common.skin_from_body(face, body, armature)
    bpy.data.objects.remove(body, do_unlink=True)


def _loosen(obj, off: float) -> None:
    """Moves the cloth away from the body's axis by `off` metres."""
    for v in obj.data.vertices:
        away = Vector((v.co.x, v.co.y - 0.01, 0.0))
        # Less at the front, where the knot would stand off the chest.
        v.co += away.normalized() * (off * 0.65 if v.co.y < -0.1 else off)
