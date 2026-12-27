class_name FilmPlaythroughDriver
extends SlicePlaythroughDriver
## The slice bot at a viewer's pace: it turns the camera instead of snapping it, and leaves
## each line of dialogue on screen as long as it takes to read. Not part of the game:
## tools/chapter_playthrough.gd adds it.

## Characters read per second, the shortest a line stays, and what is added to every one.
const CHARS_PER_SECOND: float = 17.0
const SHORTEST: float = 2.5
const PAUSE: float = 0.8
## How fast the camera turns (1/s), and how far off (rad) it may be to start walking.
const TURN_SHARPNESS: float = 5.0
const WALK_WITHIN: float = 0.9
## How far off a foe may be to be locked.
const LOCK_WITHIN: float = 0.3
## Pushing forward without moving this long: someone is in the way; step aside this long.
const BLOCKED_AFTER: float = 0.6
const NEXT_CORNER: float = 0.7
const SIDESTEP: float = 0.5

var _still: float = 0.0
var _aside: float = 0.0
var _side: StringName = &"move_left"
var _last: Vector3 = Vector3.ZERO


static func reading_time(text: String) -> float:
	return maxf(SHORTEST, PAUSE + text.length() / CHARS_PER_SECOND)


## The next corner of the way to `point` on the level's navigation mesh; `point` itself
## once there is none left.
static func corner_to(at: SectorLevel, point: Vector3) -> Vector3:
	var from: Vector3 = at.player.global_position
	var map: RID = at.navigation.get_navigation_map()
	for corner: Vector3 in NavigationServer3D.map_get_path(map, from, point, true):
		if Vector2(corner.x - from.x, corner.z - from.z).length() > NEXT_CORNER:
			return corner
	return point


## Turns `level`'s camera towards `point` and walks once it nearly faces it.
static func turn_and_walk(at: SectorLevel, point: Vector3, delta: float) -> void:
	var to: Vector3 = point - at.player.global_position
	var yaw: float = atan2(-to.x, -to.z)
	var rig: CameraController = at.camera_rig
	rig.yaw = lerp_angle(rig.yaw, yaw, 1.0 - exp(-TURN_SHARPNESS * delta))
	if absf(angle_difference(rig.yaw, yaw)) < WALK_WITHIN:
		Input.action_press(ACTION_FORWARD)
	else:
		Input.action_release(ACTION_FORWARD)


## Someone standing in the way: steps around them, a little to each side in turn.
func _physics_process(delta: float) -> void:
	_aside -= delta
	var at: Vector3 = level.player.global_position
	var walking: bool = Input.is_action_pressed(ACTION_FORWARD) and not level.player.is_held()
	_still = _still + delta if walking and at.distance_to(_last) < 0.01 else 0.0
	_last = at
	if _still > BLOCKED_AFTER:
		_still = 0.0
		_aside = SIDESTEP
		_side = &"move_left" if _side == &"move_right" else &"move_right"
	if _aside > 0.0:
		Input.action_press(_side)
	else:
		Input.action_release(_side)
	super._physics_process(delta)


func _read_time() -> float:
	return reading_time(dialogue.box.shown_text())


func _head_to(point: Vector3) -> void:
	var lock := level.player.get_node(^"LockOn") as LockOnController
	if lock.is_locked():
		Input.action_press(ACTION_FORWARD)
		return
	turn_and_walk(level, corner_to(level, point), get_physics_process_delta_time())


## A foe can only be locked on camera: with one close and out of sight, turn first.
func _fight_or_walk(zone: Vector3, delta: float) -> void:
	var enemy: EnemyController = _nearest_enemy()
	if enemy != null and enemy.distance_to(level.player.global_position) <= FIGHT_RANGE:
		if not _faces(enemy, delta):
			return
	super._fight_or_walk(zone, delta)


func _train(step: SliceStep, delta: float) -> void:
	var trainer: EnemyController = drill.trainer() if drill != null else null
	if trainer != null and not _faces(trainer, delta):
		return
	super._train(step, delta)


## Whether someone is locked or in front of the camera; turns it towards `foe` if not.
func _faces(foe: EnemyController, delta: float) -> bool:
	if (level.player.get_node(^"LockOn") as LockOnController).is_locked():
		return true
	var to: Vector3 = foe.global_position - level.player.global_position
	var yaw: float = atan2(-to.x, -to.z)
	if absf(angle_difference(level.camera_rig.yaw, yaw)) < LOCK_WITHIN:
		return true
	Input.action_release(ACTION_ATTACK)
	Input.action_release(ACTION_FORWARD)
	level.camera_rig.yaw = lerp_angle(
		level.camera_rig.yaw, yaw, 1.0 - exp(-2.0 * TURN_SHARPNESS * delta)
	)
	return false


func _exit_tree() -> void:
	Input.action_release(_side)
	super._exit_tree()
