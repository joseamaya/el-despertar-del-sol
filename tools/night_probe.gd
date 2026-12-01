class_name NightProbe
extends Node3D
## A test of the night in the Mobile renderer (F11 task 2), not part of the game: on a
## level it puts what will shine at Susurpuquio, so the night palettes can be judged and
## measured with it. A figure of light (the mannequin, emissive, no shadows), a crystal
## glowing in a pool, at most one local light at the pool, and the Chanca fires far away
## on the hills. Places are in the layout frame (x, z).

@export var level: SectorLevel
@export var model_scene: PackedScene
## Where the pool is; the figure stands on it.
@export var spring: Vector2 = Vector2(2.0, 64.0)
@export var local_light: bool = true
@export var fires: PackedVector2Array = PackedVector2Array()
@export var figure_color: Color = Color(0.85, 0.9, 1.0)
@export_range(0.0, 16.0, 0.1) var figure_energy: float = 2.5
@export var crystal_color: Color = Color(0.75, 0.9, 1.0)
@export var fire_color: Color = Color(1.0, 0.55, 0.2)
@export_range(0.0, 16.0, 0.1) var fire_energy: float = 4.0


func _ready() -> void:
	assert(level != null and model_scene != null, "NightProbe: parts.")
	# After the level has built the sector.
	_build.call_deferred()


func _build() -> void:
	var at: Vector3 = level.to_global_point(spring)
	var pool := MeshInstance3D.new()
	pool.name = "Pool"
	var disc := CylinderMesh.new()
	disc.top_radius = 1.4
	disc.bottom_radius = 1.4
	disc.height = 0.05
	pool.mesh = disc
	pool.material_override = _surface(Color(0.05, 0.08, 0.12), Color(0.0, 0.0, 0.0), 0.0, 0.05)
	add_child(pool)
	pool.global_position = at + Vector3.UP * 0.03
	var crystal := MeshInstance3D.new()
	crystal.name = "Crystal"
	var tablet := BoxMesh.new()
	tablet.size = Vector3(0.3, 0.02, 0.4)
	crystal.mesh = tablet
	crystal.material_override = _surface(crystal_color, crystal_color, 3.0, 0.1)
	add_child(crystal)
	crystal.global_position = at + Vector3.UP * 0.07
	var figure := model_scene.instantiate() as Node3D
	figure.name = "Figure"
	add_child(figure)
	figure.global_position = at + Vector3.UP * 0.1
	var glow: StandardMaterial3D = _surface(figure_color, figure_color, figure_energy, 0.4)
	for mesh: Node in figure.find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).material_override = glow
		(mesh as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if local_light:
		var light := OmniLight3D.new()
		light.name = "SpringLight"
		light.light_color = crystal_color
		light.light_energy = 2.0
		light.omni_range = 7.0
		light.shadow_enabled = false
		add_child(light)
		light.global_position = at + Vector3.UP * 1.2
	var fire_mat: StandardMaterial3D = _surface(fire_color, fire_color, fire_energy, 1.0)
	var ball := SphereMesh.new()
	ball.radius = 0.7
	ball.height = 1.4
	for i: int in fires.size():
		var fire := MeshInstance3D.new()
		fire.name = "Fire%d" % i
		fire.mesh = ball
		fire.material_override = fire_mat
		fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fire)
		fire.global_position = level.to_global_point(fires[i]) + Vector3.UP * 0.7


static func _surface(
	albedo: Color, emission: Color, energy: float, roughness: float
) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.roughness = roughness
	if energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = energy
	return mat
