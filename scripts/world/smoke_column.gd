class_name SmokeColumn
extends RefCounted
## Smoke that rises from a hearth, an offering or a far fire: one card that turns to the
## camera, drawn by smoke_column.gdshader.

const SHADER: String = "res://resources/shaders/smoke_column.gdshader"
## Half of the card's width, as a share of the height: room for the smoke to swing.
const REACH: float = 0.55


## Centred on its origin: place it at the fire plus half of `height`.
static func create(
	height: float, colour: Color, seed: float, rise_speed: float, opacity: float
) -> MeshInstance3D:
	var card := QuadMesh.new()
	card.size = Vector2(height * REACH * 2.0, height)
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADER) as Shader
	mat.set_shader_parameter(&"noise_map", TilingNoise.texture())
	mat.set_shader_parameter(&"smoke_color", colour)
	mat.set_shader_parameter(&"light_color", colour.lightened(0.45))
	mat.set_shader_parameter(&"seed", seed)
	mat.set_shader_parameter(&"column_height", height)
	mat.set_shader_parameter(&"rise_speed", rise_speed)
	mat.set_shader_parameter(&"opacity", opacity)
	mat.set_shader_parameter(&"reach", REACH)
	var node := MeshInstance3D.new()
	node.mesh = card
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The shader turns the card: it is culled as if it looked every way.
	var side: float = height * REACH
	node.custom_aabb = AABB(
		Vector3(-side, -height * 0.5, -side), Vector3(side * 2.0, height, side * 2.0)
	)
	return node


## Takes its light from the level: the side of the sun, and `share` of the colour of its air.
static func light(node: MeshInstance3D, p: PaletteTuning, share: float = 0.75) -> void:
	var mat := node.material_override as ShaderMaterial
	mat.set_shader_parameter(&"to_sun", PaletteMaterials.sun_direction(p))
	mat.set_shader_parameter(
		&"light_color", p.smoke.lerp(p.fog_color.lerp(p.sun_color, 0.35), share)
	)
