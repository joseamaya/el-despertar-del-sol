"""The common people over the UAL1 mannequin (F14 tasks 2 and 3): what the men share, so each
one's piece is only what makes him different. A plain wool unku above the knee, a black llautu
of one colour and the hair cut straight over the ears (HISTORICAL_REFERENCES.md, F14 task 1;
Cobo, XIV-II; Garcilaso, I-XXII); then a mantle, a load, a sash or a shield on the back.

There are many of them on screen, so they are lighter than the named characters.
"""

import math
from dataclasses import dataclass

import bmesh
import bpy
from mathutils import Vector

import clothes
import garment_common
import head
import kit_common

SIDES = 14
# Fuller at the hem than the shared unku, so the thighs stay under it when they walk.
HEM = [(0.55, 0.23, -0.195, 0.155), (0.62, 0.224, -0.187, 0.15), (0.78, 0.207, -0.16, 0.138)]
HAIR = 0.014
MANTA_OFF = 0.014
# How far below the head's centre the hair reaches: the height of the mouth.
HAIR_LOW = -0.066
FRINGE = 0.03
WAIST = (0.95, 1.03)
# The small shield on the back (Cobo, XIV-IX): its centre, radius and sides.
SHIELD = Vector((0.0, 0.2, 1.24))
SHIELD_R = 0.19
SHIELD_SIDES = 16


@dataclass
class Commoner:
    face: head.FaceShape
    manta: bool = False
    closed: bool = False  # the mantle also covers the chest
    load: bool = False  # a q'epi on the back
    sash: bool = False  # a band at the waist
    shield: bool = False  # a small round shield on the back
    hair_low: float = HAIR_LOW


def build(who: Commoner) -> None:
    armature, body = garment_common.load_mannequin()
    rings = HEM + [r for r in clothes.UNKU_RINGS if r[0] > HEM[-1][0]]
    materials = ["unku", "unku_band"]
    if who.sash:
        rings = sorted(rings + [clothes.ring_at(rings, WAIST[1])])
        materials.append("sash")
    waist = [r[0] for r in rings].index(WAIST[0]) if who.sash else -1
    parts = [clothes.unku(rings, SIDES, materials, lambda row, _c: 1 if row < 1 else 2 if row == waist else 0)]
    rigid = []
    if who.manta:
        manta = clothes.manta(["manta", "manta_band"])
        clothes.loosen(manta, MANTA_OFF)
        parts.append(manta)
    if who.closed:
        parts.append(clothes.closed_front(rings, ["manta", "manta_band"], 0.98))
    if who.load:
        bundle, ties = clothes.load(["qepi", "qepi_band"])
        rigid.append(bundle)
        parts.append(ties)
    if who.shield:
        rigid.append(_shield())
        bm = bmesh.new()
        clothes.strap(bm, rings, 0)
        parts.append(kit_common.new_object("Strap", bm, ["hide"]))
    for part in parts:
        clothes.skin(part, body, armature)
        garment_common.keep_off_the_arms(part)
    for part in rigid:
        garment_common.skin_rigid(part, armature, "spine_02")
    _head(who, armature, body)
    bpy.data.objects.remove(body, do_unlink=True)


def _head(who: Commoner, armature, body) -> None:
    tree = head.body_tree(body)
    bm = bmesh.new()
    head.hair_cap(bm, tree, 0, low=0.03, hair=HAIR)
    head.straight_cut(bm, tree, 0, who.hair_low, FRINGE, HAIR)
    z = head.HEAD_CENTRE.z + head.BAND_Z
    for i in range(3):
        head.band(bm, tree, z - 0.007 + 0.0125 * i, 0.0068, 1, tilt=-0.08, hair=HAIR)
    top = kit_common.new_object("Hair", bm, ["hair", "llautu"])
    garment_common.skin_rigid(top, armature, "Head")
    face = head.build(body, who.face)
    garment_common.skin_from_body(face, body, armature)


def _shield():
    """A round board of palm rods under a cloth with two stripes, in a hide rim. It looks back."""
    bm = bmesh.new()
    rows = [(0.0, 0.0), (SHIELD_R, 0.0), (SHIELD_R, 0.03), (SHIELD_R * 0.86, 0.036), (0.0, 0.046)]
    rings = []
    for r, y in rows:
        count = SHIELD_SIDES if r > 0.0 else 1
        angles = [2.0 * math.pi * (i + 0.5) / SHIELD_SIDES for i in range(count)]
        rings.append([bm.verts.new(SHIELD + Vector((math.cos(a) * r, y, math.sin(a) * r))) for a in angles])
    for k in range(len(rings) - 1):
        a, b = rings[k], rings[k + 1]
        for i in range(SHIELD_SIDES):
            j = (i + 1) % SHIELD_SIDES
            f = bm.faces.new([a[0], b[i], b[j]] if len(a) == 1 else [a[i], a[j], b[0]] if len(b) == 1 else [a[i], a[j], b[j], b[i]])
            f.material_index = 1 if k == 3 else 0
    middle = SHIELD + Vector((0.0, 0.02, 0.0))
    for f in bm.faces:
        f.normal_update()
        if f.normal.dot(f.calc_center_median() - middle) < 0.0:
            f.normal_flip()
    # Two woven stripes along the cloth.
    for x in (-0.062, 0.062):
        kit_common.add_box(bm, SHIELD + Vector((x - 0.016, 0.03, -0.145)), SHIELD + Vector((x + 0.016, 0.046, 0.145)), 2)
    return kit_common.new_object("Rodela", bm, ["hide", "shield_cloth", "shield_stripe"])
