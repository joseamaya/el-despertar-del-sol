class_name SpringPool
extends Node3D
## The spring at Susurpuquio (F11 task 3a, docs/fases/F11-diseno-susurpuquio.md §2): a
## round pool of low pirca on a layout marker, still water inside and the one local light
## of the night, off until the vision turns it on (task 3b).

## Seconds until the rings are gone.
const RINGS: float = 8.0

@export var level: SectorLevel
@export var tuning: SpringTuning
## The layout marker the pool stands on.
@export var marker: StringName = &"Fuente"
## How it starts: the vision's light off and no light in the water (the tools turn them on
## to judge and measure them, LookPreset).
@export var vision_light: bool = false
@export_range(0.0, 16.0, 0.1) var inner_light: float = 0.0

var water: MeshInstance3D
var light: OmniLight3D

var _material: ShaderMaterial


func _ready() -> void:
	assert(level != null and tuning != null, "SpringPool: parts.")
	# After the level has built the sector.
	_build.call_deferred()


## The light of the vision: on only while it lasts (it costs ~15 % of the frame rate).
func set_vision_light(on: bool) -> void:
	vision_light = on
	if light != null:
		light.visible = on


## The one light there is grows from the water's to the figure's, 0 to 1: two at once cost
## twice, and this one throws Cusi's shadow behind him (F15).
func set_cast(share: float, color: Color, energy: float, reach: float, at: Vector3) -> void:
	if light == null:
		return
	light.light_color = tuning.light_color.lerp(color, share)
	light.light_energy = lerpf(tuning.light_energy, energy, share)
	light.omni_range = lerpf(tuning.light_range, reach, share)
	light.position = (Vector3.UP * tuning.light_height).lerp(at, share)
	light.shadow_enabled = share > 0.0


## Light from within the water, 0 (none) and up (the crystal falling, task 3b).
func set_inner_light(energy: float) -> void:
	inner_light = energy
	if _material != null:
		_material.set_shader_parameter(&"inner_light", energy)


## Something falls into the water, or rises from it: rings from the middle.
func strike() -> void:
	if _material == null:
		return
	var rings: Tween = create_tween()
	rings.tween_method(_set_struck, 0.0, RINGS, RINGS)


func _set_struck(time: float) -> void:
	_material.set_shader_parameter(&"struck", time)


## The water's surface, world space.
func water_position() -> Vector3:
	return water.global_position


func _build() -> void:
	var at: Vector3 = level.marker_position(marker)
	global_position = at
	var rim_radius: float = tuning.radius + KitWalls.BOUNDARY_THICKNESS * 0.5
	var rim_mesh: ArrayMesh = _rolled_rim(rim_radius)
	SectorBuilder.add_mesh(self, "Rim", rim_mesh, level.palette, Vector3.ZERO)
	_pack_earth(rim_radius)
	# A solid drum: Cusi kneels at the rim, he does not step into the water.
	var body: StaticBody3D = SectorBuilder.static_body(self, "RimBody")
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = rim_radius + KitWalls.BOUNDARY_THICKNESS * 0.5
	cyl.height = tuning.rim_height
	col.shape = cyl
	col.position = Vector3.UP * tuning.rim_height * 0.5
	body.add_child(col)
	water = MeshInstance3D.new()
	water.name = "Water"
	var disc := CylinderMesh.new()
	disc.top_radius = tuning.radius + 0.05
	disc.bottom_radius = tuning.radius + 0.05
	disc.height = 0.02
	disc.radial_segments = 24
	disc.rings = 1
	disc.cap_bottom = false
	water.mesh = disc
	_material = tuning.water_material()
	_material.set_shader_parameter(&"pool_radius", tuning.radius + 0.05)
	_material.set_shader_parameter(&"inner_light", inner_light)
	water.material_override = _material
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.position = Vector3.UP * (tuning.rim_height - tuning.water_drop)
	add_child(water)
	light = OmniLight3D.new()
	light.name = "VisionLight"
	light.light_color = tuning.light_color
	light.light_energy = tuning.light_energy
	light.omni_range = tuning.light_range
	light.shadow_enabled = false
	light.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
	light.position = Vector3.UP * tuning.light_height
	light.visible = vision_light
	add_child(light)


## The earth packed behind the stones: no daylight between them.
func _pack_earth(radius: float) -> void:
	var drum := CylinderMesh.new()
	drum.top_radius = radius
	drum.bottom_radius = radius
	drum.height = tuning.rim_height * 0.86
	drum.radial_segments = 24
	drum.rings = 1
	drum.cap_top = false
	drum.cap_bottom = false
	var earth := StandardMaterial3D.new()
	earth.albedo_color = level.palette.stone_dark.darkened(0.55)
	earth.roughness = 1.0
	earth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pack := MeshInstance3D.new()
	pack.name = "Earth"
	pack.mesh = drum
	pack.material_override = earth
	pack.position = Vector3.UP * drum.height * 0.5
	add_child(pack)


## Two courses of rolled stones, each its own size and lie, bedded in the ground: a spring
## walled by hand, not a cut rim.
func _rolled_rim(radius: float) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 140
	var parts: Array[Array] = []
	for course: int in 2:
		var tall: float = tuning.rim_height * (0.78 if course == 0 else 0.62)
		var middle: float = tuning.rim_height * (0.26 if course == 0 else 0.7)
		var at: float = 0.13 * course
		var end: float = at + TAU - 0.12
		while at < end:
			var wide: float = rng.randf_range(0.3, 0.5)
			var stone: ArrayMesh = BlenderKit.piece(
				"canto_rodado", "p%d" % rng.randi_range(0, 2), level.palette
			)
			var box: AABB = stone.get_aabb()
			var size := Vector3(wide * 1.12, tall * rng.randf_range(0.9, 1.15), 0.42)
			var angle: float = at + wide * 0.5 / radius
			var turn := Basis(Vector3.UP, angle + rng.randf_range(-0.14, 0.14))
			turn = turn * Basis(Vector3.BACK, rng.randf_range(-0.16, 0.16))
			if rng.randf() < 0.5:
				turn = turn * Basis(Vector3.UP, PI)
			var fit: Basis = turn * Basis.from_scale(size / box.size)
			var out: float = radius + rng.randf_range(-0.02, 0.05) - 0.03 * course
			var where := Vector3(sin(angle) * out, middle, cos(angle) * out)
			parts.append([stone, Transform3D(fit, where - fit * box.get_center())])
			at += wide * 0.88 / radius
	return KitWalls.merge(parts)
