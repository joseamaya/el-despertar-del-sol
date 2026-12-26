class_name Blinker
extends Node
## Shuts someone's eyes for a moment every few seconds, each at their own pace (F15). It moves
## the "blink" shape of the skin; nobody blinks when off screen or too far to tell.

const SHAPE: StringName = &"blink"
## Seconds between blinks, at least and at most, and how long one lasts.
const WAIT := Vector2(1.8, 6.0)
const LASTS: float = 0.2
## Share of it spent shutting: eyes shut faster than they open.
const SHUTTING: float = 0.35
## Now and then someone blinks twice.
const TWICE: float = 0.15
## Beyond this many metres from the camera the eyes are a couple of pixels.
const FARTHEST: float = 18.0

var _skin: MeshInstance3D
var _shape: int = -1
var _left: float = 0.0


## For `skin`, or null if it has no such shape.
static func create(skin: MeshInstance3D) -> Blinker:
	var shape: int = skin.find_blend_shape_by_name(SHAPE)
	if shape < 0:
		return null
	var out := Blinker.new()
	out._skin = skin
	out._shape = shape
	out._left = randf_range(0.0, WAIT.y)
	return out


## How shut the eyes are (0..1) `since` seconds into a blink. Pure.
static func shut_at(since: float) -> float:
	var t: float = since / LASTS
	if t <= 0.0 or t >= 1.0:
		return 0.0
	return smoothstep(0.0, SHUTTING, t) * (1.0 - smoothstep(SHUTTING, 1.0, t))


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	if _left <= -LASTS:
		_skin.set_blend_shape_value(_shape, 0.0)
		_left = 0.12 if randf() < TWICE else randf_range(WAIT.x, WAIT.y)
		return
	var camera: Camera3D = _skin.get_viewport().get_camera_3d()
	if camera == null or not _skin.is_visible_in_tree():
		return
	if camera.global_position.distance_to(_skin.global_position) < FARTHEST:
		_skin.set_blend_shape_value(_shape, shut_at(-_left))
