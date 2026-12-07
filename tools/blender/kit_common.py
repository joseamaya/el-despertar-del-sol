"""Shared helpers for the Blender kit scripts (F12 task 2, DECISIONS/0020).

Every piece is built from code, headless, so it can be generated again. Materials carry
no colour that matters: each is named after a PaletteTuning field (stone_light, ichu...)
and Godot paints the piece from the palette when it loads it (scripts/world/kit_glb.gd).
"""

import random

import bmesh
import bpy


def reset_scene() -> None:
    """Empty scene, metres, nothing left from the startup file."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system = "METRIC"
    bpy.context.scene.unit_settings.scale_length = 1.0


def palette_material(field: str) -> bpy.types.Material:
    """A material named after a PaletteTuning field; reused if it exists."""
    mat = bpy.data.materials.get(field)
    if mat is None:
        mat = bpy.data.materials.new(field)
    return mat


def new_object(name: str, bm: bmesh.types.BMesh, materials: list[str]) -> bpy.types.Object:
    """Links a mesh object built from `bm`, with its palette materials in slot order."""
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    for field in materials:
        mesh.materials.append(palette_material(field))
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def rng(seed: int) -> random.Random:
    """Seeded random: the same seed always gives the same piece."""
    return random.Random(seed)


def export_glb(path: str) -> None:
    """Exports the whole scene as a binary glTF, Y up, modifiers applied, no extras."""
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_materials="EXPORT",
        export_cameras=False,
        export_lights=False,
        export_extras=False,
        export_animations=False,
    )


def triangle_count() -> int:
    """Triangles in the scene's meshes, as the game will draw them."""
    total = 0
    for obj in bpy.context.scene.objects:
        if obj.type == "MESH":
            obj.data.calc_loop_triangles()
            total += len(obj.data.loop_triangles)
    return total
