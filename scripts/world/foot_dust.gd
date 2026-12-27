class_name FootDust
extends GPUParticles3D
## Dust rising at a body's feet when it runs or dodges on the ground (F15). Hangs from the
## body it follows and only reads its velocity.

const LIFETIME: float = 0.9
const PUFF: float = 0.8
## Opacity of one puff: many thin ones make the cloud.
const THICKNESS: float = 0.24
## Puffs per side in the picture, and the pixels of each.
const SHEET: int = 2
const FRAME: int = 64
## Speed at which the dust is at its thickest.
const FULL_SPEED: float = 7.5

static var _sheet: ImageTexture

var _body: CharacterBody3D
var _from_speed: float


static func attach(body: CharacterBody3D, p: PaletteTuning, tuning: AmbienceTuning) -> FootDust:
	var node := FootDust.new()
	node.name = "FootDust"
	node._body = body
	node._from_speed = tuning.dust_from_speed
	node.amount = maxi(1, roundi(tuning.dust_rate * LIFETIME))
	node.lifetime = LIFETIME
	node.local_coords = false
	node.emitting = false
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wind: Vector2 = tuning.wind()
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.16
	process.direction = Vector3(wind.x * 0.4, 1.0, wind.y * 0.4)
	process.spread = 40.0
	process.initial_velocity_min = 0.3
	process.initial_velocity_max = 0.8
	process.gravity = Vector3(wind.x * 0.6, -0.4, wind.y * 0.6)
	process.damping_min = 0.6
	process.damping_max = 1.2
	process.scale_min = 0.6
	process.scale_max = 1.2
	# Each puff is one of the four of the picture and keeps it.
	process.anim_offset_max = 1.0
	process.scale_curve = _curve(PackedVector2Array([Vector2(0, 0.3), Vector2(1, 1)]))
	process.alpha_curve = _curve(
		PackedVector2Array([Vector2(0, 0), Vector2(0.15, 1), Vector2(0.45, 0.6), Vector2(1, 0)])
	)
	process.color = Color(1, 1, 1, THICKNESS)
	node.process_material = process
	node.draw_pass_1 = _puff(p)
	body.add_child(node)
	return node


func _physics_process(_delta: float) -> void:
	var speed: float = Vector2(_body.velocity.x, _body.velocity.z).length()
	emitting = wants_dust(speed, _body.is_on_floor(), _from_speed)
	amount_ratio = clampf(speed / FULL_SPEED, 0.2, 1.0)


## Only someone on the ground and fast enough raises dust. Pure.
static func wants_dust(speed: float, on_floor: bool, from_speed: float) -> bool:
	return on_floor and speed >= from_speed


static func _curve(points: PackedVector2Array) -> CurveTexture:
	var curve := Curve.new()
	for at: Vector2 in points:
		curve.add_point(at)
	var map := CurveTexture.new()
	map.curve = curve
	return map


static func _puff(p: PaletteTuning) -> QuadMesh:
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.particles_anim_h_frames = SHEET
	mat.particles_anim_v_frames = SHEET
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(p.earth.lightened(0.12) * p.far_light, 1.0)
	mat.albedo_texture = _puffs()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * PUFF
	# Standing on its lower edge: centred, the ground cut every puff in a straight line.
	quad.center_offset = Vector3(0.0, PUFF * 0.42, 0.0)
	quad.material = mat
	return quad


## Four torn puffs in one picture: round and even, they read as a row of discs.
static func _puffs() -> ImageTexture:
	if _sheet != null:
		return _sheet
	var noise: Image = TilingNoise.image()
	var side: int = SHEET * FRAME
	var image := Image.create_empty(side, side, true, Image.FORMAT_RGBA8)
	for y: int in side:
		for x: int in side:
			var at := Vector2(x % FRAME + 0.5, y % FRAME + 0.5) / FRAME * 2.0 - Vector2.ONE
			var torn: float = noise.get_pixel(x * 2, y * 2).r
			var body: float = smoothstep(1.0, 0.1, at.length() + (0.5 - torn) * 0.9)
			var edge: float = smoothstep(1.0, 0.7, at.length())
			image.set_pixel(x, y, Color(1, 1, 1, body * edge))
	image.generate_mipmaps()
	_sheet = ImageTexture.create_from_image(image)
	return _sheet
