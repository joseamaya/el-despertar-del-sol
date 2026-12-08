"""F12 task 3: the Chanka warrior's clothes and hair, skinned to the UAL1 skeleton.

Canon (HISTORICAL_REFERENCES.md, F12 task 1): a wool unku (Cieza, Crónica, ch. XC), long
hair in fine braids with wool cords that fall below the chin (ch. XC), and a band of wool
cords wound round the head (game licence on ch. XCIII). The mantle is left for later.
The face (style guide §5) covers the mannequin's smooth head: tools/blender/face.py.

Only the clothes and the armature are exported: in Godot they hang from the skeleton of
the UAL1 mannequin, whose 43 animations stay as they are. Weights are copied from the
mannequin's body, so the clothes follow it. Material names are the keys of a
GarmentLook (.tres), which gives their colours.
"""

import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

import face
import kit_common

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
UAL1 = os.path.join(ROOT, "assets", "characters", "stock", "ual1_standard.glb")
SEED = 23
OUT_DIR = os.path.join("assets", "characters", "f12")

# Unku rings, from the hem up: (height, half width, front y, back y). Blender axes: the
# body faces -Y. Measured on the mannequin with a margin of 2-3 cm.
UNKU_RINGS = [
    (0.55, 0.215, -0.15, 0.13),
    (0.62, 0.21, -0.145, 0.128),
    (0.78, 0.2, -0.135, 0.125),
    (0.95, 0.182, -0.13, 0.142),
    (1.1, 0.168, -0.143, 0.133),
    (1.25, 0.178, -0.158, 0.143),
    (1.36, 0.192, -0.158, 0.18),
    (1.45, 0.205, -0.12, 0.165),
    (1.5, 0.085, -0.07, 0.125),
]
UNKU_SIDES = 18
# The hem band (between the first two rings) takes its own colour.
BAND_RINGS = 1
CROTCH = 0.92

HEAD_CENTRE = Vector((0.0, 0.02, 1.71))
# The hair cap's starting shape (the head reaches 1.83 m, 0.09 m wide); it is then fitted
# over the skull, HAIR thick, by rays from SKULL_ORIGIN.
HEAD_RADII = Vector((0.098, 0.122, 0.132))
SKULL_ORIGIN = Vector((0.0, 0.0, 1.7))
HAIR = 0.009
# The band's height over the head centre: on the forehead, above the brows.
BAND_Z = 0.058


def build() -> None:
    bpy.ops.import_scene.gltf(filepath=UAL1)
    armature = bpy.data.objects["Armature"]
    body = bpy.data.objects["Mannequin"]
    for obj in list(bpy.context.scene.objects):
        if obj not in (armature, body):
            bpy.data.objects.remove(obj, do_unlink=True)
    bpy.context.scene.frame_set(0)
    armature.data.pose_position = "REST"
    unku = _unku()
    _skin_from_body(unku, body, armature, blend_below=CROTCH)
    hair = _hair(face.body_tree(body))
    _skin_rigid(hair, armature, "Head")
    head = face.build(body, face.FaceShape())
    _skin_from_body(head, body, armature, blend_below=0.0)
    bpy.data.objects.remove(body, do_unlink=True)


def export(path: str) -> None:
    """The clothes and the armature only, with their skin; no animations."""
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        obj.select_set(True)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=False,
        export_skins=True,
        export_animations=False,
        export_materials="EXPORT",
        export_cameras=False,
        export_lights=False,
        export_extras=False,
    )


def _unku() -> bpy.types.Object:
    """A tube of wool from above the knee to the neck, a little square in section."""
    bm = bmesh.new()
    rings = []
    for z, half_w, y_front, y_back in UNKU_RINGS:
        centre_y = (y_front + y_back) * 0.5
        half_d = (y_back - y_front) * 0.5
        ring = []
        for i in range(UNKU_SIDES):
            a = 2.0 * math.pi * i / UNKU_SIDES
            c, s = math.cos(a), math.sin(a)
            # Superellipse: woven cloth hangs flatter than a cylinder.
            x = half_w * math.copysign(abs(c) ** 0.7, c)
            y = centre_y + half_d * math.copysign(abs(s) ** 0.7, s)
            ring.append(bm.verts.new(Vector((x, y, z))))
        rings.append(ring)
    for r in range(len(rings) - 1):
        for i in range(UNKU_SIDES):
            k = (i + 1) % UNKU_SIDES
            face = bm.faces.new([rings[r][i], rings[r][k], rings[r + 1][k], rings[r + 1][i]])
            face.material_index = 1 if r < BAND_RINGS else 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    # Outward: the first face's normal must point away from the body axis.
    face = bm.faces[0]
    centre = face.calc_center_median()
    if face.normal.dot(Vector((centre.x, centre.y, 0.0))) < 0.0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    obj = kit_common.new_object("Unku", bm, ["unku", "unku_band"])
    solid = obj.modifiers.new("Solidify", "SOLIDIFY")
    solid.thickness = 0.012
    solid.offset = 1.0
    _apply(obj, solid.name)
    return obj


def _hair(tree) -> bpy.types.Object:
    """A cap of hair over the skull, braids that fall below the chin and the head band."""
    rand = kit_common.rng(SEED)
    bm = bmesh.new()
    # Cap: a sphere fitted over the skull (a little fuller at the back), the face cut away.
    cap = bmesh.ops.create_uvsphere(bm, u_segments=14, v_segments=9, radius=1.0)
    for v in cap["verts"]:
        v.co = Vector((v.co.x * HEAD_RADII.x, v.co.y * HEAD_RADII.y, v.co.z * HEAD_RADII.z)) + HEAD_CENTRE
        d = (v.co - SKULL_ORIGIN).normalized()
        skull = face.surface_distance(tree, SKULL_ORIGIN, d, (v.co - SKULL_ORIGIN).length - HAIR)
        v.co = SKULL_ORIGIN + d * (skull + HAIR + 0.006 * max(0.0, d.y))
    face_cut = [
        v for v in cap["verts"]
        if (v.co.z < HEAD_CENTRE.z + BAND_Z and v.co.y < HEAD_CENTRE.y - 0.03) or v.co.z < HEAD_CENTRE.z - 0.1
    ]
    bmesh.ops.delete(bm, geom=face_cut, context="VERTS")
    for f in bm.faces:
        f.material_index = 0
    # Braids: two in front of each ear, three down the back.
    starts = [(-0.085, -0.01), (-0.075, 0.03), (0.085, -0.01), (0.075, 0.03), (-0.04, 0.11), (0.0, 0.12), (0.04, 0.11)]
    for i, (x, y) in enumerate(starts):
        front = y < 0.06
        top = Vector((x, y, HEAD_CENTRE.z - 0.02))
        bottom = Vector((x * (1.25 if front else 0.9), y - (0.04 if front else -0.03), 1.5 if front else 1.42))
        _braid(bm, rand, top, bottom)
    # The band sits on the forehead, over the hair, fitted to the head all round.
    _band(bm, tree, HEAD_CENTRE.z + BAND_Z, 0.014, 2, -0.12)
    _band(bm, tree, HEAD_CENTRE.z + BAND_Z + 0.021, 0.009, 3, -0.12)
    return kit_common.new_object("Hair", bm, ["hair", "hair_cord", "cord", "cord_accent"])


def _braid(bm, rand, top: Vector, bottom: Vector) -> None:
    """A plait: a chain of small diamonds that zigzag, tied off with a wool cord."""
    links = 6
    for i in range(links):
        t0, t1 = i / links, (i + 1) / links
        a = top.lerp(bottom, t0)
        b = top.lerp(bottom, t1)
        side = 0.006 if i % 2 else -0.006
        _diamond(bm, a + Vector((side, 0.0, 0.0)), b - Vector((side, 0.0, 0.0)), 0.014, 0)
    # The cord tied at the end, hanging a little further.
    _diamond(bm, bottom, bottom + Vector((0.0, 0.0, -0.06)), 0.009, 1)


def _diamond(bm, a: Vector, b: Vector, radius: float, material: int) -> None:
    axis = b - a
    matrix = Matrix.Translation((a + b) * 0.5) @ axis.to_track_quat("Z", "Y").to_matrix().to_4x4()
    before = set(bm.faces)
    bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=True, segments=4, radius1=radius, radius2=radius * 0.6, depth=axis.length,
        matrix=matrix,
    )
    for f in set(bm.faces) - before:
        f.material_index = material


def _band(bm, tree, z: float, tube: float, material: int, tilt: float) -> None:
    """A ring of wound wool cord round the head, a little lower at the back, fitted over
    the skull and the hair, so it neither floats nor sinks into the forehead."""
    ring_n, tube_n = 20, 5
    rows = []
    for i in range(ring_n):
        a = 2.0 * math.pi * i / ring_n
        c, s = math.cos(a), math.sin(a)
        out = Vector((c, s, 0.0)).normalized()
        zi = z + tilt * max(s, 0.0) * 0.15
        centre = Vector((0.0, HEAD_CENTRE.y, zi))
        skull = face.surface_distance(tree, centre, out, 0.09)
        around = out * (skull + HAIR + tube * 0.6)
        around.z = 0.0
        row = []
        for j in range(tube_n):
            b = 2.0 * math.pi * j / tube_n
            offset = out * (math.cos(b) * tube) + Vector((0.0, 0.0, math.sin(b) * tube))
            row.append(bm.verts.new(centre + around + offset))
        rows.append(row)
    faces = []
    for i in range(ring_n):
        k = (i + 1) % ring_n
        for j in range(tube_n):
            m = (j + 1) % tube_n
            faces.append(bm.faces.new([rows[i][j], rows[k][j], rows[k][m], rows[i][m]]))
    for f in faces:
        f.material_index = material
    bmesh.ops.recalc_face_normals(bm, faces=faces)


def _skin_from_body(obj, body, armature, blend_below: float) -> None:
    """Copies the body's bone weights to `obj` (nearest face, interpolated), then pulls the
    part below the crotch towards the pelvis so the hem swings with the hips rather than
    splitting between the legs."""
    for group in body.vertex_groups:
        obj.vertex_groups.new(name=group.name)
    transfer = obj.modifiers.new("Weights", "DATA_TRANSFER")
    transfer.object = body
    transfer.use_vert_data = True
    transfer.data_types_verts = {"VGROUP_WEIGHTS"}
    transfer.vert_mapping = "POLYINTERP_NEAREST"
    transfer.layers_vgroup_select_src = "ALL"
    transfer.layers_vgroup_select_dst = "NAME"
    _apply(obj, transfer.name)
    pelvis = obj.vertex_groups["pelvis"]
    for v in obj.data.vertices:
        if v.co.z >= blend_below:
            continue
        keep = 0.35 + 0.65 * (v.co.z - UNKU_RINGS[0][0]) / (blend_below - UNKU_RINGS[0][0])
        keep = max(0.35, min(1.0, keep))
        moved = 0.0
        for g in v.groups:
            if obj.vertex_groups[g.group].name != "pelvis":
                moved += g.weight * (1.0 - keep)
                g.weight *= keep
        pelvis.add([v.index], moved, "ADD")
    _bind(obj, armature)


def _skin_rigid(obj, armature, bone: str) -> None:
    group = obj.vertex_groups.new(name=bone)
    group.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
    _bind(obj, armature)


def _bind(obj, armature) -> None:
    obj.parent = armature
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = armature


def _apply(obj, modifier: str) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    if modifier == "Weights":
        bpy.ops.object.datalayout_transfer(modifier=modifier)
    bpy.ops.object.modifier_apply(modifier=modifier)
