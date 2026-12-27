class_name SectorNpc
extends Node3D
## A character who stands at a layout marker and idles (F4 task 3): Vicaquirao at the
## lookout. No AI: the slice decides when they speak. Their look comes in task 10.

const WALK_CLIP: StringName = &"Walk"
## Speed (m/s) at which the feet of that clip do not slide.
const WALK_PACE: float = 1.4

@export var level: SectorLevel
## Layout marker to stand on, facing where the marker faces (markers face downhill).
@export var marker: StringName = &"Mentor"
## Optional: someone to turn towards once placed (who they talk to). Otherwise they face
## where the marker faces.
@export var face: Node3D
## Looping clip of the model's AnimationPlayer.
@export var idle_clip: StringName = &"Idle_Talking"
## Their name in the dialogues (translation key), so the camera finds them when they speak
## (DialogueFraming). Empty: they have no lines.
@export var speaker: StringName = &""
## Optional: how they look (F4 task 10), applied to their child model.
@export var look: CharacterLook

var _way: PackedVector3Array = PackedVector3Array()
var _speed: float = 0.0


func _ready() -> void:
	set_physics_process(false)
	assert(level != null, "SectorNpc needs the level.")
	if look != null:
		var model := find_child("Model", false, false) as Node3D
		if model != null:
			CharacterOutfit.apply(model, look)
	# After the level has built its markers.
	_place.call_deferred()
	_play(idle_clip)


func _physics_process(delta: float) -> void:
	var step: float = _speed * delta
	var to: Vector3 = _way[0] - global_position
	to.y = 0.0
	if to.length() > step:
		var ahead: Vector3 = global_position + to.normalized() * step
		var local: Vector3 = level.sector.to_local(ahead)
		face_towards(ahead)
		global_position = level.to_global_point(Vector2(local.x, local.z))
		return
	_way.remove_at(0)
	if _way.is_empty():
		set_physics_process(false)
		_play(idle_clip)
		_place()


## Walks along the navmesh to their marker, from wherever they are.
func walk_home(speed: float) -> void:
	_speed = speed
	_way = NavigationServer3D.map_get_path(
		get_world_3d().navigation_map, global_position, level.marker_position(marker), true
	)
	if _way.is_empty():
		_place()
		return
	_play(WALK_CLIP, speed / WALK_PACE)
	set_physics_process(true)


func is_walking() -> bool:
	return is_physics_processing()


## Turns to look at `at` (someone who comes to talk, F9 task 6).
func face_towards(at: Vector3) -> void:
	var to: Vector3 = at - global_position
	if Vector2(to.x, to.z).length_squared() > 0.0001:
		# The model's front is +Z.
		global_rotation.y = atan2(to.x, to.z)


func _place() -> void:
	var m: Marker3D = level.marker_node(marker)
	global_position = m.global_position
	global_rotation.y = m.global_rotation.y
	if face != null:
		var to: Vector3 = face.global_position - global_position
		# The model's front is +Z.
		global_rotation.y = atan2(to.x, to.z)
	reset_physics_interpolation()


func _play(clip: StringName, pace: float = 1.0) -> void:
	var anim := find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim != null and anim.has_animation(clip):
		anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		anim.play(clip, -1.0, pace)
