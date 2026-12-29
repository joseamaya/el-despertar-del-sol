class_name VisionCrystal
extends MeshInstance3D
## The slab of crystal that falls into the spring (F11, F15): Molina's «tabla de cristal», a
## rough clear plate with worked edges. It turns as it falls, throws up the water, and lies
## at the bottom glowing faintly.

const SHADER: Shader = preload("res://resources/shaders/vision_crystal.gdshader")
## Its outline, in shares of half its width and depth: a plate, broken at two corners.
const OUTLINE: Array[Vector2] = [
	Vector2(-1.0, -0.62),
	Vector2(-0.7, -1.0),
	Vector2(0.55, -0.94),
	Vector2(1.0, -0.4),
	Vector2(0.92, 0.7),
	Vector2(0.3, 1.0),
	Vector2(-0.82, 0.88),
]
## Share of the outline that its worked faces keep.
const FACE: float = 0.8

var splash: GPUParticles3D

var _glass: ShaderMaterial


func build(size: Vector3, color: Color) -> void:
	mesh = plate(size)
	_glass = ShaderMaterial.new()
	_glass.shader = SHADER
	_glass.set_shader_parameter(&"tint", color)
	material_override = _glass
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_build_splash(color)


func set_glow(energy: float) -> void:
	_glass.set_shader_parameter(&"glow", energy)


## How it hangs `share` of the way down: it tumbles, and lands flat. Pure.
static func turn_at(share: float) -> Basis:
	var left: float = 1.0 - clampf(share, 0.0, 1.0)
	return Basis.from_euler(Vector3(left * 2.6 + 0.12, 0.4 + left * 4.2, left * 1.3))


## Two worked faces and a bevel round them, flat-shaded. Pure.
static func plate(size: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var half: Vector3 = size * 0.5
	var count: int = OUTLINE.size()
	for i: int in count:
		var a: Vector2 = OUTLINE[i]
		var b: Vector2 = OUTLINE[(i + 1) % count]
		var edge := [
			Vector3(a.x * half.x, 0.0, a.y * half.z), Vector3(b.x * half.x, 0.0, b.y * half.z)
		]
		for up: float in [1.0, -1.0]:
			var top := Vector3.UP * half.y * up
			var p: Vector3 = edge[0]
			var q: Vector3 = edge[1]
			var corners: Array[Vector3] = [p, q, q * FACE + top, p * FACE + top]
			_triangle(st, corners[0], corners[1], corners[2], up)
			_triangle(st, corners[0], corners[2], corners[3], up)
			_triangle(st, corners[3], corners[2], top, up)
	st.generate_normals()
	return st.commit()


static func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, up: float) -> void:
	for p: Vector3 in [a, b, c] if up > 0.0 else [a, c, b]:
		st.add_vertex(p)


func _build_splash(color: Color) -> void:
	var way := ParticleProcessMaterial.new()
	way.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	way.emission_ring_axis = Vector3.UP
	way.emission_ring_radius = 0.16
	way.emission_ring_inner_radius = 0.05
	way.emission_ring_height = 0.0
	way.direction = Vector3.UP
	way.spread = 24.0
	way.initial_velocity_min = 1.0
	way.initial_velocity_max = 3.1
	way.gravity = Vector3.DOWN * 7.0
	way.scale_min = 0.4
	way.scale_max = 1.4
	var drop := SphereMesh.new()
	drop.radius = 0.011
	drop.height = 0.034
	drop.radial_segments = 6
	drop.rings = 3
	var shine := StandardMaterial3D.new()
	shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shine.albedo_color = color
	drop.material = shine
	splash = GPUParticles3D.new()
	splash.name = "Splash"
	splash.top_level = true
	splash.amount = 70
	splash.lifetime = 0.95
	splash.one_shot = true
	splash.explosiveness = 0.96
	splash.emitting = false
	splash.process_material = way
	splash.draw_pass_1 = drop
	splash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(splash)


## It breaks the water at `at`, world space.
func strike(at: Vector3) -> void:
	splash.global_position = at
	splash.restart()
