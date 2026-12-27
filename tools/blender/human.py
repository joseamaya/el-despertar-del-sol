"""Human bodies on the UAL1 skeleton (F15): MakeHuman's CC0 base mesh, shaped by its CC0
targets (age, sex, build, features) and fitted to the skeleton the game animates.

Nothing here runs MakeHuman or its Blender add-on: the data files are read as they are, from
the folder in MPFB_DATA (the add-on's `data`) and MPFB_ASSETS (the "system assets" pack).

The fit, in two steps:

1. Each bone of the base mesh is stretched to the length of the skeleton's, keeping the
   direction it has in the base mesh (arms half down): that is the *natural* pose.
2. The rest pose (a T) is worked out from it backwards, undoing the skinning. So when an
   animation brings the arms down, the shoulders go back to the shape they were modelled
   with instead of collapsing.
"""

import glob
import gzip
import json
import os
from dataclasses import dataclass, field

import numpy as np

_BLENDER = os.path.expanduser("~/.config/blender/5.2/extensions")
DATA = os.environ.get("MPFB_DATA", os.path.join(_BLENDER, "blender_org/mpfb/data"))
ASSETS = os.environ.get("MPFB_ASSETS", os.path.join(_BLENDER, ".user/blender_org/mpfb/data"))

# MakeHuman's bones that the skeleton names otherwise.
RENAMED = {"head": "Head"}
# The vertebrae of the two skeletons do not match, so the trunk moves as one block: stretched
# from the hips to the shoulders. The neck moves with the head.
TRUNK = ["root", "pelvis", "spine_01", "spine_02", "spine_03", "clavicle_l", "clavicle_r"]
HEAD = ["neck_01", "Head"]
# Where the flesh of the arm hangs from its joint: the skeleton's is high and far back.
SHOULDER = np.array([0.0, -0.02, -0.022])
INFLUENCES = 4


@dataclass
class Person:
    """What makes someone themself. Shares go from 0 to 1; 0.5 is the average."""

    gender: float = 1.0  # 1, a man
    age: float = 0.5  # 0.5, twenty-five; 1, ninety
    muscle: float = 0.6
    weight: float = 0.5
    race: dict = field(default_factory=lambda: {"asian": 0.72, "caucasian": 0.18, "african": 0.1})
    # Features: target path under `targets` -> how much of it.
    targets: dict = field(default_factory=dict)
    head_scale: float = 1.0


def _parts(value: float, low: str, middle: str, high: str) -> list:
    if value <= 0.5:
        return [(low, 1.0 - value * 2.0), (middle, value * 2.0)]
    return [(middle, 2.0 - value * 2.0), (high, value * 2.0 - 1.0)]


def _macros(person: Person) -> list:
    """The blend of whole-body targets for a person: (path, weight)."""
    genders = [("female", 1.0 - person.gender), ("male", person.gender)]
    ages = _parts(max(person.age, 0.5), "child", "young", "old")
    out = []
    for g, gw in genders:
        for a, aw in ages:
            out += [("macrodetails/%s-%s-%s" % (r, g, a), rw * gw * aw) for r, rw in person.race.items()]
            for m, mw in _parts(person.muscle, "minmuscle", "averagemuscle", "maxmuscle"):
                for w, ww in _parts(person.weight, "minweight", "averageweight", "maxweight"):
                    share = gw * aw * mw * ww
                    out.append(("macrodetails/universal-%s-%s-%s-%s" % (g, a, m, w), share))
                    ideal = "macrodetails/proportions/%s-%s-%s-%s-idealproportions" % (g, a, m, w)
                    out.append((ideal, share * 0.4))
    return [(name, w) for name, w in out if w > 0.005]


def _load_target(name: str) -> tuple:
    with gzip.open(os.path.join(DATA, "targets", name + ".target.gz"), "rt") as f:
        rows = [line.split() for line in f if line.strip() and not line.startswith("#")]
    index = np.array([int(r[0]) for r in rows], dtype=int)
    return index, np.array([[float(c) for c in r[1:4]] for r in rows]).reshape(-1, 3)


def _load_obj(path: str) -> dict:
    """Vertices, texture coordinates and the faces of each group: ([v...], [vt...])."""
    verts, uvs, groups, name = [], [], {}, "body"
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            p = line.split()
            if not p:
                continue
            if p[0] == "v":
                verts.append([float(c) for c in p[1:4]])
            elif p[0] == "vt":
                uvs.append([float(c) for c in p[1:3]])
            elif p[0] == "g":
                name = p[1]
            elif p[0] == "f":
                corners = [c.split("/") for c in p[1:]]
                face = ([int(c[0]) - 1 for c in corners], [int(c[1]) - 1 for c in corners if len(c) > 1 and c[1]])
                groups.setdefault(name, []).append(face)
    return {"v": np.array(verts), "vt": np.array(uvs), "groups": groups}


def to_blender(points: np.ndarray) -> np.ndarray:
    """MakeHuman's decimetres, Y up and facing +Z, to Blender's metres, Z up and facing -Y."""
    p = np.asarray(points, dtype=float) * 0.1
    return np.stack([p[..., 0], -p[..., 2], p[..., 1]], axis=-1)


class Human:
    """A person fitted to `armature` (the UAL1 one). `rest` holds every vertex of the base
    mesh in the skeleton's rest pose; `fit` brings hair or eyes made for the base mesh."""

    def __init__(self, person: Person, armature) -> None:
        self.person = person
        self.base = _load_obj(os.path.join(DATA, "3dobjs", "base.obj"))
        self.raw = self.base["v"].copy()
        for name, weight in _macros(person) + list(person.targets.items()):
            index, move = _load_target(name)
            self.raw[index] += move * weight
        self.bones = [b.name for b in armature.data.bones]
        self._skeleton(armature)
        self.weights = self._weights()
        self.points = to_blender(self.raw)
        self.points[:, 2] -= self.points[self._group_verts("body"), 2].min()
        self._fit()

    # --- The skeleton -----------------------------------------------------------------

    def _skeleton(self, armature) -> None:
        mw = np.array(armature.matrix_world)
        self.head = {}
        self.tail = {}
        for b in armature.data.bones:
            self.head[b.name] = (mw @ np.array([*b.head_local, 1.0]))[:3]
            self.tail[b.name] = (mw @ np.array([*b.tail_local, 1.0]))[:3]
        # Bones end where the next begins, whatever their drawn tail says.
        ends = {"pelvis": "spine_01", "Head": None}
        for side in ("_l", "_r"):
            ends.update({"clavicle" + side: "upperarm" + side, "hand" + side: "middle_01" + side})
        for bone, nxt in ends.items():
            if nxt is not None:
                self.tail[bone] = self.head[nxt]

    def _joints(self) -> dict:
        """Where each bone starts and ends in the base mesh: the centres of its joint cubes."""
        with open(os.path.join(DATA, "rigs/standard/rig.game_engine.json"), encoding="utf-8") as f:
            rig = json.load(f)
        rig = rig.get("bones", rig)
        out = {}
        for name, bone in rig.items():
            ends = []
            for end in ("head", "tail"):
                if bone[end]["strategy"] == "CUBE":
                    ends.append(self.points[self._group_verts(bone[end]["cube_name"])].mean(axis=0))
            if len(ends) == 2:
                out[RENAMED.get(name, name)] = ends
        for side in ("_l", "_r"):
            # Both palms from the wrist to the knuckles, whatever their drawn tail says.
            out["hand" + side][1] = out["middle_01" + side][0]
        return out

    def _group_verts(self, group: str) -> np.ndarray:
        return np.unique([v for face, _uv in self.base["groups"][group] for v in face])

    def _weights(self) -> np.ndarray:
        """Share of each bone in each vertex, the strongest INFLUENCES only."""
        with open(os.path.join(DATA, "rigs/standard/weights.game_engine.json"), encoding="utf-8") as f:
            table = json.load(f)["weights"]
        out = np.zeros((len(self.raw), len(self.bones)))
        for name, rows in table.items():
            name = RENAMED.get(name, name)
            if rows and name in self.bones:
                rows = np.array(rows)
                out[rows[:, 0].astype(int), self.bones.index(name)] = rows[:, 1]
        return prune(out)

    # --- The fit ----------------------------------------------------------------------

    def _fit(self) -> None:
        joints = self._joints()
        up = self.head["Head"][2] - self.head["pelvis"][2]
        self.scale = up / (joints["Head"][0][2] - joints["pelvis"][0][2])
        count = len(self.bones)
        stretch = np.tile(np.eye(4), (count, 1, 1))
        turn = np.tile(np.eye(4), (count, 1, 1))
        for i, bone in enumerate(self.bones):
            if bone in TRUNK:
                stretch[i] = self._trunk(joints)
                continue
            if bone in HEAD:
                m = np.eye(3) * self.scale * (self.person.head_scale if bone == "Head" else 1.0)
                stretch[i, :3, :3] = m
                stretch[i, :3, 3] = self.head["Head"] - m @ joints["Head"][0]
                continue
            if bone not in joints:
                continue
            src, src_end = joints[bone]
            along = src_end - src
            own = self.tail[bone] - self.head[bone]
            at = self.head[bone]
            if bone.startswith("upperarm"):
                at = at + SHOULDER
                own = self.tail[bone] - at
            if bone.startswith(("foot", "ball")):
                # The sole stays flat on the ground: turned about the vertical only.
                rot = rotation_between(flat(along), flat(own))
                m = np.eye(3) * self.scale
            else:
                a = along / np.linalg.norm(along)
                ratio = np.linalg.norm(own) / np.linalg.norm(along)
                m = np.eye(3) * self.scale + np.outer(a, a) * (ratio - self.scale)
                rot = self._arm_turn(bone, joints, a, own / np.linalg.norm(own))
            # In the natural pose each bone hangs from the skeleton's joint: only the turn is
            # undone below, about that same joint.
            stretch[i, :3, :3] = m
            stretch[i, :3, 3] = at - m @ src
            turn[i, :3, :3] = rot
        # Children follow their parent's turn, so the natural pose hangs together.
        self._chain(stretch, turn)

    def _trunk(self, joints: dict) -> np.ndarray:
        """The trunk as one block: hips on hips, the shoulders up to the skeleton's (sheared
        back, as it holds them), the head's distance kept."""
        hip, hip_to = joints["thigh_l"][0], self.head["thigh_l"]
        arm, arm_to = joints["upperarm_l"][0], self.head["upperarm_l"] + SHOULDER * 1.5
        rise = arm[2] - hip[2]
        m = np.diag([self.scale, self.scale, (arm_to[2] - hip_to[2]) / rise])
        low = hip_to[1] - self.scale * hip[1]
        high = arm_to[1] - self.scale * arm[1]
        m[1, 2] = (high - low) / rise
        out = np.eye(4)
        out[:3, :3] = m
        out[:3, 3] = [0.0, low - m[1, 2] * hip[2], hip_to[2] - m[2, 2] * hip[2]]
        return out

    def _arm_turn(self, bone: str, joints: dict, a: np.ndarray, b: np.ndarray) -> np.ndarray:
        """From direction `a` to `b`. Hands and fingers also turn about themselves so the
        knuckles line up; the forearm takes half of it, as real ones do."""
        side = bone[-2:]
        turn = rotation_between(a, b)
        if side not in ("_l", "_r") or bone.startswith(("thigh", "calf", "upperarm")):
            return turn
        src = joints["index_01" + side][0] - joints["pinky_01" + side][0]
        own = self.head["index_01" + side] - self.head["pinky_01" + side]
        src, own = turn @ src, own
        src, own = src - b * (src @ b), own - b * (own @ b)
        angle = np.arctan2(np.cross(src, own) @ b, src @ own)
        if bone.startswith("lowerarm"):
            angle *= 0.5
        return about(b, angle) @ turn

    def _chain(self, stretch: np.ndarray, turn: np.ndarray) -> None:
        """`turn` takes each bone from the natural pose to rest, about its rest joint. The
        natural pose places the joints along the chain; then the skinning is undone."""
        index = {b: i for i, b in enumerate(self.bones)}
        parent = {}
        for i, b in enumerate(self.bones):
            parent[b] = PARENTS(b)
        place = {}
        pose = np.tile(np.eye(4), (len(self.bones), 1, 1))  # rest -> natural
        for b in sorted(self.bones, key=lambda n: _depth(n)):
            i = index[b]
            back = turn[i, :3, :3].T
            p = parent[b]
            if p is None or p not in index:
                at = self.head[b]
            else:
                j = index[p]
                at = pose[j, :3, :3] @ self.head[b] + pose[j, :3, 3]
            place[b] = at
            pose[i, :3, :3] = back
            pose[i, :3, 3] = at - back @ self.head[b]
            stretch[i, :3, 3] += at - self.head[b]
        self.natural_pose = pose
        self.stretch = stretch
        self.natural = skin(self.points, self.weights, stretch)
        self.rest = unskin(self.natural, self.weights, pose)

    def moved(self, targets: dict) -> np.ndarray:
        """How far each vertex goes, in the rest pose, with `targets` on top (a closed eye)."""
        raw = self.raw.copy()
        for name, weight in targets.items():
            index, move = _load_target(name)
            raw[index] += move * weight
        lowest = (self.points - to_blender(self.raw))[0]
        natural = skin(to_blender(raw) + lowest, self.weights, self.stretch)
        return unskin(natural, self.weights, self.natural_pose) - self.rest

    # --- Pieces made for the base mesh (hair, eyes, brows) ------------------------------

    def fit_piece(self, path: str) -> dict:
        """A MakeHuman piece (.mhclo) on this person: its obj, with `rest` and `weights`."""
        rows, scales, reading, name = [], {}, False, None
        with open(path, encoding="utf-8", errors="replace") as f:
            for line in f:
                p = line.split()
                if not p or p[0].startswith("#"):
                    continue
                if p[0] == "obj_file":
                    name = p[1]
                elif p[0] in ("x_scale", "y_scale", "z_scale"):
                    axis = "xyz".index(p[0][0])
                    a, b = self.raw[int(p[1])], self.raw[int(p[2])]
                    scales[axis] = abs(a[axis] - b[axis]) / float(p[3])
                elif p[0] == "verts":
                    reading = True
                elif reading:
                    if not p[0].lstrip("-").isdigit():
                        reading = False
                    elif len(p) == 1:
                        rows.append(([int(p[0])] * 3, [1.0, 0.0, 0.0], [0.0] * 3))
                    else:
                        rows.append(([int(c) for c in p[:3]], [float(c) for c in p[3:6]], [float(c) for c in p[6:9]]))
        piece = _load_obj(os.path.join(os.path.dirname(path), name))
        index = np.array([r[0] for r in rows])
        share = np.array([r[1] for r in rows])
        off = np.array([r[2] for r in rows]) * np.array([scales.get(a, 1.0) for a in range(3)])
        lowest = (self.points - to_blender(self.raw))[0]
        raw = (self.raw[index] * share[..., None]).sum(axis=1) + off
        weights = prune(np.clip((self.weights[index] * share[..., None]).sum(axis=1), 0.0, None))
        natural = skin(to_blender(raw) + lowest, weights, self.stretch)
        piece["rest"] = unskin(natural, weights, self.natural_pose)
        piece["weights"] = weights
        return piece


def PARENTS(bone: str) -> str | None:
    """The bone each bone hangs from in the UAL1 skeleton."""
    trunk = ["root", "pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "Head"]
    if bone in trunk:
        return trunk[trunk.index(bone) - 1] if bone != "root" else None
    side = bone[-2:]
    name = bone[:-2]
    fixed = {
        "clavicle": "spine_03", "upperarm": "clavicle", "lowerarm": "upperarm", "hand": "lowerarm",
        "thigh": "pelvis", "calf": "thigh", "foot": "calf", "ball": "foot", "ball_leaf": "ball",
    }
    if name in fixed:
        up = fixed[name]
        return up if up in trunk else up + side
    finger, number = name.split("_")[:2]
    return "hand" + side if number == "01" else "%s_%02d%s" % (finger, int(number) - 1, side)


def _depth(bone: str) -> int:
    n = 0
    while bone is not None:
        bone = PARENTS(bone)
        n += 1
    return n


def rotation_between(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    v = np.cross(a, b)
    c = float(a @ b)
    k = np.array([[0.0, -v[2], v[1]], [v[2], 0.0, -v[0]], [-v[1], v[0], 0.0]])
    return np.eye(3) + k + k @ k / (1.0 + c)


def about(axis: np.ndarray, angle: float) -> np.ndarray:
    k = np.array([[0.0, -axis[2], axis[1]], [axis[2], 0.0, -axis[0]], [-axis[1], axis[0], 0.0]])
    return np.eye(3) + np.sin(angle) * k + (1.0 - np.cos(angle)) * (k @ k)


def flat(d: np.ndarray) -> np.ndarray:
    return np.array([d[0], d[1], 0.0]) / np.hypot(d[0], d[1])


def prune(weights: np.ndarray) -> np.ndarray:
    out = weights.copy()
    drop = np.argsort(out, axis=1)[:, :-INFLUENCES]
    np.put_along_axis(out, drop, 0.0, axis=1)
    total = out.sum(axis=1, keepdims=True)
    return np.divide(out, total, out=np.zeros_like(out), where=total > 0.0)


def skin(points: np.ndarray, weights: np.ndarray, matrices: np.ndarray) -> np.ndarray:
    """Linear blend skinning, as the game does it."""
    m = np.einsum("vb,bij->vij", weights, matrices)
    return np.einsum("vij,vj->vi", m[:, :3, :3], points) + m[:, :3, 3]


def unskin(points: np.ndarray, weights: np.ndarray, matrices: np.ndarray) -> np.ndarray:
    """Where a point has to be at rest for `skin` to bring it to `points`."""
    m = np.einsum("vb,bij->vij", weights, matrices)
    m[weights.sum(axis=1) <= 0.0] = np.eye(4)
    m[:, 3] = [0.0, 0.0, 0.0, 1.0]
    return np.einsum("vij,vj->vi", np.linalg.inv(m[:, :3, :3]), points - m[:, :3, 3])


def find_asset(kind: str, name: str, pattern: str) -> str:
    return sorted(glob.glob(os.path.join(ASSETS, kind, name, pattern)))[0]
