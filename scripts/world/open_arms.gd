class_name OpenArms
extends SkeletonModifier3D
## Opens someone's arms a little from the sides, over whatever animation moves them (F15): the
## figure of light receives, it does not stand to attention.

const LEFT: Array[StringName] = [&"LeftUpperArm", &"LeftLowerArm"]
const RIGHT: Array[StringName] = [&"RightUpperArm", &"RightLowerArm"]
const FINGERS: Array[String] = ["Thumb", "Index", "Middle", "Ring", "Little"]

## How far each arm goes out, and how far the forearms come forward.
@export var degrees: Vector2 = Vector2(18.0, 22.0)
## How open the hands are: 0, as the animation has them; 1, flat.
@export_range(0.0, 1.0, 0.01) var hands: float = 0.8

var _fingers := PackedInt32Array()


func _process_modification() -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null:
		return
	_open_hands(skeleton)
	_open(skeleton, LEFT, 1.0)
	_open(skeleton, RIGHT, -1.0)


## In the skeleton's space: the front is +Z, their left +X.
func _open(skeleton: Skeleton3D, arm: Array[StringName], side: float) -> void:
	_turn(skeleton, arm[0], Basis(Vector3.BACK, deg_to_rad(degrees.x) * side))
	_turn(skeleton, arm[1], Basis(Vector3.RIGHT, deg_to_rad(-degrees.y)))


func _open_hands(skeleton: Skeleton3D) -> void:
	if _fingers.is_empty():
		for i: int in skeleton.get_bone_count():
			var bone: String = skeleton.get_bone_name(i)
			if FINGERS.any(func(finger: String) -> bool: return bone.contains(finger)):
				_fingers.append(i)
	for i: int in _fingers:
		var flat: Quaternion = skeleton.get_bone_rest(i).basis.get_rotation_quaternion()
		skeleton.set_bone_pose_rotation(i, skeleton.get_bone_pose_rotation(i).slerp(flat, hands))


func _turn(skeleton: Skeleton3D, bone: StringName, by: Basis) -> void:
	var index: int = skeleton.find_bone(bone)
	if index < 0:
		return
	var pose: Transform3D = skeleton.get_bone_global_pose(index)
	pose.basis = by * pose.basis
	skeleton.set_bone_global_pose(index, pose)
