class_name KitGlb
extends RefCounted
## Kit pieces modelled in Blender by script (F12 task 2, DECISIONS/0020): turns an
## imported .glb into one vertex-coloured ArrayMesh, like the pieces KitWalls builds in
## code, so it costs one draw call and SectorBuilder can merge it. Each material of the
## .glb is named after a PaletteTuning colour (stone_light, ichu...): the colour comes
## from the palette, not from the file, so the night palettes still apply.

## Colour of a surface whose material names no palette colour: impossible to miss.
const MISSING: Color = Color.MAGENTA


## One surface with vertex colours from `palette` and the VERTEX palette material.
static func mesh_from(scene: PackedScene, palette: PaletteTuning) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var root: Node = scene.instantiate()
	for item: Array in _surfaces(root):
		var xf: Transform3D = item[0]
		var mesh: Mesh = item[1]
		var s: int = item[2]
		var data: Array = mesh.surface_get_arrays(s)
		var color: Color = color_for(_material(mesh, s), palette)
		var base: int = verts.size()
		for v: Vector3 in data[Mesh.ARRAY_VERTEX] as PackedVector3Array:
			verts.append(xf * v)
			colors.append(color)
		for n: Vector3 in data[Mesh.ARRAY_NORMAL] as PackedVector3Array:
			normals.append((xf.basis * n).normalized())
		var own: PackedInt32Array = data[Mesh.ARRAY_INDEX] as PackedInt32Array
		if own.is_empty():
			for i: int in verts.size() - base:
				indices.append(base + i)
		else:
			for i: int in own:
				indices.append(base + i)
	root.free()
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	out.surface_set_material(
		0, PaletteMaterials.material_for(palette, PaletteMaterials.Role.VERTEX)
	)
	return out


## The palette colour a material names, or MISSING.
static func color_for(material: Material, palette: PaletteTuning) -> Color:
	if material == null:
		return MISSING
	var value: Variant = palette.get(StringName(material.resource_name))
	return value as Color if value is Color else MISSING


## Material names in `scene` that are not a palette colour (empty when the piece is
## right). Tests use it; the game paints those surfaces MISSING.
static func unknown_materials(scene: PackedScene, palette: PaletteTuning) -> PackedStringArray:
	var out := PackedStringArray()
	var root: Node = scene.instantiate()
	for item: Array in _surfaces(root):
		var material: Material = _material(item[1] as Mesh, item[2] as int)
		if color_for(material, palette) == MISSING:
			var label: String = material.resource_name if material != null else "<none>"
			if not out.has(label):
				out.append(label)
	root.free()
	return out


## [transform from the root, mesh, surface index] for every mesh surface under `root`.
static func _surfaces(root: Node) -> Array[Array]:
	var out: Array[Array] = []
	_collect(root, Transform3D.IDENTITY, out)
	return out


static func _collect(node: Node, parent: Transform3D, out: Array[Array]) -> void:
	var xf: Transform3D = parent
	if node is Node3D:
		xf = parent * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mesh: Mesh = (node as MeshInstance3D).mesh
		for s: int in mesh.get_surface_count():
			out.append([xf, mesh, s])
	for child: Node in node.get_children():
		_collect(child, xf, out)


static func _material(mesh: Mesh, surface: int) -> Material:
	return mesh.surface_get_material(surface)
