"""F14 task 4: a woman of the families who leave: an anacu from the neck to the feet, a wide
chumpi, a lliclla to mid-calf pinned on the chest with a copper tupu, and very long loose hair
under a vincha (Cobo, XIV-II; HISTORICAL_REFERENCES.md, F14 task 1). Her belongings go in a
q'epi on the back, over the lliclla. The anacu is closed at the side and the tupu a little
large (licences)."""

import math

import bmesh
import bpy
from mathutils import Vector

import clothes
import garment_common
import head
import kit_common

OUT_DIR = garment_common.OUT_DIR
SIDES = 16
# The anacu's skirt, from the feet up; the rest is the men's cloth, taken in at the waist.
SKIRT = [
    (0.09, 0.235, -0.2, 0.2),
    (0.15, 0.232, -0.196, 0.196),
    (0.35, 0.222, -0.182, 0.185),
    (0.52, 0.214, -0.172, 0.17),
    (0.72, 0.205, -0.155, 0.148),
    (0.86, 0.196, -0.138, 0.146),
]
CHUMPI = [(0.98, 0.17, -0.133, 0.142), (1.015, 0.17, -0.139, 0.142), (1.065, 0.168, -0.144, 0.14), (1.1, 0.166, -0.144, 0.134)]
TOP = [r for r in clothes.UNKU_RINGS if r[0] > 1.2]
RINGS = SKIRT + CHUMPI + TOP
CHUMPI_OUT = 0.012
# The lliclla: over the shoulders like the men's mantle, then round the back of the skirt.
PIN = Vector((0.0, -0.178, 1.44))
# (height, how far it stands off the anacu: enough not to cross it when the legs move)
LLICLLA_LOW = ((0.98, 0.044), (0.76, 0.056), (0.54, 0.062), (0.36, 0.062), (0.31, 0.062))
HAIR = 0.014
FACE = head.FaceShape(
    eye_h=0.0105, eye_w=0.024, nose=0.015, nose_w=0.024, brow=0.002, cheek=0.009, chin=0.003, mouth_w=0.03
)


def build() -> None:
    armature, body = garment_common.load_mannequin()
    anacu = clothes.unku(RINGS, SIDES, ["anacu", "anacu_band"], lambda row, _c: 1 if row < 1 else 0, "Anacu")
    lliclla = clothes.manta(["lliclla", "lliclla_band"], 1, "Lliclla", _lliclla_rings(), PIN)
    bundle, ties = clothes.load(["qepi", "qepi_band"], 7, 0.06, 1.3)
    for part in (anacu, _chumpi(), lliclla, ties):
        clothes.skin_long(part, body, armature)
        garment_common.keep_off_the_arms(part)
    for part in (bundle, _tupu()):
        garment_common.skin_rigid(part, armature, "spine_02" if part is bundle else "spine_03")
    _head(armature, body)
    bpy.data.objects.remove(body, do_unlink=True)


def export(path: str) -> None:
    garment_common.export(path)


def _chumpi():
    """The wide band: three stripes, wound over the anacu."""
    rows = [(z, w + CHUMPI_OUT, f - CHUMPI_OUT, b + CHUMPI_OUT) for z, w, f, b in CHUMPI]
    return clothes.unku(rows, SIDES, ["chumpi", "chumpi_stripe"], lambda row, _c: row % 2, "Chumpi")


def _lliclla_rings() -> list:
    rows = [(z, [_away(x, y) for x, y in half]) for z, half in clothes.MANTA_RINGS[:3]]
    for z, off in LLICLLA_LOW:
        rows.append((z, [clothes.over(RINGS, math.radians(a), z, off)[:2] for a in (2, 25, 50, 75, 90)]))
    return rows


def _away(x: float, y: float) -> tuple:
    """A little further out than the men's, which lies on a thinner cloth."""
    out = Vector((x, y - 0.01)).normalized() * 0.008
    return (x + out.x if x > 0.0 else 0.0, y + out.y)


def _tupu():
    """A copper pin with a flat round head, upright on the chest."""
    bm = bmesh.new()
    at = PIN + Vector((0.0, -0.034, 0.012))
    ring = [bm.verts.new(at + Vector((math.cos(a) * 0.036, 0.0, math.sin(a) * 0.036))) for a in (math.pi * i / 5 for i in range(10))]
    front = bm.verts.new(at + Vector((0.0, -0.008, 0.0)))
    faces = [bm.faces.new([ring[i], ring[(i + 1) % 10], front]) for i in range(10)]
    low = at + Vector((0.0, 0.0, -0.03))
    stem = [bm.verts.new(low + Vector(p)) for p in ((-0.006, 0.0, 0.0), (0.006, 0.0, 0.0), (0.0, 0.004, -0.075))]
    faces.append(bm.faces.new(stem))
    for f in faces:
        f.normal_update()
        if f.normal.y > 0.0:
            f.normal_flip()
    return kit_common.new_object("Tupu", bm, ["tupu"])


def _head(armature, body) -> None:
    tree = head.body_tree(body)
    bm = bmesh.new()
    head.hair_cap(bm, tree, 0, low=0.03, hair=HAIR)
    head.straight_cut(bm, tree, 0, -0.15, 0.048, HAIR)
    head.band(bm, tree, head.HEAD_CENTRE.z + head.BAND_Z + 0.004, 0.009, 1, tilt=-0.08, hair=HAIR)
    garment_common.skin_rigid(kit_common.new_object("Hair", bm, ["hair", "vincha"]), armature, "Head")
    locks = _locks()
    _follow_down(locks, armature)
    face = head.build(body, FACE)
    garment_common.skin_from_body(face, body, armature)


def _locks():
    """The loose hair below the neck: a fall over each shoulder and one down the back, until
    the load covers it."""
    bm = bmesh.new()
    front = [((0.07, -0.02, 1.61), 0.028), ((0.072, -0.062, 1.55), 0.032), ((0.078, -0.128, 1.485), 0.036), ((0.084, -0.182, 1.39), 0.038), ((0.084, -0.19, 1.26), 0.032), ((0.08, -0.182, 1.16), 0.01)]
    back = [((0.0, 0.125, 1.6), 0.085), ((0.0, 0.155, 1.53), 0.1), ((0.0, 0.225, 1.45), 0.105), ((0.0, 0.25, 1.34), 0.1)]
    for path, side in ((front, 1.0), (front, -1.0), (back, 0.0)):
        rows = []
        for i, ((x, y, z), half) in enumerate(path):
            if side:
                # Flat over the shoulder: its width runs across, bulging in the middle.
                points = [(-half, 0.006), (0.0, -0.014), (half, 0.006)]
                rows.append([bm.verts.new((side * x + dx, y + dy - (0.012 if i > 1 else 0.0), z)) for dx, dy in points])
            else:
                points = [(-half, -0.02), (-half * 0.4, 0.01), (half * 0.4, 0.01), (half, -0.02)]
                rows.append([bm.verts.new((dx, y + dy, z)) for dx, dy in points])
        for a, b in zip(rows, rows[1:]):
            for i in range(len(a) - 1):
                f = bm.faces.new([a[i], a[i + 1], b[i + 1], b[i]])
                f.normal_update()
                if f.normal.dot(f.calc_center_median() - Vector((0.0, 0.03, 1.4))) < 0.0:
                    f.normal_flip()
    return clothes.solid(kit_common.new_object("Locks", bm, ["hair"]))


def _follow_down(obj, armature) -> None:
    """From the head at the top to the chest at the ends, so they turn with both."""
    top, chest = obj.vertex_groups.new(name="Head"), obj.vertex_groups.new(name="spine_03")
    for v in obj.data.vertices:
        t = max(0.0, min(1.0, (v.co.z - 1.46) / 0.13))
        top.add([v.index], t, "REPLACE")
        chest.add([v.index], 1.0 - t, "REPLACE")
    garment_common.bind(obj, armature)
