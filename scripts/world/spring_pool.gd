class_name SpringPool
extends Node3D
## The spring at Susurpuquio (F11 task 3a, docs/fases/F11-diseno-susurpuquio.md §2): a
## round pool of low pirca on a layout marker, still water inside and the one local light
## of the night, off until the vision turns it on (task 3b).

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


## Light from within the water, 0 (none) and up (the crystal falling, task 3b).
func set_inner_light(energy: float) -> void:
	inner_light = energy
	if _material != null:
		_material.set_shader_parameter(&"inner_light", energy)


## The water's surface, world space.
func water_position() -> Vector3:
	return water.global_position


func _build() -> void:
	var at: Vector3 = level.marker_position(marker)
	global_position = at
	var rim_radius: float = tuning.radius + KitWalls.BOUNDARY_THICKNESS * 0.5
	var rim_mesh: ArrayMesh = KitWalls.corral(
		rim_radius, tuning.rim_height, 0.0, 140, level.palette
	)
	SectorBuilder.add_mesh(self, "Rim", rim_mesh, level.palette, Vector3.ZERO)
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
	light.position = Vector3.UP * tuning.light_height
	light.visible = vision_light
	add_child(light)
