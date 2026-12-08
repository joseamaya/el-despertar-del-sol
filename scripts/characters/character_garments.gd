class_name CharacterGarments
extends RefCounted
## Hangs skinned clothes modelled in Blender (F12 task 3) from a UAL mannequin's skeleton.
## The clothes' .glb carries the UAL1 armature (imported with the same bone map), so its
## skin binds name the mannequin's bones and the 43 animations move the clothes too. All
## the clothes go in one surface, coloured per vertex from a GarmentLook: one draw call.

const SKELETON: String = "GeneralSkeleton"
const BODY: String = "Mannequin"
const NODE: String = "Garments"
const SHAPER: String = "TrunkShaper"
## Material of the face that takes the look's skin colour.
const SKIN: String = "skin"
## Colour of a surface whose material is not in the look: impossible to miss.
const MISSING: Color = Color.MAGENTA

## Built once per clothes and look, shared by everyone who wears them (as CharacterOutfit).
static var _meshes: Dictionary[String, ArrayMesh] = {}
static var _skins: Dictionary[String, Skin] = {}


## Dresses `model` with `clothes`; dressing again replaces them. Tints the body with the
## look's skin and, if the look has a body, shapes its trunk. Returns the clothes'
## MeshInstance3D.
static func apply(model: Node3D, clothes: PackedScene, look: GarmentLook) -> MeshInstance3D:
	var skeleton := model.find_child(SKELETON, true, false) as Skeleton3D
	assert(skeleton != null, "CharacterGarments: no skeleton in %s." % model.name)
	undress(skeleton)
	if look.body != null:
		var shaper := TrunkShaper.new()
		shaper.name = SHAPER
		shaper.shape = look.body
		skeleton.add_child(shaper)
	var body := skeleton.find_child(BODY, false, false) as MeshInstance3D
	if body != null:
		var tint := _material()
		tint.vertex_color_use_as_albedo = false
		tint.albedo_color = look.skin
		for s: int in body.mesh.get_surface_count():
			body.set_surface_override_material(s, tint)
	# Only saved resources are cached: their paths name them.
	var key: String = "%s|%s" % [clothes.resource_path, look.resource_path]
	var cached: bool = not clothes.resource_path.is_empty() and not look.resource_path.is_empty()
	var mesh: ArrayMesh = _meshes.get(key) if cached else null
	var skin: Skin = _skins.get(key) if cached else null
	if mesh == null:
		skin = Skin.new()
		mesh = clothes_mesh(clothes, look, skin)
		if cached:
			_meshes[key] = mesh
			_skins[key] = skin
	var garments := MeshInstance3D.new()
	garments.name = NODE
	garments.mesh = mesh
	garments.material_override = _material()
	skeleton.add_child(garments)
	garments.skin = skin
	garments.skeleton = garments.get_path_to(skeleton)
	return garments


## Takes off clothes and trunk shaping put on by `apply`, if any.
static func undress(skeleton: Skeleton3D) -> void:
	for old_name: String in [NODE, SHAPER]:
		var old: Node = skeleton.get_node_or_null(old_name)
		if old != null:
			skeleton.remove_child(old)
			old.queue_free()


## Every skinned surface of `clothes` in one mesh, coloured from `look`, with its bone
## indices remapped onto `skin`, which gets one named bind per bone used.
static func clothes_mesh(clothes: PackedScene, look: GarmentLook, skin: Skin) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var indices := PackedInt32Array()
	var bind_of: Dictionary[StringName, int] = {}
	var root: Node = clothes.instantiate()
	for mi: MeshInstance3D in _skinned(root):
		var remap: PackedInt32Array = _remap(mi, skin, bind_of)
		for s: int in mi.mesh.get_surface_count():
			var data: Array = mi.mesh.surface_get_arrays(s)
			var color: Color = color_for(mi.mesh.surface_get_material(s), look)
			var base: int = verts.size()
			var own_verts: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
			verts.append_array(own_verts)
			normals.append_array(data[Mesh.ARRAY_NORMAL] as PackedVector3Array)
			for i: int in own_verts.size():
				colors.append(color)
			var own_bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
			var own_weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
			var stride: int = own_bones.size() / own_verts.size()
			for i: int in own_verts.size():
				for j: int in 4:
					var at: int = i * stride + j
					bones.append(remap[own_bones[at]] if j < stride else 0)
					weights.append(own_weights[at] if j < stride else 0.0)
			for i: int in data[Mesh.ARRAY_INDEX] as PackedInt32Array:
				indices.append(base + i)
	root.free()
	var surface: Array = []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = verts
	surface[Mesh.ARRAY_NORMAL] = normals
	surface[Mesh.ARRAY_COLOR] = colors
	surface[Mesh.ARRAY_BONES] = bones
	surface[Mesh.ARRAY_WEIGHTS] = weights
	surface[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	return mesh


## The look's colour for a material, or MISSING. A material named SKIN (the face) takes
## the look's skin, so face and body always match.
static func color_for(material: Material, look: GarmentLook) -> Color:
	if material == null:
		return MISSING
	if material.resource_name == SKIN:
		return look.skin
	return look.colors.get(StringName(material.resource_name), MISSING)


## Material names of `clothes` that the look does not colour (empty when they match).
static func unknown_materials(clothes: PackedScene, look: GarmentLook) -> PackedStringArray:
	var out := PackedStringArray()
	var root: Node = clothes.instantiate()
	for mi: MeshInstance3D in _skinned(root):
		for s: int in mi.mesh.get_surface_count():
			var material: Material = mi.mesh.surface_get_material(s)
			if color_for(material, look) == MISSING:
				var label: String = material.resource_name if material != null else "<none>"
				if not out.has(label):
					out.append(label)
	root.free()
	return out


## Source bind index → index in `skin`, adding a named bind for each bone not yet there.
static func _remap(
	mi: MeshInstance3D, skin: Skin, bind_of: Dictionary[StringName, int]
) -> PackedInt32Array:
	var remap := PackedInt32Array()
	var source := mi.get_node_or_null(mi.skeleton) as Skeleton3D
	for i: int in mi.skin.get_bind_count():
		var bone_name: StringName = mi.skin.get_bind_name(i)
		if bone_name == &"" and source != null:
			bone_name = source.get_bone_name(mi.skin.get_bind_bone(i))
		if not bind_of.has(bone_name):
			bind_of[bone_name] = skin.get_bind_count()
			skin.add_named_bind(String(bone_name), mi.skin.get_bind_pose(i))
		remap.append(bind_of[bone_name])
	return remap


static func _skinned(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.skin != null:
			out.append(mi)
	return out


static func _material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 1.0
	mat.metallic_specular = 0.2
	return mat
