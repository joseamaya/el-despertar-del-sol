class_name CameraController
extends Node3D
## Third-person camera rig: follows `target`, orbits with mouse and right stick,
## and is pulled in by walls through its SpringArm3D. It moves on every drawn frame, after the
## player as drawn, not only on the physics steps. While a lock target is set it frames
## player and target automatically and ignores look input (look flicks switch target instead).

const ACTION_LOOK_LEFT: StringName = &"look_left"
const ACTION_LOOK_RIGHT: StringName = &"look_right"
const ACTION_LOOK_UP: StringName = &"look_up"
const ACTION_LOOK_DOWN: StringName = &"look_down"
const ACTION_RELEASE_MOUSE: StringName = &"ui_cancel"

@export var tuning: CameraTuning
## Node to follow (the player). Its collision body is excluded from camera collision.
@export var target: Node3D
@export var spring_arm: SpringArm3D
@export var camera: Camera3D
## Capture the mouse on start and on click; Esc releases it.
@export var capture_mouse: bool = true

## The player's sensitivity setting, a factor on mouse and stick look (F4 task 8; set by
## SettingsBinder).
var look_scale: float = 1.0
## Current orbit, radians. Public so tests and cutscenes can set it.
## How much closer the view is brought (ViewFocus; 1: not at all).
var zoom: float = 1.0
var yaw: float = 0.0
var pitch: float = 0.0

var _lock_target: LockOnTarget
var _trauma: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	assert(tuning != null, "CameraController needs a CameraTuning resource.")
	assert(target != null, "CameraController needs a target to follow.")
	assert(spring_arm != null and camera != null, "CameraController needs its arm and camera.")
	top_level = true
	# It already moves on every drawn frame: smoothing it too would only delay it.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	pitch = deg_to_rad(tuning.initial_pitch_deg)
	var body: CollisionObject3D = target as CollisionObject3D
	if body != null:
		spring_arm.add_excluded_object(body.get_rid())
	snap_to_target()
	if capture_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	tick(delta)


func _unhandled_input(event: InputEvent) -> void:
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		add_look_input(motion.relative)
	elif event.is_action_pressed(ACTION_RELEASE_MOUSE):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif capture_mouse and event is InputEventMouseButton and event.is_pressed():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Mouse motion in pixels. Public so tests can drive it without input events.
func add_look_input(relative: Vector2) -> void:
	if _lock_target != null:
		return
	_apply(CameraMath.look_from_mouse(relative * look_scale, tuning))


## Adds camera shake (0..1, accumulates up to 1). Ignored when shake is disabled.
func add_shake(amount: float) -> void:
	if tuning.shake_enabled and amount > 0.0:
		_trauma = minf(1.0, _trauma + amount)


func get_shake() -> float:
	return _trauma


## Starts framing `target` (connect LockOnController.target_locked / target_switched).
func set_lock_target(target: LockOnTarget) -> void:
	_lock_target = target


## Returns to free look (connect LockOnController.target_released).
func release_lock_target(_reason: int = 0) -> void:
	_lock_target = null


func get_lock_target() -> LockOnTarget:
	return _lock_target


## Advances the rig: stick look, follow and framing. Called every drawn frame.
func tick(delta: float) -> void:
	var stick: Vector2 = Input.get_vector(
		ACTION_LOOK_LEFT, ACTION_LOOK_RIGHT, ACTION_LOOK_UP, ACTION_LOOK_DOWN
	)
	if _lock_target != null and not is_instance_valid(_lock_target):
		_lock_target = null
	if _lock_target != null:
		_frame_lock_target(delta)
	elif not stick.is_zero_approx():
		_apply(CameraMath.look_from_stick(stick * look_scale, delta, tuning))
	global_position = CameraMath.follow(
		global_position, _pivot_position(), tuning.follow_sharpness, delta
	)
	_trauma = maxf(0.0, _trauma - tuning.shake_decay * delta)
	_apply_framing()


## Jumps to the target without smoothing (spawn, respawn, teleports).
func snap_to_target() -> void:
	global_position = _pivot_position()
	_apply_framing()


func _frame_lock_target(delta: float) -> void:
	var goal := Vector2(
		CameraMath.yaw_towards(target.global_position, _lock_target.global_position),
		deg_to_rad(tuning.lock_pitch_deg)
	)
	var orbit: Vector2 = CameraMath.turn_towards(
		Vector2(yaw, pitch), goal, tuning.lock_turn_sharpness, delta
	)
	yaw = orbit.x
	pitch = orbit.y


func _apply(look: Vector2) -> void:
	var orbit: Vector2 = CameraMath.apply_look(Vector2(yaw, pitch), look, tuning)
	yaw = orbit.x
	pitch = orbit.y
	_apply_framing()


func _apply_framing() -> void:
	rotation = Vector3(0.0, yaw, 0.0)
	spring_arm.rotation = Vector3(pitch, 0.0, 0.0)
	spring_arm.spring_length = tuning.distance
	spring_arm.margin = tuning.collision_margin
	var shake: float = _trauma * _trauma
	camera.h_offset = (
		tuning.shoulder_offset + _rng.randf_range(-1.0, 1.0) * tuning.shake_max_offset * shake
	)
	camera.v_offset = _rng.randf_range(-1.0, 1.0) * tuning.shake_max_offset * shake
	camera.rotation.z = deg_to_rad(_rng.randf_range(-1.0, 1.0) * tuning.shake_max_roll_deg * shake)
	camera.fov = tuning.fov / zoom


func _pivot_position() -> Vector3:
	var at: Vector3 = target.global_position
	if target.is_physics_interpolated_and_enabled():
		at = target.get_global_transform_interpolated().origin
	return at + Vector3.UP * tuning.pivot_height
