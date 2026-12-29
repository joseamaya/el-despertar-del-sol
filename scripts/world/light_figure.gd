class_name LightFigure
extends Node3D
## The figure of light that stands over the spring of Susurpuquio (F15, SpringVision): a
## person of light, with drops that rise from the water and mist around. It gathers from the
## water and goes back to it. Who it is is never said (GDD §3.3): nothing on it names it.

const FIGURE_SHADER: Shader = preload("res://resources/shaders/vision_figure.gdshader")
const AURA_SHADER: Shader = preload("res://resources/shaders/vision_aura.gdshader")
const FOG_SHADER: Shader = preload("res://resources/shaders/fog_bank.gdshader")
const SKIN_TEXTURE: Texture2D = preload("res://assets/characters/people/skin_man.png")
## The part of VisionFigure's shader that each mesh of the person is.
const PARTS: Dictionary[String, int] = {
	CharacterGarments.NODE: 0, CharacterGarments.SKIN_NODE: 1, CharacterGarments.HAIR_NODE: 2
}
const BLINK: StringName = &"blink"

var model: Node3D
var drops: GPUParticles3D

var _tuning: VisionTuning
var _material: Array[ShaderMaterial] = []
var _aura: ShaderMaterial
var _mist: ShaderMaterial
var _skin: MeshInstance3D
var _amount: float = 0.0


## `front`: towards who sees it, on the ground.
func build(
	tuning: VisionTuning, model_scene: PackedScene, person: PackedScene, front: Vector3
) -> void:
	_tuning = tuning
	model = model_scene.instantiate() as Node3D
	model.name = "Model"
	add_child(model)
	CharacterGarments.apply(model, person, GarmentLook.new())
	model.scale = Vector3.ONE * tuning.figure_scale
	# The mannequin's front is +Z.
	model.rotation.y = atan2(front.x, front.z)
	var skeleton := model.find_child(CharacterGarments.SKELETON, true, false) as Skeleton3D
	for part: String in PARTS:
		var mesh := skeleton.get_node(part) as MeshInstance3D
		mesh.material_override = _light_of(PARTS[part], front)
	# It is light: no shadow falls from it.
	for mesh: Node in model.find_children("*", "GeometryInstance3D", true, false):
		(mesh as GeometryInstance3D).cast_shadow = (GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	_skin = skeleton.get_node(CharacterGarments.SKIN_NODE) as MeshInstance3D
	# It does not blink: its eyes open once.
	var blinker: Node = skeleton.get_node_or_null(CharacterGarments.BLINKER)
	if blinker != null:
		blinker.free()
	var arms := OpenArms.new()
	arms.name = "OpenArms"
	arms.degrees = tuning.arms_open
	skeleton.add_child(arms)
	var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim != null and anim.has_animation(tuning.figure_clip):
		anim.play(tuning.figure_clip, -1.0, tuning.figure_pace)
	_build_air()
	_build_drops()
	set_air(0.0)
	set_eyes(0.0)
	set_amount(0.0)


## How much of it is there, 0 (only water) to 1.
func set_amount(amount: float) -> void:
	_amount = amount
	for mat: ShaderMaterial in _material:
		mat.set_shader_parameter(&"gather", amount)
	model.visible = amount > 0.0


func amount() -> float:
	return _amount


## The air over the water: its glow and its mist, 0 to 1. They come before the figure does.
func set_air(share: float) -> void:
	_aura.set_shader_parameter(&"strength", _tuning.aura * share)
	_mist.set_shader_parameter(&"opacity", _tuning.mist * share)
	drops.emitting = share > 0.05


## 0: shut; 1: open.
func set_eyes(open: float) -> void:
	var shape: int = _skin.find_blend_shape_by_name(BLINK)
	if shape >= 0:
		_skin.set_blend_shape_value(shape, 1.0 - open)


func _light_of(part: int, front: Vector3) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = FIGURE_SHADER
	mat.set_shader_parameter(&"part", part)
	mat.set_shader_parameter(&"weave", CharacterGarments.WEAVE)
	mat.set_shader_parameter(&"detail", SKIN_TEXTURE)
	mat.set_shader_parameter(&"locks", CharacterGarments.LOCKS)
	mat.set_shader_parameter(&"tufts", CharacterGarments.TUFTS)
	mat.set_shader_parameter(&"noise_map", TilingNoise.texture())
	mat.set_shader_parameter(&"bright", _tuning.figure_color)
	mat.set_shader_parameter(&"shade", _tuning.figure_shade)
	mat.set_shader_parameter(&"edge", _tuning.figure_edge)
	mat.set_shader_parameter(&"glow", _tuning.figure_glow)
	mat.set_shader_parameter(&"sway", _tuning.figure_sway)
	mat.set_shader_parameter(&"foot", global_position.y)
	mat.set_shader_parameter(&"tall", _tuning.figure_scale * 1.75)
	mat.set_shader_parameter(&"front", front)
	_material.append(mat)
	return mat


func _build_air() -> void:
	_aura = ShaderMaterial.new()
	_aura.shader = AURA_SHADER
	_aura.set_shader_parameter(&"noise_map", TilingNoise.texture())
	_aura.set_shader_parameter(&"tint", _tuning.figure_edge)
	_card("Aura", _tuning.aura_size, _aura, Vector3.ZERO)
	_mist = ShaderMaterial.new()
	_mist.shader = FOG_SHADER
	_mist.set_shader_parameter(&"noise_map", TilingNoise.texture())
	_mist.set_shader_parameter(&"fog_color", _tuning.mist_color)
	_mist.set_shader_parameter(&"span", 5.0)
	_mist.set_shader_parameter(&"top_fade", 1.0)
	_mist.set_shader_parameter(&"drift", 0.25)
	_mist.set_shader_parameter(&"near_fade", Vector2(0.8, 2.6))
	for i: int in _tuning.mist_banks:
		var turn: float = TAU * i / _tuning.mist_banks
		var far: float = _tuning.mist_ring * (1.0 if i % 2 == 0 else 0.55)
		var at := Vector3(cos(turn) * far, -0.25, sin(turn) * far)
		_card("Mist%d" % i, _tuning.mist_size, _mist, at)
	_aura.set_shader_parameter(&"strength", 0.0)
	_mist.set_shader_parameter(&"opacity", 0.0)


func _card(title: String, size: Vector2, mat: ShaderMaterial, at: Vector3) -> void:
	var quad := QuadMesh.new()
	quad.size = size
	quad.center_offset = Vector3(0.0, size.y * 0.5, 0.0)
	var card := MeshInstance3D.new()
	card.name = title
	card.mesh = quad
	card.material_override = mat
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.position = at
	# It turns in the shader.
	card.custom_aabb = AABB(
		Vector3(-size.x, 0.0, -size.x), Vector3(size.x * 2.0, size.y, size.x * 2.0)
	)
	add_child(card)


## Drops of the spring that rise around it and hang in the air.
func _build_drops() -> void:
	var way := ParticleProcessMaterial.new()
	way.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	way.emission_ring_axis = Vector3.UP
	way.emission_ring_radius = 1.25
	way.emission_ring_inner_radius = 0.25
	way.emission_ring_height = 0.02
	way.direction = Vector3.UP
	way.spread = 6.0
	way.initial_velocity_min = 0.15
	way.initial_velocity_max = 0.75
	way.gravity = Vector3.ZERO
	way.damping_min = 0.02
	way.damping_max = 0.1
	way.scale_min = 0.35
	way.scale_max = 1.3
	way.orbit_velocity_min = 0.0
	way.orbit_velocity_max = 0.0
	var fade := Curve.new()
	fade.add_point(Vector2(0.0, 0.0))
	fade.add_point(Vector2(0.12, 1.0))
	fade.add_point(Vector2(0.75, 0.8))
	fade.add_point(Vector2(1.0, 0.0))
	var sizes := CurveTexture.new()
	sizes.curve = fade
	way.scale_curve = sizes
	var drop := SphereMesh.new()
	drop.radius = _tuning.drop_size
	drop.height = _tuning.drop_size * 2.6
	drop.radial_segments = 6
	drop.rings = 3
	var shine := StandardMaterial3D.new()
	shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shine.albedo_color = _tuning.figure_edge * 1.4
	shine.disable_fog = true
	drop.material = shine
	drops = GPUParticles3D.new()
	drops.name = "Drops"
	drops.amount = _tuning.drops
	drops.lifetime = 4.5
	drops.process_material = way
	drops.draw_pass_1 = drop
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drops.visibility_aabb = AABB(Vector3(-2.0, -0.2, -2.0), Vector3(4.0, 4.5, 4.0))
	drops.emitting = false
	add_child(drops)
