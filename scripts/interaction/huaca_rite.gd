class_name HuacaRite
extends Node
## An offering at a huaca and its brief vision (F4 task 4, GDD §8.4, §14.1): Cusi leaves
## the offering, gains a little stamina for good, and for a few seconds the fog rises and
## stone figures stand on the terraces below, then fade (a foreshadowing of the
## Pururaucas, never explained, GDD §3.3). The figures exist only during the vision.

signal offering_made(marker: StringName)
signal rite_finished

@export var tuning: HuacaRiteTuning
@export var level: SectorLevel
@export var player: PlayerController
@export var animator: CharacterAnimator
@export var stamina: StaminaComponent
@export var camera_rig: CameraController
## Optional: where the huaca's codex entry unlocks.
@export var codex: Codex
## Nodes that read combat input, paused while the rite plays.
@export var frozen: Array[Node] = []

var _figures: Node3D
var _playing: bool = false
## Markers where an offering has been made, this session or an earlier one.
var _offered: Array[StringName] = []


func _ready() -> void:
	assert(tuning != null and level != null and player != null, "HuacaRite: parts.")


func is_playing() -> bool:
	return _playing


## Whether an offering has been made at `marker` (F11 task 4: once per huaca).
func offered(marker: StringName) -> bool:
	return _offered.has(marker)


## Offerings made in an earlier session (F8 task 5): gives their stamina again, without
## the rite or the vision.
func restore_offerings(markers: Array[StringName]) -> void:
	for marker: StringName in markers:
		if not _offered.has(marker):
			_offered.append(marker)
	if stamina == null:
		return
	for marker: StringName in markers:
		stamina.add_bonus(tuning.stamina_bonus)


func perform(marker: StringName) -> void:
	assert(not _playing, "HuacaRite: already playing.")
	_playing = true
	if not _offered.has(marker):
		_offered.append(marker)
	PlayerHold.set_held(player, frozen, true)
	if animator != null:
		animator.play_oneshot_timed(tuning.offering_clip, tuning.offering_time)
	if stamina != null:
		stamina.add_bonus(tuning.stamina_bonus)
	offering_made.emit(marker)
	await get_tree().create_timer(tuning.offering_time, false).timeout
	await _vision(marker)
	if codex != null and tuning.codex_entry != &"":
		codex.unlock(tuning.codex_entry)
	PlayerHold.set_held(player, frozen, false)
	_playing = false
	rite_finished.emit()


## The figures' places on the layout (x, z) around the layout's huaca. Pure.
static func figure_places(layout: SectorLayout, t: HuacaRiteTuning) -> PackedVector2Array:
	return places_around(layout.huaca, t)


## The figures' places (x, z) around `origin`: an arc, or rows one behind the other, in
## the tuning's direction (0: downhill, +Z). Pure.
static func places_around(origin: Vector2, t: HuacaRiteTuning) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = t.seed
	var turn: float = deg_to_rad(t.direction_deg)
	var out := PackedVector2Array()
	if t.rows > 0:
		for r: int in t.rows:
			for c: int in t.per_row:
				var across: float = (c - (t.per_row - 1) * 0.5) * t.column_gap
				var along: float = t.distance_min + r * t.row_gap + rng.randf_range(-0.3, 0.3)
				out.append(origin + Vector2(across, along).rotated(-turn))
		return out
	for i: int in t.figures:
		var share: float = 0.5 if t.figures == 1 else float(i) / (t.figures - 1)
		var angle: float = deg_to_rad(lerpf(-t.arc_deg, t.arc_deg, share) * 0.5) + turn
		var dist: float = rng.randf_range(t.distance_min, t.distance_max)
		out.append(origin + Vector2(sin(angle), cos(angle)) * dist)
	return out


func _vision(marker: StringName) -> void:
	var env: Environment = level.environment
	var camera: Camera3D = player.camera
	var rest_density: float = env.fog_density
	var rest_color: Color = env.fog_light_color
	var rest_sky: float = env.fog_sky_affect
	var rest_far: float = camera.far if camera != null else 0.0
	var origin: Vector2 = _origin(marker)
	_raise_figures(origin)
	_face_figures(marker, origin)
	_walk_figures(origin)
	var up := create_tween().set_parallel()
	up.tween_property(env, ^"fog_density", tuning.fog_density, tuning.fade_in)
	up.tween_property(env, ^"fog_light_color", tuning.fog_color, tuning.fade_in)
	up.tween_property(env, ^"fog_sky_affect", 1.0, tuning.fade_in)
	if camera != null:
		up.tween_property(camera, ^"far", tuning.view_distance, tuning.fade_in).set_ease(
			Tween.EASE_OUT
		)
	for figure: Node in _figures.get_children():
		var mat: StandardMaterial3D = (figure as MeshInstance3D).material_override
		up.tween_property(mat, ^"albedo_color:a", 1.0, tuning.fade_in)
	await up.finished
	await get_tree().create_timer(tuning.hold, false).timeout
	var down := create_tween().set_parallel()
	down.tween_property(env, ^"fog_density", rest_density, tuning.fade_out)
	down.tween_property(env, ^"fog_light_color", rest_color, tuning.fade_out)
	down.tween_property(env, ^"fog_sky_affect", rest_sky, tuning.fade_out)
	if camera != null:
		down.tween_property(camera, ^"far", rest_far, tuning.fade_out).set_ease(Tween.EASE_IN)
	for figure: Node in _figures.get_children():
		var mat: StandardMaterial3D = (figure as MeshInstance3D).material_override
		down.tween_property(mat, ^"albedo_color:a", 0.0, tuning.fade_out)
	await down.finished
	env.fog_density = rest_density
	env.fog_light_color = rest_color
	env.fog_sky_affect = rest_sky
	if camera != null:
		camera.far = rest_far
	_figures.queue_free()
	_figures = null


## Where the vision stands around, on the layout: its huaca, or the offering's marker.
func _origin(marker: StringName) -> Vector2:
	if not tuning.around_marker:
		return level.layout.huaca
	var local: Vector3 = level.sector.to_local(level.marker_position(marker))
	return Vector2(local.x, local.z)


func _raise_figures(origin: Vector2) -> void:
	_figures = Node3D.new()
	_figures.name = "VisionFigures"
	level.sector.add_child(_figures)
	var layout: SectorLayout = level.layout
	var places: PackedVector2Array = places_around(origin, tuning)
	for i: int in places.size():
		var xz: Vector2 = places[i]
		var figure := MeshInstance3D.new()
		figure.name = "Figure%d" % i
		figure.mesh = _figure_mesh(tuning.seed + i)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tuning.figure_color, 0.0)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 1.0
		mat.vertex_color_use_as_albedo = false
		figure.material_override = mat
		figure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		figure.position = Vector3(xz.x, layout.height_at(xz.x, xz.y), xz.y)
		# Facing the huaca.
		var to: Vector2 = origin - xz
		figure.rotation.y = atan2(to.x, to.y)
		_figures.add_child(figure)


## The figures walk `advance` metres towards the huaca while the vision lasts.
func _walk_figures(origin: Vector2) -> void:
	if tuning.advance <= 0.0:
		return
	var time: float = tuning.fade_in + tuning.hold + tuning.fade_out
	var walk := create_tween().set_parallel()
	for figure: Node in _figures.get_children():
		var node := figure as Node3D
		var xz := Vector2(node.position.x, node.position.z)
		var to: Vector2 = xz + (origin - xz).normalized() * tuning.advance
		var end := Vector3(to.x, level.layout.height_at(to.x, to.y), to.y)
		walk.tween_property(node, ^"position", end, time)


## A standing stone shaped like a warrior: a tall body stone and a head stone. As a
## spearman (LANCER): a slimmer body, a head and the long spear held upright.
func _figure_mesh(seed: int) -> ArrayMesh:
	# A rock is 2 × radius × squash tall, standing on y = 0.
	var h: float = tuning.figure_height
	if tuning.shape == HuacaRiteTuning.Shape.LANCER:
		var torso: ArrayMesh = LowPolyMesh.rock(0.27, h * 0.78 / 0.54, seed, Color.WHITE, 0.15)
		var top: ArrayMesh = LowPolyMesh.rock(0.15, 1.0, seed + 50, Color.WHITE, 0.1)
		var spear: ArrayMesh = LowPolyMesh.box(Vector3(0.06, h * 1.7, 0.06), Color.WHITE)
		var at_top := Transform3D(Basis.IDENTITY, Vector3(0.0, h * 0.8, 0.0))
		var at_spear := Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0.32, h * 0.8, 0.1))
		return KitWalls.merge([[torso, Transform3D.IDENTITY], [top, at_top], [spear, at_spear]])
	var body: ArrayMesh = LowPolyMesh.rock(0.38, h * 0.8 / 0.76, seed, Color.WHITE, 0.2)
	var head: ArrayMesh = LowPolyMesh.rock(0.19, 1.0, seed + 50, Color.WHITE, 0.15)
	var at_head := Transform3D(Basis.IDENTITY, Vector3(0.0, h * 0.78, 0.0))
	return KitWalls.merge([[body, Transform3D.IDENTITY], [head, at_head]])


func _face_figures(marker: StringName, origin: Vector2) -> void:
	if camera_rig == null:
		return
	var huaca: Vector3 = level.marker_position(marker)
	var reach: float = tuning.distance_max
	if tuning.rows > 0:
		reach = tuning.distance_min + (tuning.rows - 1) * tuning.row_gap * 0.5
	var turn: float = deg_to_rad(tuning.direction_deg)
	var centre: Vector2 = origin + Vector2(sin(turn), cos(turn)) * reach
	var target: Vector3 = level.to_global_point(centre)
	var dir: Vector3 = target - huaca
	camera_rig.yaw = atan2(-dir.x, -dir.z)
	camera_rig.pitch = -0.12
	# Cusi turns to them too (the player's front is -Z).
	player.rotation.y = camera_rig.yaw
