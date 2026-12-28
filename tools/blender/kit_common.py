"""Shared helpers for the Blender kit scripts (F12 task 2, DECISIONS/0020).

Every piece is built from code, headless, so it can be generated again. Materials carry
no colour that matters: each is named after a PaletteTuning field (stone_light, ichu...)
and Godot paints the piece from the palette when it loads it (scripts/world/kit_glb.gd).
"""

import random

import bmesh
import bpy
from mathutils import Vector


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


def soften(bm: bmesh.types.BMesh, crease: float = 0.7) -> None:
    """Shades `bm` as one rounded thing, but for the edges sharper than `crease` radians."""
    bm.normal_update()
    for f in bm.faces:
        f.smooth = True
    for e in bm.edges:
        e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(0.0) < crease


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


def add_box(bm: bmesh.types.BMesh, lo: Vector, hi: Vector, material: int, jitter: float = 0.0,
            rand: random.Random | None = None, flat_bottom: bool = True) -> list:
    """A closed box from `lo` to `hi` (Blender axes, Z up), its corners nudged by up to
    `jitter`; the bottom stays flat so it sits on the ground. Returns its six faces."""
    corners = []
    for cz in (lo.z, hi.z):
        for cy in (lo.y, hi.y):
            for cx in (lo.x, hi.x):
                nudge = Vector((0.0, 0.0, 0.0))
                if jitter > 0.0 and rand is not None:
                    nudge = Vector((rand.uniform(-1, 1), rand.uniform(-1, 1), rand.uniform(-1, 1))) * jitter
                    if flat_bottom and cz == lo.z:
                        nudge.z = 0.0
                corners.append(bm.verts.new(Vector((cx, cy, cz)) + nudge))
    faces = []
    for idx in [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]:
        face = bm.faces.new([corners[i] for i in idx])
        face.material_index = material
        faces.append(face)
    bmesh.ops.recalc_face_normals(bm, faces=faces)
    return faces
