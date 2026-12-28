class_name DialogueFraming
extends Node
## Films the conversations (F15): each line cuts to a camera that shows the face of
## whoever speaks, over the side of the one listening, and the two turn to each other.
## The player's own camera stays where it was and comes back when nobody speaks nor
## waits for an answer. Lines of someone who is not there, or while a step shows a place
## (ViewFocus), keep the player's camera.

const PLAYER_SPEAKER: StringName = &"NAME_CUSI"
const HEAD_BONE: StringName = &"Head"
## Eyes over the feet, for a model without that bone.
const HEAD_HEIGHT: float = 1.6
const WORLD_AND_PEOPLE: int = 0b11
## The camera stays this far from what stops it.
const WALL_GAP: float = 0.25

@export var tuning: DialogueShotTuning
@export var dialogue: DialoguePlayer
@export var choice: ChoiceBox
@export var player: PlayerController
@export var camera_rig: CameraController
@export var view_focus: ViewFocus
## Who may speak in this level: SectorNpc, SectorCrowd and EscortParty nodes.
@export var cast: Array[Node] = []

var _camera: Camera3D
var _fill: OmniLight3D
## Who Cusi is talking to: the last one who spoke.
var _partner: Node3D
var _speaker: Node3D
## Where the shot has the heads, going after where they are; and the camera from the first.
var _from: Vector3
var _to: Vector3
var _eye: Vector3


func _ready() -> void:
	assert(tuning != null and dialogue != null and player != null, "DialogueFraming: parts.")
	assert(camera_rig != null, "DialogueFraming needs the player's camera.")
	_camera = Camera3D.new()
	_camera.name = "Shot"
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camera.attributes = _lens()
	add_child(_camera)
	_fill = OmniLight3D.new()
	_fill.name = "Fill"
	_fill.light_energy = tuning.fill_light
	_fill.light_color = tuning.fill_color
	_fill.light_specular = 0.0
	_fill.omni_range = tuning.distance * 1.6
	_fill.position = Vector3(0.0, 0.5, 0.0)
	_fill.visible = false
	_camera.add_child(_fill)
	dialogue.line_shown.connect(_on_line_shown)


func _process(delta: float) -> void:
	if not is_framing():
		return
	if not _is_talking() or not is_instance_valid(_speaker):
		release()
		return
	_from = CameraMath.follow(_from, head_of(_speaker), tuning.follow_sharpness, delta)
	_aim()


## Soft behind the speaker, if the tuning asks for it. The face stays sharp: the camera is
## always as far from it as the tuning says, or nearer.
func _lens() -> CameraAttributes:
	if tuning.blur <= 0.0:
		return null
	var out := CameraAttributesPractical.new()
	out.dof_blur_far_enabled = true
	out.dof_blur_far_distance = tuning.distance + tuning.blur_from
	out.dof_blur_far_transition = tuning.blur_over
	out.dof_blur_amount = tuning.blur
	return out


func is_framing() -> bool:
	return _camera.current


func camera() -> Camera3D:
	return _camera


## Back to the player's camera.
func release() -> void:
	_partner = null
	_cut_back()


## The body of `speaker` in this level, or null if they are not there to be seen.
func body_of(speaker: StringName) -> Node3D:
	if speaker == PLAYER_SPEAKER:
		return player
	for node: Node in cast:
		var body: Node3D = null
		if node is SectorNpc and (node as SectorNpc).speaker == speaker:
			body = node as SectorNpc
		elif node is SectorCrowd:
			body = (node as SectorCrowd).body_of(speaker)
		elif node is EscortParty:
			body = (node as EscortParty).body_of(speaker)
		if body != null and body.is_visible_in_tree():
			return body
	return null


## Where someone's head is, sitting or standing.
static func head_of(body: Node3D) -> Vector3:
	for node: Node in body.find_children("*", "Skeleton3D", true, false):
		var skeleton := node as Skeleton3D
		var bone: int = skeleton.find_bone(HEAD_BONE)
		if bone >= 0:
			return skeleton.global_transform * skeleton.get_bone_global_pose(bone).origin
	return body.global_position + Vector3.UP * HEAD_HEIGHT


func _is_talking() -> bool:
	return dialogue.is_playing() or (choice != null and choice.is_asking())


func _on_line_shown(_index: int) -> void:
	var speaker: Node3D = body_of(dialogue.current_line().speaker)
	if speaker != null and speaker != player:
		_partner = speaker
	if not is_instance_valid(_partner):
		_partner = null
	if speaker == null or _partner == null or _shows_a_place():
		_cut_back()
		return
	_film(speaker, _partner if speaker == player else player)


## Whether the step has turned the view to somewhere else than who is talking.
func _shows_a_place() -> bool:
	if view_focus == null or not view_focus.is_focused():
		return false
	var to: Vector3 = view_focus.focus_point() - _partner.global_position
	return Vector2(to.x, to.z).length() > tuning.look_at_reach


func _film(speaker: Node3D, listener: Node3D) -> void:
	_turn(speaker, listener)
	_turn(listener, speaker)
	_speaker = speaker
	_from = head_of(speaker)
	_to = head_of(listener)
	_eye = _clear_place(_from, _to, [speaker, listener]) - _from
	_camera.fov = tuning.fov
	_aim()
	_camera.make_current()
	_fill.visible = tuning.fill_light > 0.0


func _aim() -> void:
	_camera.global_transform = DialogueShot.aim(_from + _eye, _from, _to, tuning)


func _cut_back() -> void:
	_fill.visible = false
	if _camera.current:
		camera_rig.camera.make_current()


## The first place from where the speaker is seen; if all are blocked, the first one,
## brought in to before what blocks it.
func _clear_place(from: Vector3, to: Vector3, talking: Array[Node3D]) -> Vector3:
	var out: Array[RID] = []
	for body: Node3D in talking:
		if body is CollisionObject3D:
			out.append((body as CollisionObject3D).get_rid())
		for node: Node in body.find_children("*", "CollisionObject3D", true, false):
			out.append((node as CollisionObject3D).get_rid())
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
	var closest: Vector3 = Vector3.INF
	for eye: Vector3 in DialogueShot.places(from, to, tuning):
		var way: Vector3 = (eye - from).normalized()
		var query := PhysicsRayQueryParameters3D.create(
			from, eye + way * WALL_GAP, WORLD_AND_PEOPLE, out
		)
		var hit: Dictionary = space.intersect_ray(query)
		if hit.is_empty():
			return eye
		if not closest.is_finite():
			closest = (hit[&"position"] as Vector3) - way * WALL_GAP
	return closest


func _turn(body: Node3D, towards: Node3D) -> void:
	var to: Vector3 = towards.global_position - body.global_position
	if Vector2(to.x, to.z).length_squared() < 0.0001:
		return
	# Cusi's front is -Z; the models' is +Z.
	body.global_rotation.y = atan2(-to.x, -to.z) if body == player else atan2(to.x, to.z)
	body.reset_physics_interpolation()
