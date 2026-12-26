"""Clothes that hang by their own weight (F15): Blender's cloth over a standing person.

Everything is draped in the *standing* pose (the arms down, the legs a little apart), the one
characters spend their time in, and taken back to the skeleton's rest pose at the end
(human.unskin). So, standing, the folds are the ones the cloth fell in.

Blender axes: the body faces -Y. `Cloth` carries what the assembly needs of each garment.
"""

import math

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

import human

# How far under the horizontal the arms end up, beyond the base mesh's own 45 degrees.
ARMS_DOWN = math.radians(27.0)
FRAMES = 70
# The clothes fall while the arms come down, between these frames.
LOWERING = (12, 42)
GAP = 0.006
# How much the fold of the shoulders falls towards the arms, beyond the neck.
SLOPE = 0.42


class Cloth:
    """A garment in the standing pose: points, faces, a material index per face, its pattern
    (metres on the flat cloth, for the weave) and, once skinned, its weights."""

    def __init__(self, points, faces, kinds, pattern) -> None:
        self.points = np.asarray(points, dtype=float)
        self.faces = faces
        self.kinds = kinds
        self.pattern = np.asarray(pattern, dtype=float)
        self.weights = None
        # The cloth lying flat: its true measures, whatever shape it starts from.
        self.flat = None


def standing(person: human.Human, share: float = 1.0) -> np.ndarray:
    """Rest -> standing: the base mesh's own pose, its arms lowered `share` of the way."""
    pose = person.natural_pose.copy()
    for side, sign in (("_l", 1.0), ("_r", -1.0)):
        at = person.bones.index("upperarm" + side)
        joint = pose[at] @ np.array([*person.head["upperarm" + side], 1.0])
        turn = np.eye(4)
        turn[:3, :3] = human.about(np.array([0.0, 1.0, 0.0]), sign * ARMS_DOWN * share)
        turn[:3, 3] = joint[:3] - turn[:3, :3] @ joint[:3]
        for i, bone in enumerate(person.bones):
            if bone.endswith(side) and not bone.startswith(("clavicle", "thigh", "calf", "foot", "ball")):
                pose[i] = turn @ pose[i]
    return pose


def unku(width: float, hem: float, top: float, step: float, kind_at, neck: float = 0.1, slot: float = 0.27,
         scoop: float = 0.065) -> Cloth:
    """A sleeveless shirt as it is woven: one long cloth folded at the shoulders, sewn up the
    sides, with a slit for the head and two for the arms. `width` is half its breadth, `hem`
    and `top` heights; the slit is `neck` to each side and dips `scoop` in front. `kind_at(x, z)` gives the material at a point of the flat cloth."""
    cols = max(8, round(width * 2.0 / step))
    rows = max(8, round((top - hem) / step))
    points, pattern, flat, faces, kinds = [], [], [], [], []
    index = {}

    def vert(front: bool, r: int, c: int) -> int:
        x = -width + 2.0 * width * c / cols
        z = hem + (top - hem) * r / rows
        # The upper rows bend: down at the shoulders and, in front, round the neck.
        high = max(0.0, (z - (top - 0.2)) / 0.2)
        fall = SLOPE * max(0.0, abs(x) - neck) if r else 0.0
        if front and abs(x) < neck:
            fall = scoop * (1.0 - (x / neck) ** 2)
        elif abs(x) < neck:
            fall = 0.02 * (1.0 - (x / neck) ** 2)
        sewn = (r == rows and abs(x) > neck) or (c in (0, cols) and z < top - slot)
        key = (front or sewn, r, c)
        if key not in index:
            index[key] = len(points)
            # A tube round the body, as wide as the cloth is, closed towards the shoulders.
            depth = 0.2 * min(1.0, max(0.0, (top - z) / 0.27)) ** 0.75
            if abs(x) <= neck:
                depth = max(depth, 0.09 * (1.0 - (x / neck) ** 2) ** 0.5)
            px, py = _round(width, depth, x)
            z -= fall * high
            points.append((px, 0.02 + (-py if front else py), z))
            pattern.append((x if front else x + 2.0 * width, z))
            flat.append((x, 0.0 if sewn else (-0.002 if front else 0.002), z))
        return index[key]

    for front in (True, False):
        for r in range(rows):
            for c in range(cols):
                x = -width + 2.0 * width * (c + 0.5) / cols
                z = hem + (top - hem) * (r + 0.5) / rows
                quad = [vert(front, r, c), vert(front, r, c + 1), vert(front, r + 1, c + 1), vert(front, r + 1, c)]
                faces.append(quad if front else quad[::-1])
                kinds.append(kind_at(x, z))
    cloth = Cloth(points, faces, kinds, pattern)
    cloth.flat = np.array(flat)
    cloth.fold = {i for (_f, r, _c), i in index.items() if r == rows}
    return cloth


_ROUND: dict = {}


def _round(width: float, depth: float, x: float) -> tuple:
    """Where the point `x` of a cloth `width` to each side falls when it goes round half a
    body `depth` deep, without stretching."""
    key = (round(width, 4), round(depth, 3))
    if key not in _ROUND:
        a = np.linspace(-math.pi / 2, math.pi / 2, 400)
        c, s = np.cos(a), np.sin(a)
        low, high = 0.0, width
        for _ in range(30):
            half = (low + high) / 2
            xs, ys = half * np.sign(s) * np.abs(s) ** 0.8, depth * np.abs(c) ** 0.8
            run = np.concatenate([[0.0], np.cumsum(np.hypot(np.diff(xs), np.diff(ys)))])
            low, high = (half, high) if run[-1] < 2.0 * width else (low, half)
        _ROUND[key] = (run / run[-1], xs, ys)
    run, xs, ys = _ROUND[key]
    t = (x + width) / (2.0 * width)
    return float(np.interp(t, run, xs)), float(np.interp(t, run, ys))


def rest_on(cloth: Cloth, person: human.Human, over: list, picks: list, off: float, arms: float = 0.0) -> None:
    """Moves the vertices `picks` straight down (or up) onto the shoulders, `off` over them,
    with the arms lowered `arms` of the way: they start up and come down with the cloth on."""
    trees = [body_tree(person, share=arms)] + [BVHTree.FromPolygons([Vector(p) for p in o.points], o.faces) for o in over]
    for i in picks:
        x, y, _z = cloth.points[i]
        hits = [t.ray_cast(Vector((x, y, 1.62)), Vector((0.0, 0.0, -1.0)), 0.5)[0] for t in trees]
        tops = [h.z for h in hits if h is not None]
        if tops:
            cloth.points[i, 2] = max(tops) + off


def collar(cloth: Cloth, neck: float = 0.1) -> tuple:
    """The fold over the shoulders, and the part of it by the neck, that holds the garment."""
    ridge = [i for i, p in enumerate(cloth.points) if i in cloth.fold and abs(p[0]) > neck]
    return ridge, [i for i in ridge if abs(cloth.points[i, 0]) < neck + 0.055]


def mantle(length: float, step: float, knot: Vector, band: float, fan: float = 46.0) -> tuple:
    """A mantle over the shoulders, hanging behind the arms, its two top corners at `knot` on
    the chest. Returns the cloth and its top edge, that
    the shoulders and the knot hold. Material 1: its hem."""
    half = [knot, Vector((0.055, -0.175, 1.475)), Vector((0.115, -0.115, 1.535)), Vector((0.14, -0.02, 1.565)),
            Vector((0.12, 0.085, 1.555)), Vector((0.0, 0.135, 1.55))]
    path = half + [Vector((-p.x, p.y, p.z)) for p in reversed(half[:-1])]
    width = sum((b - a).length for a, b in zip(path, path[1:]))
    cols = max(12, round(width / step))
    rows = max(8, round(length / step))
    line = resample(path, cols + 1)
    points, faces, kinds, pattern = [], [], [], []
    for c, p in enumerate(line):
        u = 2.0 * c / cols - 1.0
        # From straight behind (the middle) to the sides (the corners), never over the arms.
        a = math.radians(90.0) - u * math.radians(fan)
        out = Vector((-math.cos(a), math.sin(a), 0.0))
        reach = length * (1.0 if abs(u) < 0.62 else max(0.1, 1.0 - ((abs(u) - 0.62) / 0.38) ** 1.5))
        for r in range(rows + 1):
            t = r / rows
            q = p + Vector((0.0, 0.0, 0.02)) * min(1.0, t * 4.0) + out * (t * reach)
            points.append(q)
            pattern.append((u * width * 0.5, -t * reach))
    for c in range(cols):
        for r in range(rows):
            a = c * (rows + 1) + r
            faces.append([a, a + 1, a + rows + 2, a + rows + 1])
            kinds.append(1 if (rows - r - 1) * length / rows < band else 0)
    held = [c * (rows + 1) for c in range(cols + 1)]
    cloth = Cloth(points, faces, kinds, pattern)
    cloth.flat = np.array([(u, 0.0, v) for u, v in pattern])
    return cloth, held


def drape(cloth: Cloth, person: human.Human, over: list, held: list | None = None, stiff: float = 1.0,
          arms: bool = True) -> None:
    """Lets `cloth` fall on the person and on the garments already on (`over`)."""
    scene = bpy.context.scene
    # Never the forearms: hanging by the hips, they would hold the skirt up.
    faces = _without(person, _HANDS + ("foot", "ball") + (() if arms else ("upperarm",)))
    used = np.unique([v for f in faces for v in f])
    index = {int(v): i for i, v in enumerate(used)}
    body_faces = [[index[v] for v in f] for f in faces]
    steps = np.linspace(0.0, 1.0, 13) if arms else [1.0]
    poses = [human.skin(person.rest[used], person.weights[used], standing(person, s)) for s in steps]
    body = _mesh("Under", poses[0], body_faces)
    _collide(body, GAP)
    others = [_mesh("Worn", o.points, o.faces) for o in over]
    for o in others:
        _collide(o, 0.004)
    obj = _mesh("Cloth", cloth.points, cloth.faces)
    if cloth.flat is not None:
        obj.shape_key_add(name="Basis")
        rest = obj.shape_key_add(name="flat")
        rest.data.foreach_set("co", cloth.flat.ravel())
        rest.value = 0.0
    if held:
        obj.vertex_groups.new(name="held").add(held, 1.0, "REPLACE")
    mod = obj.modifiers.new("Cloth", "CLOTH")
    s = mod.settings
    s.quality = 10
    s.mass = 0.35 if arms else 0.6
    s.tension_stiffness = s.compression_stiffness = 20.0
    s.shear_stiffness = 6.0
    s.bending_stiffness = 0.6 * stiff
    s.air_damping = 2.0 if arms else 1.0
    if cloth.flat is not None:
        s.rest_shape_key = obj.data.shape_keys.key_blocks["flat"]
    if held:
        s.vertex_group_mass = "held"
    c = mod.collision_settings
    c.collision_quality = 4
    c.distance_min = 0.004
    c.use_self_collision = False
    mod.point_cache.frame_start, mod.point_cache.frame_end = 1, FRAMES

    def move(scn, *_args) -> None:
        t = (scn.frame_current - LOWERING[0]) / (LOWERING[1] - LOWERING[0])
        k = max(0.0, min(1.0, t)) * (len(poses) - 1)
        i = min(int(k), len(poses) - 1)
        j = min(i + 1, len(poses) - 1)
        now = poses[i] * (1.0 - (k - i)) + poses[j] * (k - i)
        body.data.vertices.foreach_set("co", now.ravel())
        body.data.update()

    bpy.app.handlers.frame_change_pre.append(move)
    for frame in range(1, FRAMES + 1):
        scene.frame_set(frame)
    bpy.app.handlers.frame_change_pre.remove(move)
    done = obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    cloth.points = np.array([v.co[:] for v in done.vertices])
    for o in [obj, body] + others:
        bpy.data.objects.remove(o, do_unlink=True)
    scene.frame_set(1)


def cinch(cloth: Cloth, person: human.Human, z: float, off: float, above: float = 0.05, below: float = 0.09) -> None:
    """Gathers the cloth at the waist, height `z`, as a sash does: `off` from the body."""
    tree = body_tree(person, trunk=True)
    for p in cloth.points:
        reach = above if p[2] > z else below
        pull = math.exp(-(((p[2] - z) / reach) ** 2))
        if pull < 0.02:
            continue
        axis = Vector((0.0, 0.015, p[2]))
        away = Vector((p[0], p[1] - 0.015, 0.0))
        far = away.length
        near = ray(tree, axis, away.normalized(), far) + off
        # The folds stay, flatter.
        tight = near + (far - near) * 0.12
        if tight < far:
            p[:2] = (axis + away.normalized() * (far + (tight - far) * pull))[:2]


_HANDS = ("lowerarm", "hand", "index", "middle", "ring", "pinky", "thumb")


def _without(person: human.Human, bones: tuple) -> list:
    """The faces of the skin that do not belong to `bones`."""
    share = person.weights[:, [k for k, b in enumerate(person.bones) if b.startswith(bones)]].sum(axis=1)
    return [f for f in _body_faces(person) if max(share[v] for v in f) < 0.5]


def long_skirt(cloth: Cloth, start: float, half: float, deep: float) -> None:
    """Below `start` a long garment falls straight from the hips to a hem `half` to each side
    and `deep` to the front, in folds that open downwards. Simulated, it closes on the shins."""
    low = float(cloth.flat[:, 2].min())
    columns: dict = {}
    for i, (x, y, z) in enumerate(cloth.flat):
        columns.setdefault((round(x, 4), y >= 0.0), []).append((z, i))
    for (x, back), column in columns.items():
        column.sort(reverse=True)
        top = next((i for z, i in column if z <= start), None)
        if top is None:
            continue
        from_ = cloth.points[top].copy()
        z0 = cloth.flat[top][2]
        a = math.atan2(from_[1] - 0.015, from_[0])
        fold = 1.0 + 0.055 * math.sin(a * 9.0 + 0.6) + 0.03 * math.sin(a * 5.0 + 2.0)
        to = np.array([math.cos(a) * half * fold, 0.015 + math.sin(a) * deep * fold])
        for z, i in column:
            if z < z0:
                t = (z0 - z) / (z0 - low)
                ease = t * (1.6 - 0.6 * t)
                cloth.points[i, :2] = from_[:2] + (to - from_[:2]) * ease
                cloth.points[i, 2] = from_[2] + (low - from_[2]) * t


def behind_arms(cloth: Cloth, half: float = 0.23, deep: float = 0.27) -> None:
    """Gathers what hangs behind between the arms: no further to the sides than `half` nor to
    the back than `deep`, its folds kept, only closer together."""
    for p in cloth.points:
        low = min(1.0, max(0.0, (1.44 - p[2]) / 0.22))
        if p[1] < -0.02:
            continue
        for k, limit in ((0, half), (1, deep)):
            far = abs(p[k])
            edge = limit * 0.72
            if far > edge:
                room = limit - edge
                tight = edge + room * (1.0 - math.exp(-(far - edge) / room))
                p[k] = math.copysign(far + (tight - far) * low, p[k])


def round_off(cloth: Cloth, rounds: int = 4) -> None:
    """Rounds the loose edges off, so no corner of the cloth ends in a point."""
    edges: dict = {}
    for f in cloth.faces:
        for i in range(len(f)):
            key = tuple(sorted((f[i], f[(i + 1) % len(f)])))
            edges[key] = edges.get(key, 0) + 1
    near: dict = {}
    for (a, b), count in edges.items():
        if count == 1:
            near.setdefault(a, []).append(b)
            near.setdefault(b, []).append(a)
    rim = [v for v, n in near.items() if len(n) == 2]
    for _ in range(rounds):
        now = {v: cloth.points[near[v]].mean(axis=0) for v in rim}
        for v, mid in now.items():
            cloth.points[v] = cloth.points[v] * 0.5 + mid * 0.5


def swing(cloth: Cloth, room: float, start: float = 0.86) -> None:
    """Opens the skirt a little towards the hem, for the knees when they walk."""
    low = cloth.points[:, 2].min()
    share = np.clip((start - cloth.points[:, 2]) / (start - low), 0.0, 1.0)
    away = cloth.points[:, :2] - np.array([0.0, 0.015])
    away /= np.maximum(np.linalg.norm(away, axis=1, keepdims=True), 1e-6)
    # More in front, where the thigh comes up.
    cloth.points[:, :2] += away * (share * room * np.where(away[:, 1] < 0.0, 1.35, 0.8))[:, None]


# --- Weights ------------------------------------------------------------------------------


def follow_body(cloth: Cloth, person: human.Human, sleeve: float = 0.0, skirt: bool = False) -> None:
    """Weights from the nearest skin. The arms' share stays only over the shoulder, further out
    than `sleeve` on the flat cloth (0: none, the garment is all trunk). The hem swings with
    the hips; with `skirt` it reaches the calves and goes with the legs."""
    pose = standing(person)
    skin_points = human.skin(person.rest, person.weights, pose)
    tree = body_tree(person)
    keys = _face_corners(person)
    out = np.zeros((len(cloth.points), len(person.bones)))
    for i, p in enumerate(cloth.points):
        at, _n, face, _d = tree.find_nearest(Vector(p))
        corners = keys[face]
        d = np.array([1.0 / (np.linalg.norm(skin_points[v] - np.array(at)) + 1e-4) for v in corners])
        out[i] = (person.weights[corners] * (d / d.sum())[:, None]).sum(axis=0)
    names = person.bones
    for side in ("_l", "_r"):
        sign = 1.0 if side == "_l" else -1.0
        arms = [k for k, b in enumerate(names) if b.endswith(side) and b.startswith(
            _HANDS + ("upperarm",))]
        upper, collar = names.index("upperarm" + side), names.index("clavicle" + side)
        total = out[:, arms].sum(axis=1)
        out[:, arms] = 0.0
        keep = np.zeros(len(out))
        if sleeve > 0.0:
            far = np.clip((cloth.points[:, 0] * sign - sleeve) / 0.09, 0.0, 1.0)
            high = np.clip((cloth.points[:, 2] - 1.27) / 0.09, 0.0, 1.0)
            keep = far * high * 0.8
        out[:, upper] += total * keep
        out[:, collar] += total * (1.0 - keep)
    if skirt:
        _skirt(out, cloth.points, names)
    else:
        _hem(out, cloth.points, names)
    cloth.weights = human.prune(_even(out, cloth, 10))


def follow(cloth: Cloth, other: Cloth) -> None:
    """The weights of the garment underneath, so the two layers move as one."""
    tree = BVHTree.FromPolygons([Vector(p) for p in other.points], other.faces)
    out = np.zeros((len(cloth.points), other.weights.shape[1]))
    for i, p in enumerate(cloth.points):
        at, _n, face, _d = tree.find_nearest(Vector(p))
        corners = other.faces[face]
        d = np.array([1.0 / (np.linalg.norm(other.points[v] - np.array(at)) + 1e-4) for v in corners])
        out[i] = (other.weights[corners] * (d / d.sum())[:, None]).sum(axis=0)
    cloth.weights = human.prune(out)


def _hem(weights: np.ndarray, points: np.ndarray, names: list) -> None:
    """Below the hips the cloth is pulled towards the pelvis, down to 80 % of the legs."""
    pelvis = names.index("pelvis")
    lowest = points[:, 2].min()
    legs = [k for k, b in enumerate(names) if b.startswith(("thigh", "calf", "foot", "ball"))]
    # The cloth of the middle goes with both legs, so it does not split between them.
    for a in ("thigh", "calf"):
        l, r = names.index(a + "_l"), names.index(a + "_r")
        both = weights[:, l] + weights[:, r]
        left = np.clip(0.5 + points[:, 0] / 0.17, 0.0, 1.0)
        weights[:, l], weights[:, r] = both * left, both * (1.0 - left)
    # In front it goes all the way with the thigh that comes up; behind, less.
    front = np.clip(0.5 - (points[:, 1] - 0.03) / 0.12, 0.0, 1.0)
    above = np.clip((1.0 - points[:, 2]) / 0.2, 0.0, 1.0) * front
    for side, share in (("_l", left), ("_r", 1.0 - left)):
        k = names.index("thigh" + side)
        weights *= (1.0 - 0.45 * above * share)[:, None]
        weights[:, k] += 0.45 * above * share
    keep = np.clip(0.8 + 0.2 * (points[:, 2] - lowest) / max(0.92 - lowest, 1e-3), 0.8, 1.0)
    keep = keep + (1.0 - keep) * front
    moved = (weights[:, legs] * (1.0 - keep)[:, None]).sum(axis=1)
    weights[:, legs] *= keep[:, None]
    weights[:, pelvis] += moved
    weights /= weights.sum(axis=1, keepdims=True)


def _skirt(weights: np.ndarray, points: np.ndarray, names: list) -> None:
    """Cloth to the calves: each half goes with its leg, thigh and calf, so the shins stay in."""
    ease = lambda a, b, v: (lambda t: t * t * (3.0 - 2.0 * t))(np.clip((v - a) / (b - a), 0.0, 1.0))
    legs = ease(0.95, 0.66, points[:, 2])
    left = ease(-0.11, 0.11, points[:, 0])
    calf = 0.7 * ease(0.62, 0.36, points[:, 2])
    weights *= (1.0 - legs)[:, None]
    weights[:, names.index("pelvis")] += legs * 0.08
    for side, share in (("_l", left), ("_r", 1.0 - left)):
        weights[:, names.index("thigh" + side)] += legs * 0.92 * share * (1.0 - calf)
        weights[:, names.index("calf" + side)] += legs * 0.92 * share * calf


def _even(weights: np.ndarray, cloth: Cloth, rounds: int) -> np.ndarray:
    """Spreads the weights over the cloth, so it never tears between two bones."""
    count = len(cloth.points)
    a = np.array([[f[i], f[(i + 1) % len(f)]] for f in cloth.faces for i in range(len(f))])
    near = np.zeros(count)
    np.add.at(near, a[:, 0], 1.0)
    np.add.at(near, a[:, 1], 1.0)
    for _ in range(rounds):
        total = np.zeros_like(weights)
        np.add.at(total, a[:, 0], weights[a[:, 1]])
        np.add.at(total, a[:, 1], weights[a[:, 0]])
        weights = 0.5 * weights + 0.5 * total / np.maximum(near, 1.0)[:, None]
    return weights


# --- Helpers ------------------------------------------------------------------------------


def _body_faces(person: human.Human) -> list:
    return [f for f, _uv in person.base["groups"]["body"]]


def _face_corners(person: human.Human) -> list:
    return _body_faces(person)


def body_tree(person: human.Human, trunk: bool = False, share: float = 1.0) -> BVHTree:
    """The skin in the standing pose; with `trunk`, without the arms."""
    points = human.skin(person.rest, person.weights, standing(person, share))
    faces = _without(person, _HANDS + ("upperarm",)) if trunk else _body_faces(person)
    return BVHTree.FromPolygons([Vector(p) for p in points], faces)


def ray(tree: BVHTree, origin: Vector, direction: Vector, fallback: float) -> float:
    """How far the outermost surface lies in a direction."""
    far = origin + direction * 0.6
    hit = tree.ray_cast(far, -direction, 0.6)[0]
    return (hit - origin).length if hit is not None else fallback


def _mesh(name: str, points, faces):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(p) for p in points], [], faces)
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def _collide(obj, thickness: float) -> None:
    obj.modifiers.new("Collision", "COLLISION")
    obj.collision.thickness_outer = thickness
    obj.collision.thickness_inner = 0.05
    obj.collision.cloth_friction = 12.0


def resample(path: list, count: int) -> list:
    """`count` points evenly spaced along the polyline `path`."""
    lengths = [0.0]
    for a, b in zip(path, path[1:]):
        lengths.append(lengths[-1] + (b - a).length)
    out = []
    for i in range(count):
        d = lengths[-1] * i / (count - 1)
        k = max(0, min(len(path) - 2, int(np.searchsorted(lengths, d, side="right")) - 1))
        span = lengths[k + 1] - lengths[k]
        out.append(path[k].lerp(path[k + 1], (d - lengths[k]) / span if span else 0.0))
    return out
