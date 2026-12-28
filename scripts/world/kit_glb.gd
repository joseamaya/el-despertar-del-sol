class_name KitGlb
extends RefCounted
## Kit pieces modelled in Blender by script (F12 task 2, DECISIONS/0020): turns an
## imported .glb into one vertex-coloured ArrayMesh, like the pieces KitWalls builds in
## code, so it costs one draw call and SectorBuilder can merge it. Each material of the
## .glb is named after a PaletteTuning colour (stone_light, ichu...): the colour comes
## from the palette, not from the file, so the night palettes still apply. A material named
## "a|b|t" mixes palette colour a towards b by t (F12 task 6: stones in more than two tones),
## and "a|b|t|cloth" is woven, whatever its colours paint elsewhere.
## A .glb can hold several variants of a piece as top-level objects; `only` takes one.

## Colour of a surface whose material names no palette colour: impossible to miss.
const MISSING: Color = Color.MAGENTA


## One surface with vertex colours from `palette` and the VERTEX palette material.
static func mesh_from(scene: PackedScene, palette: PaletteTuning, only: String = "") -> ArrayMesh:
	var out: ArrayMesh = merged(scene, color_for.bind(palette), only)
	out.surface_set_material(
		0, PaletteMaterials.material_for(palette, PaletteMaterials.Role.VERTEX)
	)
	return out


## Every surface of `scene` in one, without a material; `color_of` gives the colour of each
## of its materials (Material -> Color).
static func merged(scene: PackedScene, color_of: Callable, only: String = "") -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var root: Node = scene.instantiate()
	for item: Array in _surfaces(root, only):
		var xf: Transform3D = item[0]
		var mesh: Mesh = item[1]
		var s: int = item[2]
		var data: Array = mesh.surface_get_arrays(s)
		var color: Color = color_of.call(_material(mesh, s))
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
	return out


## The palette colour a material names, or MISSING.
static func color_for(material: Material, palette: PaletteTuning) -> Color:
	if material == null:
		return MISSING
	var parts: PackedStringArray = material.resource_name.split("|")
	if parts.size() in [3, 4] and parts[2].is_valid_float():
		var a: Color = _palette_colour(parts[0], palette)
		var b: Color = _palette_colour(parts[1], palette)
		if a == MISSING or b == MISSING:
			return MISSING
		var mix: Color = a.lerp(b, parts[2].to_float())
		if parts.size() == 4:
			return SurfaceKind.tag(mix, SurfaceKind.Kind.CLOTH) if parts[3] == "cloth" else MISSING
		# Made of the first: the tag of a mix would be that of something else.
		return Color(mix, a.a)
	return _palette_colour(material.resource_name, palette)


## Names of the top-level objects of `scene`: the variants of a piece.
static func variants(scene: PackedScene) -> PackedStringArray:
	var out := PackedStringArray()
	var root: Node = scene.instantiate()
	for child: Node in root.get_children():
		out.append(String(child.name))
	root.free()
	return out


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


## [transform from the root, mesh, surface index] for every mesh surface under `root`, or
## only under its child named `only`.
static func _surfaces(root: Node, only: String = "") -> Array[Array]:
	var out: Array[Array] = []
	if only.is_empty():
		_collect(root, Transform3D.IDENTITY, out)
	else:
		var child := root.get_node_or_null(only)
		assert(child != null, "KitGlb: no variant %s." % only)
		_collect(child, Transform3D.IDENTITY, out)
	return out


static func _palette_colour(field: String, palette: PaletteTuning) -> Color:
	var value: Variant = palette.get(StringName(field))
	return value as Color if value is Color else MISSING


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
