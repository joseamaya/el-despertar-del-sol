class_name CharacterOutfit
extends Node
## Dresses a UAL mannequin model with a CharacterLook (F4 task 10): tints its body and
## joint surfaces and hangs the look's pieces from their bones, all in one skinned mesh.
## Static `apply` is also used by code that builds characters (the comuneros at the pass).

const SKELETON: String = "GeneralSkeleton"
const BODY: String = "Mannequin"
const PREFIX: String = "Outfit_"
## The node holding all the pieces.
const PIECES: String = PREFIX + "Pieces"
## The socket holding the look's weapon when the scene has none of its own.
const WEAPON: String = PREFIX + "Weapon"
const WEAPON_BONE: StringName = &"RightHand"
## Where the hand grips, as in the warriors' scenes.
const WEAPON_GRIP: Vector3 = Vector3(0.0, 0.08, 0.0)

## Built once per look and shared by everyone who wears it (F11 task 8: dressing five allies
## and three Chancas in one frame rebuilt the same mesh eight times, a ~30 ms hitch as a fight
## started). Every UAL mannequin has the same skeleton, so the mesh and its skin fit all.
static var _meshes: Dictionary[CharacterLook, ArrayMesh] = {}
static var _skins: Dictionary[CharacterLook, Skin] = {}
static var _colours: Dictionary[Color, StandardMaterial3D] = {}
static var _pieces: StandardMaterial3D
static var _turn: int = 0

@export var look: CharacterLook
## Looks to take turns at, `look` among them, so that a party is not the same man several
## times. Someone else in the same scene (an ally in a warrior's body) brings a look that is
## not here, and keeps it.
@export var variants: Array[CharacterLook] = []
## The imported model (the node holding the skeleton).
@export var model: Node3D


func _ready() -> void:
	assert(look != null and model != null, "CharacterOutfit: look and model.")
	if look in variants:
		_turn += 1
		look = variants[_turn % variants.size()]
	apply(model, look)


## Dresses `model`; dressing again replaces the previous outfit, clothes from Blender
## included. All the pieces go in one mesh skinned to the skeleton, each vertex bound to its
## piece's bone, so a character costs one draw call for its clothes instead of one per piece
## (F10 task 1).
static func apply(model: Node3D, look: CharacterLook) -> void:
	var skeleton := model.find_child(SKELETON, true, false) as Skeleton3D
	assert(skeleton != null, "CharacterOutfit: no skeleton in %s." % model.name)
	var body := skeleton.find_child(BODY, false, false) as MeshInstance3D
	if body != null:
		body.set_surface_override_material(0, _material(look.skin))
		body.set_surface_override_material(1, _material(look.joints))
	for child: Node in skeleton.get_children():
		if child.name.begins_with(PREFIX):
			skeleton.remove_child(child)
			child.queue_free()
	# Clothes from Blender (F12 task 5) go on after the tint: they tint the body themselves.
	if look.clothes != null:
		CharacterGarments.apply(model, look.clothes, look.garments)
	else:
		CharacterGarments.undress(skeleton)
	if look.weapon != null:
		_arm(skeleton, look.weapon)
	if look.parts.is_empty():
		return
	if not _meshes.has(look):
		var built := Skin.new()
		_meshes[look] = outfit_mesh(look, skeleton, built)
		_skins[look] = built
	var outfit := MeshInstance3D.new()
	outfit.name = PIECES
	outfit.mesh = _meshes[look]
	outfit.material_override = _pieces_material()
	skeleton.add_child(outfit)
	outfit.skin = _skins[look]
	outfit.skeleton = outfit.get_path_to(skeleton)


## Puts `weapon` in the right hand: in the place of the scene's own weapon, or in a new socket.
static func _arm(skeleton: Skeleton3D, weapon: WeaponLook) -> void:
	for node: Node in skeleton.find_children("*", "BoneAttachment3D", false, false):
		if (node as BoneAttachment3D).bone_name != String(WEAPON_BONE):
			continue
		for held: Node in node.find_children("*", "MeshInstance3D", true, false):
			if held is WeaponModel:
				(held as WeaponModel).look = weapon
				return
	var socket := BoneAttachment3D.new()
	socket.name = WEAPON
	socket.bone_name = WEAPON_BONE
	var model := WeaponModel.new()
	model.look = weapon
	model.position = WEAPON_GRIP
	socket.add_child(model)
	skeleton.add_child(socket)


## The pieces of `look` in one mesh, posed at the skeleton's rest, coloured per vertex and
## weighted fully to their bones; fills `skin` with one bind per bone used. Pure apart from
## `skin`.
static func outfit_mesh(look: CharacterLook, skeleton: Skeleton3D, skin: Skin) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var indices := PackedInt32Array()
	var bind_of: Dictionary[StringName, int] = {}
	for part: LookPart in look.parts:
		var bone: int = skeleton.find_bone(part.bone)
		assert(bone >= 0, "CharacterOutfit: no bone %s." % part.bone)
		var rest: Transform3D = skeleton.get_bone_global_rest(bone)
		if not bind_of.has(part.bone):
			bind_of[part.bone] = skin.get_bind_count()
			skin.add_named_bind(String(part.bone), rest.affine_inverse())
		var local := Transform3D(Basis.from_euler(part.rotation_deg * (PI / 180.0)), part.offset)
		var xf: Transform3D = rest * local
		var arrays: Array = (mesh_for(part) as PrimitiveMesh).get_mesh_arrays()
		var base: int = verts.size()
		for v: Vector3 in arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array:
			verts.append(xf * v)
			colors.append(part.color)
			bones.append_array([bind_of[part.bone], 0, 0, 0])
			weights.append_array([1.0, 0.0, 0.0, 0.0])
		for n: Vector3 in arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array:
			normals.append((xf.basis * n).normalized())
		for i: int in arrays[Mesh.ARRAY_INDEX] as PackedInt32Array:
			indices.append(base + i)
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


## The mesh of a piece. Pure.
static func mesh_for(part: LookPart) -> Mesh:
	match part.shape:
		LookPart.Shape.CYLINDER, LookPart.Shape.DISC:
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = part.size.x
			cylinder.bottom_radius = part.size.x
			cylinder.height = part.size.y
			cylinder.radial_segments = 12 if part.shape == LookPart.Shape.DISC else 10
			cylinder.rings = 1
			return cylinder
		LookPart.Shape.RING:
			var ring := TorusMesh.new()
			ring.inner_radius = part.size.x
			ring.outer_radius = part.size.y
			ring.rings = 16
			ring.ring_segments = 6
			return ring
	var box := BoxMesh.new()
	box.size = part.size
	return box


static func _pieces_material() -> StandardMaterial3D:
	if _pieces == null:
		_pieces = _new_material(Color.WHITE)
		_pieces.vertex_color_use_as_albedo = true
		_pieces.vertex_color_is_srgb = true
	return _pieces


static func _material(color: Color) -> StandardMaterial3D:
	if not _colours.has(color):
		_colours[color] = _new_material(color)
	return _colours[color]


static func _new_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	return mat
