"""The people of the game (F15): who each one is and what they wear, and how they are put
together (human.py, drape.py, hair.py, wardrobe.py) and exported.

    blender --background --factory-startup --python tools/blender/build_person.py -- <name>...

Clothes, colours and heads are those the developer approved in F12-F14; their sources are in
docs/HISTORICAL_REFERENCES.md. Colours are not here: each part of a garment has a name, and
the character's GarmentLook (.tres) gives it its colour.
"""

import math
import os
from dataclasses import dataclass, field

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

import drape
import garment_common
import hair
import head
import headdress
import human
import tufts
import wardrobe

OUT_DIR = os.path.join("assets", "characters", "people")
TOP = 1.52
# Where build_people.py puts the eyes in the skin, in shares of the texture.
EYES = (0.28, 0.28, 0.16)
# How far the skin sinks under the shirt, by the shoulders.
SHOULDER_IN = 0.016
# A mantle that hangs well reaches no further to the sides than this, under the shoulders.
MANTLE_REACH = 0.28
# And covers the shoulders at least this far out.
MANTLE_SHOULDERS = 0.265
# What each part is made of, for the shader: wool unless said.
WOOL, METAL, SMOOTH = 0, 1, 2
MADE_OF = {"ear_spool": METAL, "plaque": METAL, "tupu": METAL, "hide": SMOOTH, "feather": SMOOTH, "feather_tip": SMOOTH}


@dataclass
class Look:
    body: human.Person
    # How the hair is cut (tufts.py): None, cropped; else how far down it falls.
    cut: list | None = field(default_factory=lambda: tufts.STRAIGHT)
    thick: float = 0.012
    # Parted in the middle and long, with no band to hold it (tufts.parted).
    parted: bool = False
    # A hat that hides the crown.
    hat: bool = False
    # Upper edge of the band over the eyes: where the hair of the crown begins.
    band_top: float = 0.09
    # Heights of the unku's hem and half its breadth.
    hem: float = 0.56
    width: float = 0.3
    pattern: str = "plain"  # plain, tocapu, bands
    names: list = field(default_factory=lambda: ["unku", "unku_band"])
    sash: tuple | None = None  # (low, high, names, stripes)
    manta: bool = False
    closed: bool = False
    wrap: bool = False
    long: bool = False  # a woman's anacu, to the feet, under a lliclla
    load: bool = False
    shield: bool = False
    bag: bool = False
    spools: bool = False
    braids: bool = False
    tupu: bool = False
    # Adds the band, hat or feathers: (bm, tree, hair thickness) -> names of its materials.
    headdress: object = None
    skin_tris: int = 5200
    step: float = 0.03


def _person(**kw) -> human.Person:
    return human.Person(**kw)


def _face(**features) -> dict:
    """Features by short name; those of the eyes and cheeks go on both sides."""
    out = {"nose/nose-hump-incr": 0.35, "nose/nose-scale-horiz-incr": 0.25, "cheek/l-cheek-bones-incr": 0.4, "cheek/r-cheek-bones-incr": 0.4}
    for name, value in features.items():
        part, target = name.split("__")
        target = target.replace("_", "-")
        if part in ("eyes", "cheek"):
            for side in ("l", "r"):
                out["%s/%s-%s" % (part, side, target)] = value
        else:
            out["%s/%s" % (part, target)] = value
    return out


# --- Headdresses ----------------------------------------------------------------------------


def llautu(turns: list, tube: float = 0.0062):
    """Turns of braid stacked on the forehead (Garcilaso, I-XXII), as names, bottom up."""

    def add(bm, tree, thick: float) -> list:
        names = list(dict.fromkeys(turns))
        z = headdress.BASE_Z
        for i, name in enumerate(turns):
            _cord(bm, tree, z - 0.009 + 0.0113 * i, tube, names.index(name), thick, -0.08)
        return names

    return add


def _cord(bm, tree, z: float, tube: float, material: int, thick: float, tilt: float) -> None:
    """A twisted cord round the head: finer than head.band, its strands winding."""
    count, sides = 56, 7
    rows = []
    far = []
    for i in range(count):
        a = 2.0 * math.pi * i / count
        out = Vector((math.cos(a), math.sin(a), 0.0))
        zi = z + tilt * max(math.sin(a), 0.0) * 0.15
        centre = Vector((0.0, head.HEAD_CENTRE.y, zi))
        far.append((centre, out, drape.ray(tree, centre, out, 0.09) + thick * 0.8 + tube * 0.2))
    reach = np.array([f[2] for f in far])
    reach = np.maximum(reach, (np.roll(reach, 1) + np.roll(reach, -1)) / 2)
    for i, (centre, out, _d) in enumerate(far):
        row = []
        for j in range(sides):
            b = 2.0 * math.pi * j / sides
            k = 1.0 + 0.16 * math.cos(2.0 * b + i * 1.6)
            off = out * (math.cos(b) * tube * k) + Vector((0.0, 0.0, math.sin(b) * tube * k))
            row.append(bm.verts.new(centre + out * reach[i] + off))
        rows.append(row)
    for i in range(count):
        for j in range(sides):
            n, m = (i + 1) % count, (j + 1) % sides
            bm.faces.new([rows[i][j], rows[n][j], rows[n][m], rows[i][m]]).material_index = material


def _chanka_band(bm, tree, thick: float) -> list:
    z = headdress.BASE_Z
    for i in range(3):
        _cord(bm, tree, z - 0.012 + 0.0125 * i, 0.0072, 0, thick, -0.12)
    _cord(bm, tree, z + 0.026, 0.0066, 1, thick, -0.12)
    return ["cord", "cord_accent"]


def _turban(bm, tree, thick: float) -> list:
    for z, tube, tilt, m in ((-0.004, 0.017, -0.12, 0), (0.014, 0.018, 0.05, 1), (0.029, 0.017, -0.08, 0), (0.041, 0.014, 0.0, 1)):
        _cord(bm, tree, headdress.BASE_Z + z, tube, m, thick, tilt)
    # The crown, under the turns.
    top = hair.cap(tree, head.HEAD_CENTRE.z, [(0.0, 0.07), (3.15, 0.043)], thick + 0.012, 8, 1)
    verts = [bm.verts.new(p) for p in top.points]
    for f in top.faces:
        try:
            bm.faces.new([verts[i] for i in f]).material_index = 0
        except ValueError:
            pass
    return ["turban", "turban_fold"]


def _tall_hat(bm, tree, thick: float) -> list:
    headdress.tall_hat(bm, tree, 0, 1, 2, thick)
    return ["hat", "hat_band", "plaque"]


def _feathers(bm, tree, thick: float) -> list:
    llautu(["llautu"] * 3, 0.007)(bm, tree, thick)
    headdress.feathers(bm, tree, 1, 2, thick)
    return ["llautu", "feather", "feather_tip"]


# --- Who they are ---------------------------------------------------------------------------

INCA_BAND = ["llautu", "llautu_2", "llautu_3", "llautu_4"]
BLACK_BAND = llautu(["llautu"] * 3, 0.0068)
TOCAPU = ["unku", "unku_band", "tocapu_1", "tocapu_2", "tocapu_3"]

PEOPLE = {
    # Young, athletic, a clean face.
    "cusi": Look(
        _person(age=0.52, muscle=0.86, weight=0.48, targets=_face(chin__chin_jaw_drop_decr=0.2, chin__chin_width_incr=0.25, eyes__eye_height2_incr=0.25)),
        cut=None, thick=0.009, pattern="tocapu", names=TOCAPU, spools=True, headdress=llautu(INCA_BAND),
        skin_tris=7000, step=0.0225,
    ),
    # His brother the heir: softer, heavier, with the heir's own band.
    "urco": Look(
        _person(age=0.56, muscle=0.45, weight=0.72, targets=_face(head__head_fat_incr=0.6, mouth__mouth_lowerlip_volume_incr=0.5, chin__chin_prominent_decr=0.4)),
        cut=None, thick=0.009, pattern="tocapu", names=TOCAPU, spools=True, headdress=llautu(INCA_BAND), hem=0.5, width=0.315,
    ),
    "viracocha": Look(
        _person(age=0.88, muscle=0.42, weight=0.56, targets=_face(head__head_age_incr=0.5, nose__nose_hump_incr=0.8, eyes__eye_bag_incr=0.6)),
        cut=None, thick=0.01, hem=0.4, width=0.315, pattern="bands", names=["unku", "unku_band", "waist_1", "waist_2"],
        wrap=True, spools=True, headdress=llautu(INCA_BAND),
    ),
    # Lean and tall, a strategist past his prime.
    "apo_mayta": Look(
        _person(age=0.74, muscle=0.55, weight=0.3, targets=_face(cheek__cheek_volume_decr=0.6, nose__nose_scale_vert_incr=0.5, forehead__forehead_scale_vert_incr=0.3)),
        cut=None, thick=0.009, hem=0.42, pattern="bands", names=["unku", "unku_band", "waist_1", "waist_2"],
        wrap=True, spools=True, headdress=llautu(INCA_BAND),
    ),
    # A broad veteran.
    "vicaquirao": Look(
        _person(age=0.78, muscle=0.9, weight=0.66, targets=_face(chin__chin_width_incr=0.6, nose__nose_width2_incr=0.5, nose__nose_scale_horiz_incr=0.5, eyes__eye_bag_incr=0.4)),
        cut=tufts.MID_EAR, thick=0.014, manta=True, headdress=llautu(["llautu"] * 4), width=0.315,
    ),
    "chanca": Look(
        _person(age=0.6, muscle=0.88, weight=0.52, race={"asian": 0.66, "caucasian": 0.14, "african": 0.2}, targets=_face(nose__nose_width2_incr=0.6, chin__chin_width_incr=0.4, cheek__cheek_volume_decr=0.3)),
        cut=tufts.LONG, thick=0.012, braids=True, headdress=_chanka_band,
    ),
    # Two more warriors, so that a party is not the same man three times. What they wear is
    # what the first does, and the mantle Cieza gives them (HISTORICAL_REFERENCES.md).
    "chanca_joven": Look(
        _person(age=0.5, muscle=0.72, weight=0.38, race={"asian": 0.78, "caucasian": 0.1, "african": 0.12}, targets=_face(
            head__head_oval=0.8, nose__nose_hump_incr=0.0, nose__nose_width2_incr=0.3, chin__chin_width_decr=0.4, eyes__eye_scale_incr=0.3,
            mouth__mouth_lowerlip_volume_incr=0.5, eyebrows__eyebrows_trans_up=0.4)),
        cut=tufts.LONG, thick=0.012, braids=True, headdress=_chanka_band, pattern="bands", names=["unku", "unku_band", "waist_1", "waist_2"], hem=0.6,
    ),
    "chanca_mayor": Look(
        _person(age=0.8, muscle=0.8, weight=0.56, race={"asian": 0.66, "caucasian": 0.14, "african": 0.2}, targets=_face(
            head__head_rectangular=0.8, nose__nose_hump_incr=1.0, nose__nose_scale_vert_incr=0.5, chin__chin_width_incr=0.7, cheek__cheek_volume_decr=0.8,
            eyes__eye_bag_incr=0.7, mouth__mouth_laugh_lines_in=0.7, mouth__mouth_angles_down=0.4)),
        cut=tufts.LONG, thick=0.012, braids=True, headdress=_chanka_band, manta=True, hem=0.52, width=0.31, skin_tris=4600, step=0.034,
    ),
    "comunero": Look(
        # Round and broad, with an easy brow.
        _person(age=0.6, muscle=0.6, weight=0.6, targets=_face(
            head__head_round=0.8, nose__nose_hump_incr=0.0, nose__nose_width2_incr=0.8, nose__nose_volume_incr=0.4, mouth__mouth_lowerlip_volume_incr=0.7,
            mouth__mouth_upperlip_volume_incr=0.5, cheek__cheek_volume_incr=0.6, eyebrows__eyebrows_trans_up=0.7, eyebrows__eyebrows_angle_up=0.5)),
        thick=0.013, manta=True, headdress=BLACK_BAND, skin_tris=4400, step=0.036,
    ),
    "armado": Look(
        # Young, long-faced and sharp-nosed.
        _person(age=0.51, muscle=0.74, weight=0.4, targets=_face(
            head__head_oval=0.9, head__head_scale_vert_incr=0.4, nose__nose_hump_incr=0.9, nose__nose_scale_vert_incr=0.4, nose__nose_width1_decr=0.4,
            chin__chin_prominent_incr=0.6, chin__chin_width_decr=0.6, eyes__eye_scale_incr=0.35, eyebrows__eyebrows_trans_up=0.3)),
        thick=0.013, headdress=BLACK_BAND, skin_tris=4400, step=0.036,
    ),
    "leal": Look(
        # Square, heavy-browed, with a nose that has been broken.
        _person(age=0.68, muscle=0.88, weight=0.58, targets=_face(
            head__head_square=0.9, chin__chin_width_incr=0.9, chin__chin_height_incr=0.4, chin__chin_cleft_incr=0.6, nose__nose_width1_incr=0.7,
            nose__nose_curve_concave=0.4, nose__nose_scale_vert_decr=0.3, mouth__mouth_scale_horiz_incr=0.6, eyes__eye_height2_decr=0.4)),
        thick=0.013, headdress=BLACK_BAND, shield=True, sash=(0.98, 1.06, ["sash"], 1), skin_tris=4400, step=0.036,
    ),
    "anciano": Look(
        _person(age=0.97, muscle=0.34, weight=0.36, targets=_face(head__head_age_incr=0.7, cheek__cheek_volume_decr=0.5, eyes__eye_bag_incr=0.6)),
        cut=tufts.ELDER, thick=0.013, manta=True, closed=True, headdress=BLACK_BAND, skin_tris=4400, step=0.036,
    ),
    "refugiado": Look(
        # Gaunt and tired.
        _person(age=0.76, muscle=0.45, weight=0.3, targets=_face(
            head__head_invertedtriangular=0.7, head__head_scale_vert_incr=0.3, cheek__cheek_volume_decr=1.0, cheek__cheek_inner_decr=0.7, eyes__eye_bag_incr=0.9,
            nose__nose_scale_vert_incr=0.6, nose__nose_point_down=0.5, mouth__mouth_laugh_lines_in=0.8, mouth__mouth_angles_down=0.5, eyebrows__eyebrows_angle_up=0.9,
            eyebrows__eyebrows_trans_up=0.4)),
        thick=0.013, load=True, headdress=BLACK_BAND, skin_tris=4400, step=0.036,
    ),
    "refugiada": Look(
        _person(gender=0.0, age=0.56, muscle=0.45, weight=0.5, targets={"cheek/l-cheek-bones-incr": 0.3, "cheek/r-cheek-bones-incr": 0.3, "nose/nose-scale-horiz-incr": 0.2}),
        cut=tufts.LONG, thick=0.012, hem=0.16, width=0.3, names=["anacu", "anacu_band"], long=True, load=True, tupu=True,
        sash=(0.99, 1.09, ["chumpi", "chumpi_stripe"], 5), headdress=llautu(["vincha"], 0.0085), band_top=0.066, skin_tris=4600, step=0.034,
    ),
    "curaca_valle": Look(
        _person(age=0.84, muscle=0.5, weight=0.86, targets=_face(head__head_fat_incr=0.7, nose__nose_volume_incr=0.5, nose__nose_width2_incr=0.5)),
        cut=tufts.MID_EAR, thick=0.013, hem=0.47, width=0.335, manta=True, bag=True, sash=(0.98, 1.05, ["waist"], 1), headdress=_turban, hat=True,
    ),
    "curaca_quilescachis": Look(
        _person(age=0.72, muscle=0.66, weight=0.42, targets=_face(nose__nose_hump_incr=0.9, nose__nose_scale_vert_incr=0.3, chin__chin_prominent_incr=0.4, cheek__cheek_volume_decr=0.5)),
        cut=tufts.MID_EAR, thick=0.013, sash=(0.98, 1.05, ["waist"], 1), headdress=_tall_hat, hat=True,
    ),
    "curaca_camino": Look(
        _person(age=0.5, muscle=0.6, weight=0.44, targets=_face(nose__nose_width2_incr=0.3, eyes__eye_height2_incr=0.3)),
        cut=tufts.MID_EAR, thick=0.013, sash=(0.98, 1.05, ["waist"], 1), headdress=_feathers,
    ),
    # The figure of light of Susurpuquio (SpringVision). Who it is is never said (GDD §3.3):
    # a tunic to the feet, a mantle and loose hair; no headdress, ear spools nor emblem.
    "figura": Look(
        _person(gender=0.62, age=0.62, muscle=0.5, weight=0.42, targets=_face(head__head_oval=0.5, nose__nose_scale_vert_incr=0.3, cheek__cheek_volume_decr=0.3, mouth__mouth_angles_up=0.35, eyebrows__eyebrows_angle_up=0.8, eyebrows__eyebrows_trans_up=0.4)),
        parted=True, hem=0.1, width=0.3, long=True, skin_tris=7000, step=0.026,
    ),
}


# --- Putting them together ------------------------------------------------------------------


def build(name: str) -> None:
    look = PEOPLE[name]
    armature, mannequin = garment_common.load_mannequin()
    who = human.Human(look.body, armature)
    bpy.data.objects.remove(mannequin, do_unlink=True)
    clothes, worn = _dress(look, who)
    pose = drape.standing(who)
    garments = [(c, human.unskin(c.points, c.weights, pose)) for c in clothes + worn]
    strands, ornaments = _head(look, who, clothes, pose)
    _skin(look, who, armature, clothes[0])
    _join("Garments", garments + [(o, getattr(o, "rest", o.points)) for o in ornaments], who, armature)
    _join("Hair", [(s, getattr(s, "rest", s.points)) for s in strands], who, armature)


def _dress(look: Look, who: human.Human) -> tuple:
    """The draped cloths and what goes over them."""
    kind_at = {"plain": _plain, "tocapu": _tocapu, "bands": _bands}[look.pattern](look)
    base = drape.unku(look.width, look.hem, TOP, look.step, kind_at)
    base.names = look.names
    ridge, held = drape.collar(base, 0.1)
    drape.rest_on(base, who, [], ridge, 0.007)
    drape.drape(base, who, [], held)
    drape.round_off(base)
    if look.sash:
        drape.cinch(base, who, (look.sash[0] + look.sash[1]) * 0.5, 0.018)
    if look.long:
        drape.long_skirt(base, 0.86, 0.235, 0.215)
    else:
        drape.swing(base, 0.035)
    drape.follow_body(base, who, 0.17, look.long)
    clothes, worn = [base], []
    surface = wardrobe.Surface(who, clothes)
    if look.sash:
        low, high, names, stripes = look.sash
        band = wardrobe.sash(surface, low, high, names, stripes)
        drape.follow(band, base)
        worn.append(band)
    if look.bag:
        for part in wardrobe.bag(surface, ["bag", "bag_band"]):
            drape.follow(part, base)
            worn.append(part)
    if look.shield:
        worn += [_rigid(wardrobe.shield(surface), who, "spine_02")]
        band = wardrobe.strap(surface, "hide")
        drape.follow(band, base)
        worn.append(band)
    if look.wrap:
        clothes.append(_wrap(surface, who, clothes))
    if look.manta or look.long:
        clothes.append(_mantle(look, who, clothes, surface))
        if look.closed:
            front = wardrobe.lapels(surface, ["manta", "manta_band"])
            drape.follow(front, base)
            clothes.append(front)
        surface = wardrobe.Surface(who, clothes)
    if look.manta:
        at = surface.at(math.radians(270.0), 1.42, 0.004)
        worn += [_rigid(wardrobe.knot(at, 0.027, "manta"), who, "spine_03")]
    if look.tupu:
        worn += [_rigid(wardrobe.tupu(surface.at(math.radians(270.0), 1.42, 0.004)), who, "spine_03")]
    if look.load:
        pack, ties = wardrobe.bundle(surface, ["qepi", "qepi_band"], 1.32)
        worn.append(_rigid(pack, who, "spine_02"))
        for tie in ties:
            drape.follow(tie, clothes[-1])
            worn.append(tie)
    return clothes, worn


def _plain(look: Look):
    return lambda _x, z: 1 if z < look.hem + 0.055 else 0


def _bands(look: Look):
    return lambda _x, z: 1 if z < look.hem + 0.055 else 2 if 0.96 < z < 1.01 else 3 if 1.01 < z < 1.06 else 0


def _tocapu(look: Look):
    """A band of squares at the waist, each with its own small stepped figure."""
    cell = look.step * 2.0
    low = look.hem + round((0.97 - look.hem) / look.step) * look.step

    def kind(x: float, z: float) -> int:
        if z < look.hem + 0.05:
            return 1
        if not low < z < low + cell * 3.0:
            return 0
        col, row = math.floor((x + look.width) / cell), math.floor((z - low) / cell)
        ground = (col + row * 2) % 3
        if (col + row) % 2:
            return 2 + ground
        # Every other square is quartered in two colours.
        half = (math.floor((x + look.width) / look.step) + math.floor((z - low) / look.step)) % 2
        return 2 + (ground + half) % 3

    return kind


def _mantle(look: Look, who, clothes: list, surface) -> "drape.Cloth":
    """The simulation is touchy: now and then the same mantle catches on an elbow or slips off
    a shoulder. So it is opened more or less until it falls well, and the best one stays."""
    best, least = None, math.inf
    for fan in (46.0, 44.0, 48.0, 54.0, 45.0, 47.0, 51.0):
        cloth = _fall(look, who, clothes, surface, fan)
        x, z = cloth.points[:, 0], cloth.points[:, 2]
        high = x[z > 1.36]
        wrong = max(0.0, float(np.abs(x[z < 1.3]).max()) - MANTLE_REACH)
        wrong += 3.0 * max(0.0, MANTLE_SHOULDERS - float(min(high.max(), -high.min())))
        if wrong < least:
            best, least = cloth, wrong
        if wrong == 0.0:
            break
    drape.follow_body(best, who, 0.0, look.long)
    return best


def _fall(look: Look, who, clothes: list, surface, fan: float) -> "drape.Cloth":
    at = surface.at(math.radians(270.0), 1.42, 0.012)
    cloth, held = drape.mantle(1.1 if look.long else 0.92, look.step * 1.1, at, 0.05, fan)
    cloth.names = ["lliclla", "lliclla_band"] if look.long else ["manta", "manta_band"]
    drape.rest_on(cloth, who, clothes, [i for i in held if abs(cloth.points[i, 0]) > 0.05 or cloth.points[i, 1] > 0.0], 0.012, 1.0)
    drape.drape(cloth, who, clothes, held, arms=False)
    drape.round_off(cloth, 2)
    drape.behind_arms(cloth)
    return cloth


def _wrap(surface, who, clothes: list) -> "drape.Cloth":
    """A mantle wrapped under the right arm, its corners tied on the left shoulder (Cobo,
    XIV-II), open down the left side."""
    cols, rows, points, faces, kinds, pattern = 44, 20, [], [], [], []
    for r in range(rows + 1):
        t = r / rows
        for c in range(cols + 1):
            a = math.radians(26.0 + 308.0 * c / cols)
            across = 0.5 - 0.5 * math.cos(a)
            top = 1.475 - 0.23 * across**0.8
            low = 0.68 - 0.12 * (0.5 + 0.5 * math.sin(a))
            z = top + (low - top) * t
            points.append(surface.at(a, z, 0.02 + 0.03 * t))
            pattern.append((c / cols * 1.15, z))
    for r in range(rows):
        for c in range(cols):
            i = r * (cols + 1) + c
            faces.append([i, i + 1, i + cols + 2, i + cols + 1])
            kinds.append(1 if r >= rows - 2 else 0)
    cloth = drape.Cloth(points, faces, kinds, pattern)
    cloth.names = ["manta", "manta_band"]
    held = list(range(cols + 1))
    # The two corners go up over the shoulder, where they are tied.
    tops = [t.ray_cast(Vector((0.13, 0.02, 1.7)), Vector((0, 0, -1)), 0.5)[0] for t in surface.trees]
    tie = Vector((0.13, 0.02, max(h.z for h in tops if h is not None) + 0.02))
    for c in range(cols + 1):
        near = max(0.0, 1.0 - min(c, cols - c) / 4.0)
        for r in range(5):
            i = r * (cols + 1) + c
            cloth.points[i] += (np.array(tie) - cloth.points[i]) * near * (1.0 - r / 5.0) ** 1.5
    drape.drape(cloth, who, clothes, held, arms=False)
    drape.follow_body(cloth, who)
    return cloth


def _rigid(part, who, bone: str):
    part.weights = np.zeros((len(part.points), len(who.bones)))
    part.weights[:, who.bones.index(bone)] = 1.0
    return part


def _head(look: Look, who: human.Human, clothes: list, pose: np.ndarray) -> tuple:
    """Hair and brows; and the headdress and ear spools. In the rest pose, but for what falls
    over the clothes, which hangs in the standing one and has its `rest` apart."""
    brows = who.fit_piece(human.find_asset("eyebrows", "eyebrow001", "*.mhclo"))
    eyes = who.fit_piece(human.find_asset("eyes", "low-poly", "*.mhclo"))
    eye_z = float(eyes["rest"][:, 2].mean())
    body_faces = [f for f, _uv in who.base["groups"]["body"]]
    skull = [f for f in body_faces if min(who.weights[v, who.bones.index("Head")] for v in f) > 0.3]
    tree = BVHTree.FromPolygons([Vector(p) for p in who.rest], skull)
    head.HEAD_CENTRE = Vector((0.0, 0.018, eye_z))
    head.SKULL_ORIGIN = Vector((0.0, 0.0, eye_z - 0.01))
    headdress.BASE_Z = eye_z + 0.062
    if look.parted:
        strands = tufts.parted(tree, eye_z)
    elif look.cut is None:
        strands = tufts.cropped(tree, eye_z)
    else:
        strands = tufts.combed(tree, eye_z, look.thick, look.cut, look.hat, look.band_top)
    lie = _lying(who, clothes)
    if look.long:
        # Parted, what falls in front already comes down from the temples.
        paths = _loose(eye_z)[6:] if look.parted else _loose(eye_z)
        strands.append(tufts.loose(tree, eye_z, paths, lie))
    ornaments = []
    hanging = strands[-1:] if look.long else []
    if look.braids:
        for i, (path, facing, front) in enumerate(_braids(eye_z, lie)):
            strands.append(hair.braid(path, facing, 0.0105, i * 0.9))
            ornaments.append(wardrobe.named(_tie(drape.resample(path, 21), facing[-1], front), ["hair_cord"]))
            hanging += [strands[-1], ornaments[-1]]
    if look.headdress:
        bm = bmesh.new()
        names = look.headdress(bm, tree, look.thick)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        ornaments.append(wardrobe.named(bm, names))
    if look.spools:
        lobes = who.rest[np.unique([v for f in skull for v in f])]
        for side in (1.0, -1.0):
            ear = lobes[(np.abs(lobes[:, 2] - (eye_z - 0.032)) < 0.008)]
            tip = ear[np.argmax(ear[:, 0] * side)]
            ornaments.append(wardrobe.ear_spool(tree, Vector((tip[0] + side * 0.004, tip[1] - 0.004, eye_z - 0.044)), side))
    chest = 1.47
    for part in strands + ornaments:
        _rigid(part, who, "Head")
        if part.names[0] == "hair" and (look.long or look.braids) or part in hanging:
            # What hangs below the chin goes with the chest little by little.
            low = np.clip((part.points[:, 2] - chest) / (eye_z - 0.09 - chest), 0.0, 1.0)
            part.weights[:, who.bones.index("Head")] = low
            part.weights[:, who.bones.index("spine_03")] = 1.0 - low
        if part in hanging:
            # And with the clothes it lies on, so that they do not come through.
            under = drape.Cloth(part.points, part.faces, part.kinds, part.pattern)
            nearest = [np.linalg.norm(part.points[:, None] - c.points[None], axis=2).min(axis=1) for c in clothes]
            own = np.zeros_like(part.weights)
            for c, d in zip(clothes, nearest):
                drape.follow(under, c)
                own += under.weights * (d <= np.min(nearest, axis=0))[:, None]
            own /= np.maximum(own.sum(axis=1, keepdims=True), 1e-9)
            head_ = np.zeros_like(own)
            head_[:, who.bones.index("Head")] = 1.0
            part.weights = human.prune(head_ * low[:, None] + own * (1.0 - low[:, None]))
            part.rest = human.unskin(part.points, part.weights, pose)
    strands.append(_brows(brows, who))
    return strands, ornaments


def _brows(piece: dict, who) -> "drape.Cloth":
    faces, points, uvs = [], [], []
    for group in piece["groups"].values():
        for face, uv in group:
            faces.append(list(range(len(points), len(points) + len(face))))
            points += [piece["rest"][v] + np.array([0.0, -0.0012, 0.0]) for v in face]
            uvs += [(0.75 + 0.25 * piece["vt"][t][0], 0.75 + 0.25 * piece["vt"][t][1]) for t in uv]
    out = drape.Cloth(points, faces, [0] * len(faces), uvs)
    out.names = ["brow"]
    return _rigid(out, who, "Head")


def _loose(eye: float) -> list:
    """Very long hair, loose: over each shoulder and down the back."""
    out = []
    for side in (1.0, -1.0):
        for k in range(3):
            x = 0.062 + 0.012 * k
            path = [((side * (x + 0.012), 0.012 + 0.02 * k, eye - 0.06), 0.016), ((side * (x + 0.012), -0.05, 1.54), 0.026), ((side * (x + 0.006), -0.128, 1.47), 0.028),
                    ((side * (x + 0.004 - 0.01 * k), -0.168, 1.38), 0.027), ((side * (x - 0.004), -0.176, 1.24), 0.022), ((side * (x - 0.012), -0.17, 1.12 + 0.03 * k), 0.012)]
            out.append((path, (side * 0.25, -1.0, 0.2)))
    for x in (-0.045, 0.0, 0.045):
        path = [((x, 0.098, eye - 0.05), 0.022), ((x * 1.1, 0.125, 1.54), 0.032), ((x * 1.2, 0.17, 1.45), 0.038), ((x * 1.2, 0.2, 1.3), 0.036)]
        out.append((path, (0.0, 1.0, 0.0)))
    return out


def _lying(who, clothes: list):
    """A function that brings a point out over the clothes, before or behind."""
    surface = wardrobe.Surface(who, clothes)

    def lie(p: Vector, facing: Vector, off: float) -> Vector:
        way = 1.0 if facing.y > 0.0 else -1.0
        if p.z > 1.56:
            return p
        origin = Vector((p.x, 0.02, p.z))
        reach = max(drape.ray(t, origin, Vector((0.0, way, 0.0)), 0.0) for t in surface.trees)
        y = 0.02 + way * (reach + off)
        return Vector((p.x, max(p.y, y) if way > 0.0 else min(p.y, y), p.z))

    return lie


def _braids(eye: float, lie) -> list:
    """Two plaits in front of each ear and four down the back: the path of each, which way it
    faces along it, and whether it falls in front."""
    plans = []
    for side in (1.0, -1.0):
        for x, y, z in ((0.0, -0.052, 1.37), (0.02, -0.03, 1.33)):
            plans.append(([(side * 0.078, y, eye + 0.02), (side * 0.086, y - 0.004, eye - 0.08), (side * (0.088 + x), y - 0.02, 1.55), (side * (0.084 + x), y - 0.04, z)], -1.0))
    for x, z in ((-0.058, 1.31), (-0.02, 1.26), (0.021, 1.28), (0.057, 1.33)):
        plans.append(([(x, 0.078, eye - 0.06), (x * 1.1, 0.106, eye - 0.15), (x * 1.3, 0.12, z)], 1.0))
    out = []
    for path, way in plans:
        line, last = [], None
        for p in drape.resample([Vector(p) for p in path], 14):
            q = lie(p, Vector((0.0, way, 0.0)), 0.009)
            # Once out it hangs plumb: it does not follow the cloth back in.
            if last is not None and p.z < 1.5:
                q.y = max(q.y, last - 0.004) if way > 0.0 else min(q.y, last + 0.004)
            last = q.y
            line.append(q)
        # The corners rounded off.
        for _ in range(2):
            line = [line[0]] + [a * 0.25 + b * 0.5 + c * 0.25 for a, b, c in zip(line, line[1:], line[2:])] + [line[-1]]
        facing = []
        for i, p in enumerate(line):
            aside = Vector((math.copysign(1.0, p.x), 0.0, 0.0))
            back = Vector((0.0, way, 0.0))
            facing.append(aside if way < 0.0 and p.z > 1.55 else back)
        out.append((line, facing, way < 0.0))
    return out


def _tie(line: list, facing: Vector, front: bool) -> "bmesh.types.BMesh":
    """Wool wound round the end of a plait; the cords of those in front hang loose below the
    chin (Cieza, HISTORICAL_REFERENCES.md)."""
    bm = bmesh.new()

    def tube(path: list, sizes: list, sides: int) -> None:
        rings = []
        for r, p in enumerate(path):
            down = (path[min(r + 1, len(path) - 1)] - path[max(r - 1, 0)]).normalized()
            across = down.cross(facing).normalized()
            out = across.cross(down).normalized()
            rings.append([bm.verts.new(p + (across * math.cos(a) + out * math.sin(a)) * sizes[r]) for a in (2.0 * math.pi * s / sides for s in range(sides))])
        for a, b in zip(rings, rings[1:]):
            for s in range(sides):
                bm.faces.new([a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]])

    top, low = line[17], line[19]
    # Three turns.
    turns = [top.lerp(low, r / 6) for r in range(7)]
    tube(turns, [0.0072 if r % 2 == 0 else 0.0092 for r in range(7)], 6)
    if front:
        for side in (-1.0, 1.0):
            loose = [low + Vector((side * (0.003 + 0.008 * t), facing.y * 0.004, -0.075 * t * (1.0 + 0.15 * side))) for t in (0.0, 0.3, 0.65, 1.0)]
            tube(loose, [0.0032, 0.003, 0.003, 0.0042], 4)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return bm


# --- Meshes ---------------------------------------------------------------------------------


def _under_the_shirt(at: np.ndarray, normals: np.ndarray, shirt) -> np.ndarray:
    """How well the shirt covers each point of the skin: 0, bare; 1, well inside it."""
    tree = BVHTree.FromPolygons([Vector(p) for p in shirt.points], shirt.faces)
    covered = np.zeros(len(at))
    for i in np.nonzero(at[:, 2] > 1.22)[0]:
        ways = [Vector(normals[i]), (Vector(normals[i]) + Vector((math.copysign(0.7, at[i, 0]), 0.0, 0.0))).normalized()]
        covered[i] = all(tree.ray_cast(Vector(at[i]) - w * 0.02, w, 0.09)[0] is not None for w in ways)
    return covered


def _normals(points: np.ndarray, faces: list) -> np.ndarray:
    out = np.zeros_like(points)
    for f in faces:
        n = np.cross(points[f[1]] - points[f[0]], points[f[2]] - points[f[0]])
        out[f] += n
    return out / np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-12)


def _skin(look: Look, who: human.Human, armature, shirt) -> None:
    """The skin nobody's clothes cover, thinned out but for the head and hands, and the eyes."""
    pose = drape.standing(who)
    at = human.skin(who.rest, who.weights, pose)
    limbs = who.weights[:, [i for i, b in enumerate(who.bones) if b.startswith(drape._HANDS + ("upperarm",))]].sum(axis=1)
    hidden = (limbs < 0.05) & (at[:, 2] < 1.3) & (at[:, 2] > look.hem + (0.08 if not look.long else 0.26))
    kept = [(f, uv) for f, uv in who.base["groups"]["body"] if not all(hidden[v] for v in f)]
    used = {int(v): i for i, v in enumerate(np.unique([v for f, _uv in kept for v in f]))}
    order = list(used)
    shown = who.rest.copy()
    if not look.long:
        # The thigh under the skirt, thinner than it is, so it does not come through.
        for side in ("_l", "_r"):
            a, b = (np.array(who.head[bone + side]) for bone in ("thigh", "calf"))
            share = who.weights[:, who.bones.index("thigh" + side)] + who.weights[:, who.bones.index("calf" + side)]
            under = np.clip((at[:, 2] - look.hem + 0.05) / 0.12, 0.0, 1.0) * np.clip(share, 0.0, 1.0)
            along = np.clip(((shown - a) @ (b - a)) / ((b - a) @ (b - a)), 0.0, 1.0)
            axis = a + along[:, None] * (b - a)
            shown += (axis - shown) * (under * 0.26)[:, None]
    # The shoulder too: with the arm up it came out through the shirt.
    faces = [f for f, _uv in who.base["groups"]["body"]]
    covered = _under_the_shirt(at, _normals(at, faces), shirt)
    shown -= _normals(who.rest, faces) * (covered * SHOULDER_IN)[:, None]
    me = bpy.data.meshes.new("Body")
    me.from_pydata([tuple(p) for p in shown[order]], [], [[used[v] for v in f] for f, _uv in kept])
    layer = me.uv_layers.new(name="UVMap")
    layer.data.foreach_set("uv", np.array([who.base["vt"][t] for _f, uv in kept for t in uv]).ravel())
    obj = bpy.data.objects.new("Body", me)
    bpy.context.scene.collection.objects.link(obj)
    _groups(obj, who.weights[order], who.bones)
    _thin(obj, look, who, order)
    # Red: skin. Green: height round the eyes, and blue: how far to the side, on
    # the front of the head, for face paint.
    eye_z = float(who.fit_piece(human.find_asset("eyes", "low-poly", "*.mhclo"))["rest"][:, 2].mean())
    layer = obj.data.color_attributes.new(name="Col", type="FLOAT_COLOR", domain="CORNER")
    for loop in obj.data.loops:
        p = obj.data.vertices[loop.vertex_index].co
        front = min(1.0, 0.3 + abs(p.x) * 5.0) if p.z > eye_z - 0.13 and p.y < 0.02 else 0.0
        layer.data[loop.index].color = (1.0, min(1.0, max(0.0, 0.5 + (p.z - eye_z) * 5.0)), front, 1.0)
    eyes = _eyes(who)
    bpy.ops.object.select_all(action="DESELECT")
    eyes.select_set(True)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.join()
    obj.data.shade_smooth()
    obj.data.materials.clear()
    obj.data.materials.append(bpy.data.materials.new("skin"))
    _blink(obj, who)
    garment_common.bind(obj, armature)


def _blink(obj, who: human.Human) -> None:
    """The shape with both eyes shut. The skin has been thinned out, so each corner moves as
    the ones that were around it; the eyeballs do not."""
    move = who.moved({"expression/units/asian/eye-%s-closure" % side: 1.0 for side in ("left", "right")})
    lids = np.nonzero(np.linalg.norm(move, axis=1) > 1e-5)[0]
    near = KDTree(len(lids))
    for i, v in enumerate(lids):
        near.insert(Vector(who.rest[v]), i)
    near.balance()
    ball = {v for p in obj.data.polygons for v in p.vertices if obj.data.color_attributes["Col"].data[p.loop_start].color[0] < 0.5}
    obj.shape_key_add(name="Basis")
    shut = obj.shape_key_add(name="blink")
    for v in obj.data.vertices:
        if v.index in ball:
            continue
        found = near.find_n(v.co, 4)
        if not found or found[0][2] > 0.004:
            continue
        shares = [1.0 / (d + 1e-5) for _co, _i, d in found]
        step = sum((move[lids[i]] * s for (_co, i, _d), s in zip(found, shares)), np.zeros(3)) / sum(shares)
        shut.data[v.index].co = v.co + Vector(step)


def _thin(obj, look: Look, who: human.Human, order: list) -> None:
    """Fewer triangles where they do not show: each part keeps its own share, the face most."""
    head_share = who.weights[:, who.bones.index("Head")]
    hands = who.weights[:, [i for i, b in enumerate(who.bones) if b.startswith(drape._HANDS[1:])]].sum(axis=1)
    fine = [head_share[v] > 0.5 and who.rest[v, 1] < 0.0 for v in order]
    middling = [not f and (head_share[v] > 0.5 or hands[v] > 0.5) for f, v in zip(fine, order)]
    coarse = [not f and not m for f, m in zip(fine, middling)]
    now = sum(len(p.vertices) - 2 for p in obj.data.polygons)
    k = look.skin_tris / now / 0.32
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    where = {name: obj.vertex_groups.new(name=name) for name in ("fine", "middling", "coarse")}
    for name, marks in (("fine", fine), ("middling", middling), ("coarse", coarse)):
        where[name].add([i for i, m in enumerate(marks) if m], 1.0, "REPLACE")
    for name, keep in (("coarse", 0.2), ("middling", 0.26), ("fine", 0.5)):
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_mode(type="VERT")
        bpy.ops.mesh.select_all(action="DESELECT")
        obj.vertex_groups.active_index = where[name].index
        bpy.ops.object.vertex_group_select()
        bpy.ops.mesh.decimate(ratio=min(1.0, keep * k))
        bpy.ops.object.mode_set(mode="OBJECT")
    for group in where.values():
        obj.vertex_groups.remove(group)


def _eyes(who):
    piece = who.fit_piece(human.find_asset("eyes", "low-poly", "*.mhclo"))
    faces = [f for g in piece["groups"].values() for f in g]
    me = bpy.data.meshes.new("Eyes")
    me.from_pydata([tuple(p) for p in piece["rest"]], [], [f for f, _uv in faces])
    layer = me.uv_layers.new(name="UVMap")
    uv = np.array([piece["vt"][t] for _f, ts in faces for t in ts])
    layer.data.foreach_set("uv", np.stack([EYES[0] + uv[:, 0] * EYES[2], 1.0 - EYES[1] - (1.0 - uv[:, 1]) * EYES[2]], 1).ravel())
    obj = bpy.data.objects.new("Eyes", me)
    bpy.context.scene.collection.objects.link(obj)
    weights = np.zeros((len(piece["rest"]), len(who.bones)))
    weights[:, who.bones.index("Head")] = 1.0
    _groups(obj, weights, who.bones)
    _paint(obj, [(0.0, 0.0, 0.0, 1.0)] * len(me.polygons))
    return obj


def _join(name: str, parts: list, who, armature) -> None:
    """`parts` in one mesh. Red: which of its dyes paints each face; green: what it is made of;
    blue: a coat or a card of hair (tufts.py). Parts with normals of their own keep them."""
    points, faces, colours, uvs, weights, dyes = [], [], [], [], [], []
    for part, rest in parts:
        base = len(points)
        points += [tuple(p) for p in rest]
        weights.append(part.weights)
        for face, kind in zip(part.faces, part.kinds):
            dye = part.names[kind]
            if dye not in dyes:
                dyes.append(dye)
            faces.append([base + v for v in face])
            colours.append(((dyes.index(dye) * 8 + 4) / 255.0, (MADE_OF.get(dye, WOOL) * 64 + 32) / 255.0, getattr(part, "kind", 0.0), 1.0))
            uvs += [tuple(part.pattern[v]) for v in face]
    me = bpy.data.meshes.new(name)
    me.from_pydata(points, [], faces)
    me.uv_layers.new(name="UVMap").data.foreach_set("uv", np.array(uvs).ravel())
    me.shade_smooth()
    if any(hasattr(part, "normals") for part, _rest in parts):
        smooth = [tuple(v.normal) for v in me.vertices]
        own = [n for part, rest in parts for n in getattr(part, "normals", np.full((len(rest), 3), np.nan))]
        me.normals_split_custom_set_from_vertices([s if np.isnan(n[0]) else tuple(n) for s, n in zip(smooth, own)])
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    obj["dyes"] = ",".join(dyes)
    _groups(obj, np.vstack(weights), who.bones)
    _paint(obj, colours)
    me.materials.append(bpy.data.materials.new(name.lower()))
    garment_common.bind(obj, armature)


def _groups(obj, weights: np.ndarray, bones: list) -> None:
    for i, bone in enumerate(bones):
        group = obj.vertex_groups.new(name=bone)
        for v in np.nonzero(weights[:, i] > 1e-4)[0]:
            group.add([int(v)], float(weights[v, i]), "REPLACE")


def _paint(obj, colours: list) -> None:
    layer = obj.data.color_attributes.new(name="Col", type="FLOAT_COLOR", domain="CORNER")
    flat = [c for p, colour in zip(obj.data.polygons, colours) for _ in range(p.loop_total) for c in colour]
    layer.data.foreach_set("color", flat)


def export(path: str) -> None:
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True, export_yup=True, export_skins=True, export_animations=False,
        export_materials="EXPORT", export_extras=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False,
    )
