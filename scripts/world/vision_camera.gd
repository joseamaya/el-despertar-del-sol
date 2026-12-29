class_name VisionCamera
extends Camera3D
## Films the vision at the spring (F15): cuts from one VisionShot to the next. The player's
## camera is behind Cusi, so he and the text hid whatever stood over the water.

var _shot: VisionShot
var _origin: Vector3
var _right: Vector3
var _out: Vector3
var _time: float = 0.0


## The shots are placed from `origin`, and `towards` is where Cusi kneels.
func set_stage(origin: Vector3, towards: Vector3) -> void:
	_origin = origin
	_out = Vector3(towards.x - origin.x, 0.0, towards.z - origin.z).normalized()
	_right = Vector3.UP.cross(_out)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## A point given as in VisionShot, in the world.
func to_stage(at: Vector3) -> Vector3:
	return _origin + _right * at.x + Vector3.UP * at.y + _out * at.z


func film(shot: VisionShot) -> void:
	_shot = shot
	_time = 0.0
	fov = shot.fov
	_place()
	make_current()


func shot() -> VisionShot:
	return _shot if current else null


## Gives the view back to `other`.
func cut_to(other: Camera3D) -> void:
	_shot = null
	if current and other != null:
		other.make_current()


func _process(delta: float) -> void:
	if _shot == null or not current:
		return
	_time += delta
	_place()


func _place() -> void:
	var at: Vector3 = to_stage(_shot.place_at(_time))
	look_at_from_position(at, to_stage(_shot.aim))
