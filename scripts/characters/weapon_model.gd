class_name WeaponModel
extends MeshInstance3D
## Shows a weapon from Blender (F13 task 10) as one vertex-coloured surface: one draw call,
## shared by everyone who carries it.

## Built once per look (saved looks only: their paths name them).
static var _meshes: Dictionary[String, ArrayMesh] = {}

## Changing it once in the tree changes the weapon shown.
@export var look: WeaponLook:
	set(value):
		look = value
		if is_node_ready():
			mesh = mesh_for(look)


func _ready() -> void:
	assert(look != null and look.model != null, "WeaponModel needs a WeaponLook with a model.")
	mesh = mesh_for(look)


static func mesh_for(weapon: WeaponLook) -> ArrayMesh:
	var key: String = weapon.resource_path
	if _meshes.has(key):
		return _meshes[key]
	var out: ArrayMesh = KitGlb.merged(weapon.model, color_for.bind(weapon))
	out.surface_set_material(0, _material(weapon))
	if not key.is_empty():
		_meshes[key] = out
	return out


## The look's colour for a material of the model, or KitGlb.MISSING.
static func color_for(material: Material, weapon: WeaponLook) -> Color:
	if material == null:
		return KitGlb.MISSING
	return weapon.colors.get(StringName(material.resource_name), KitGlb.MISSING)


static func _material(weapon: WeaponLook) -> StandardMaterial3D:
	var out := StandardMaterial3D.new()
	out.vertex_color_use_as_albedo = true
	out.vertex_color_is_srgb = true
	out.roughness = weapon.roughness
	return out
