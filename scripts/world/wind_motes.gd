class_name WindMotes
extends GPUParticles3D
## Dry blades carried by the wind around the camera (F15): a few small, unshaded slivers in
## a box that travels with the view. Decoration only.

const BOX: Vector3 = Vector3(14.0, 2.5, 14.0)
const LIFETIME: float = 5.0
## Metres from the camera at which a blade is gone, and whole.
const NEAR_GONE: float = 3.0
const NEAR_WHOLE: float = 6.0
const BLADE: Vector2 = Vector2(0.09, 0.014)


static func create(p: PaletteTuning, tuning: AmbienceTuning) -> WindMotes:
	var node := WindMotes.new()
	node.name = "WindMotes"
	node.amount = tuning.motes
	node.lifetime = LIFETIME
	node.preprocess = LIFETIME
	node.local_coords = false
	node.top_level = true
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_aabb = AABB(BOX * -2.5, BOX * 5.0)
	var wind: Vector2 = tuning.wind()
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = BOX
	process.direction = Vector3(wind.x, 0.08, wind.y)
	process.spread = 12.0
	process.initial_velocity_min = tuning.gust_speed * 0.3
	process.initial_velocity_max = tuning.gust_speed * 0.7
	process.gravity = Vector3(0.0, -0.15, 0.0)
	process.angle_min = -180.0
	process.angle_max = 180.0
	process.angular_velocity_min = -220.0
	process.angular_velocity_max = 220.0
	process.scale_min = 0.5
	process.scale_max = 1.3
	process.turbulence_enabled = true
	process.turbulence_noise_strength = 1.2
	process.turbulence_noise_scale = 3.0
	node.process_material = process
	var quad := QuadMesh.new()
	quad.size = BLADE
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	# Unshaded: at night it dims like the backdrop.
	mat.albedo_color = Color(p.ichu_grass.lerp(p.fog_color, 0.25) * p.far_light, 1.0)
	# Right before the camera a sliver grew into a white bar across the view.
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
	mat.distance_fade_min_distance = NEAR_GONE
	mat.distance_fade_max_distance = NEAR_WHOLE
	quad.material = mat
	node.draw_pass_1 = quad
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return node


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		global_position = camera.global_position - camera.global_basis.z * 6.0
