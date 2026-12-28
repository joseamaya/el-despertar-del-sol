class_name WeaponModel
extends MeshInstance3D
## Shows a weapon from Blender (F13 task 10) as one vertex-coloured surface: one draw call,
## shared by everyone who carries it.

const SHADER: String = "res://resources/shaders/weapon.gdshader"
## What a material of the model is made of: the shader reads it in the colour's alpha, in
## steps of SurfaceKind.STEP. 0: plain.
const MADE_OF: Dictionary[StringName, int] = {
	&"stone": 1,
	&"wood": 2,
	&"wood_charred": 2,
	&"cord": 3,
	&"cloth": 4,
	&"motif": 4,
	&"motif_dark": 4,
	&"hide": 5,
	&"palm": 6,
	&"metal": 7,
	&"metal_edge": 7,
}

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
	var part := StringName(material.resource_name)
	var colour: Color = weapon.colors.get(part, KitGlb.MISSING)
	if not weapon.relief:
		return colour
	return Color(colour, 1.0 - SurfaceKind.STEP * MADE_OF.get(part, 0))


static func _material(weapon: WeaponLook) -> Material:
	if weapon.relief:
		var shaded := ShaderMaterial.new()
		shaded.shader = load(SHADER) as Shader
		shaded.set_shader_parameter(&"surfaces", SurfaceKind.surfaces())
		shaded.set_shader_parameter(&"weave", load(SurfaceKind.WEAVE) as Texture2D)
		shaded.set_shader_parameter(&"roughness", weapon.roughness)
		if weapon.fired != Vector2.ZERO:
			shaded.set_shader_parameter(&"fired", weapon.fired)
			shaded.set_shader_parameter(&"charred", weapon.colors[&"wood_charred"])
		return shaded
	var out := StandardMaterial3D.new()
	out.vertex_color_use_as_albedo = true
	out.vertex_color_is_srgb = true
	out.roughness = weapon.roughness
	return out
