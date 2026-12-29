class_name KneelingPose
extends SkeletonModifier3D
## Straightens whoever kneels bent over something (the clip is of someone mending) and lifts
## his face to what he sees, over the animation (F15): Cusi before the figure of light.

const SPINE: Array[StringName] = [&"Spine", &"Chest", &"UpperChest"]
const NECK: Array[StringName] = [&"Neck", &"Head"]

## How far the trunk straightens and the face lifts, in all.
@export var degrees: Vector2 = Vector2(34.0, 38.0)
## 0: bowed; 1: looking up.
var amount: float = 0.0


func _process_modification() -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null or amount <= 0.0:
		return
	_lift(skeleton, SPINE, degrees.x * amount)
	_lift(skeleton, NECK, degrees.y * amount)


## Shared among `bones`, in the skeleton's space: the front is +Z.
func _lift(skeleton: Skeleton3D, bones: Array[StringName], total: float) -> void:
	var by := Basis(Vector3.RIGHT, -deg_to_rad(total) / bones.size())
	for bone: StringName in bones:
		var index: int = skeleton.find_bone(bone)
		if index < 0:
			continue
		var pose: Transform3D = skeleton.get_bone_global_pose(index)
		pose.basis = by * pose.basis
		skeleton.set_bone_global_pose(index, pose)
