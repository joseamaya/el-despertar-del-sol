class_name VisionShot
extends Resource
## One shot of the vision at the spring (F15, VisionCamera). Places are in metres from the
## middle of the water, as Cusi sees it from where he kneels: X to his right, Y up, Z towards
## him and past him.

@export var place: Vector3 = Vector3(1.3, 0.8, 4.6)
@export var aim: Vector3 = Vector3(0.0, 1.2, 0.0)
@export_range(10.0, 90.0, 0.5, "suffix:°") var fov: float = 40.0
## Where the camera has got to, from `place`, after `seconds`; then it stays there.
@export var travel: Vector3 = Vector3.ZERO
@export_range(0.1, 60.0, 0.1, "suffix:s") var seconds: float = 8.0


## Where the camera is `time` seconds into the shot: it eases in and out. Pure.
func place_at(time: float) -> Vector3:
	return place + travel * smoothstep(0.0, seconds, time)
