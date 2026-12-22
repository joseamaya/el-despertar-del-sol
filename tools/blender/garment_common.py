"""Shared helpers for clothes and heads skinned to the UAL1 skeleton (F12, tasks 3 and 5).

A garment piece loads the UAL1 mannequin in rest pose, builds its parts around it, binds
them to its armature and exports the parts and the armature only: in Godot they hang from
the mannequin's skeleton (CharacterGarments), whose 43 animations stay as they are.
Material names are the keys of a GarmentLook (.tres), which gives their colours.
"""

import os

import bpy

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
UAL1 = os.path.join(ROOT, "assets", "characters", "stock", "ual1_standard.glb")
OUT_DIR = os.path.join("assets", "characters", "f12")


def load_mannequin() -> tuple:
    """The UAL1 armature and body, in rest pose, alone in the scene."""
    bpy.ops.import_scene.gltf(filepath=UAL1)
    armature = bpy.data.objects["Armature"]
    body = bpy.data.objects["Mannequin"]
    for obj in list(bpy.context.scene.objects):
        if obj not in (armature, body):
            bpy.data.objects.remove(obj, do_unlink=True)
    bpy.context.scene.frame_set(0)
    armature.data.pose_position = "REST"
    return armature, body


def skin_from_body(obj, body, armature, blend_below: float = 0.0, hem: float = 0.0) -> None:
    """Copies the body's bone weights to `obj` (nearest face, interpolated). Below
    `blend_below` they are pulled towards the pelvis, down to 35 % of the leg weights at
    `hem`, so a hem swings with the hips rather than splitting between the legs."""
    for group in body.vertex_groups:
        obj.vertex_groups.new(name=group.name)
    transfer = obj.modifiers.new("Weights", "DATA_TRANSFER")
    transfer.object = body
    transfer.use_vert_data = True
    transfer.data_types_verts = {"VGROUP_WEIGHTS"}
    transfer.vert_mapping = "POLYINTERP_NEAREST"
    transfer.layers_vgroup_select_src = "ALL"
    transfer.layers_vgroup_select_dst = "NAME"
    apply_modifier(obj, transfer.name)
    pelvis = obj.vertex_groups["pelvis"]
    for v in obj.data.vertices:
        if v.co.z >= blend_below:
            continue
        keep = 0.35 + 0.65 * (v.co.z - hem) / (blend_below - hem)
        keep = max(0.35, min(1.0, keep))
        moved = 0.0
        for g in v.groups:
            if obj.vertex_groups[g.group].name != "pelvis":
                moved += g.weight * (1.0 - keep)
                g.weight *= keep
        pelvis.add([v.index], moved, "ADD")
    bind(obj, armature)


def keep_off_the_arms(obj, share: float = 1.0) -> None:
    """Moves `share` of the arms' weights to the collarbone of their side. In the T pose the
    shoulder of a sleeveless garment lies next to the upper arm and takes its weights, so it
    springs up in a spike when the arm comes down."""
    names = {g.index: g.name for g in obj.vertex_groups}
    for v in obj.data.vertices:
        moved = {}
        for g in v.groups:
            name = names[g.group]
            if name.startswith(("upperarm", "lowerarm", "hand")):
                side = "_l" if "_l" in name else "_r"
                moved[side] = moved.get(side, 0.0) + g.weight * share
                g.weight *= 1.0 - share
        for side, weight in moved.items():
            obj.vertex_groups["clavicle" + side].add([v.index], weight, "ADD")


def skin_rigid(obj, armature, bone: str) -> None:
    """Every vertex of `obj` follows `bone` alone."""
    group = obj.vertex_groups.new(name=bone)
    group.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
    bind(obj, armature)


def bind(obj, armature) -> None:
    obj.parent = armature
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = armature


def apply_modifier(obj, modifier: str) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    if modifier == "Weights":
        bpy.ops.object.datalayout_transfer(modifier=modifier)
    bpy.ops.object.modifier_apply(modifier=modifier)


def export(path: str) -> None:
    """The parts and the armature only, with their skin; no animations."""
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
