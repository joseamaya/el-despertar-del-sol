class_name StridePose
extends SkeletonModifier3D
## Turns a warrior's hips and legs towards where he moves while his chest and head keep to
## his opponent (F15): the stock clips only walk ahead, and he circles and backs off. How
## much to turn comes from the animator, which also plays the step backwards.

const HIPS: StringName = &"Hips"
const TRUNK: Array[StringName] = [&"Spine", &"Chest", &"UpperChest"]
const HEAD: Array[StringName] = [&"Neck", &"Head"]

@export var tuning: StrideTuning
@export var animator: CharacterAnimator


func _ready() -> void:
	assert(tuning != null and animator != null, "StridePose: tuning and animator.")


## The turn of the legs (radians, positive to the left) for moving at `angle` from the front,
## and whether the step goes backwards. `was_back` holds the choice near the edge. Pure.
static func legs_for(angle: float, was_back: bool, t: StrideTuning) -> Array:
	var slack: float = t.backwards_slack * 0.5 * (-1.0 if was_back else 1.0)
	var back: bool = absf(angle) > deg_to_rad(t.backwards_from + slack)
	if not back:
		return [angle, false]
	return [angle - signf(angle) * PI, true]


func _process_modification_with_delta(_delta: float) -> void:
	var turn: float = animator.get_stride_turn()
	if absf(turn) < 0.01:
		return
	var skeleton: Skeleton3D = get_skeleton()
	_turn(skeleton, skeleton.find_bone(HIPS), turn)
	for bone: StringName in TRUNK:
		_turn(skeleton, skeleton.find_bone(bone), -turn * (1.0 - tuning.trunk_share) / TRUNK.size())
	for bone: StringName in HEAD:
		_turn(skeleton, skeleton.find_bone(bone), -turn * tuning.trunk_share / HEAD.size())


## Turns a bone, and all it carries, around the upright through its joint.
static func _turn(skeleton: Skeleton3D, bone: int, angle: float) -> void:
	var pose: Transform3D = skeleton.get_bone_global_pose(bone)
	pose.basis = Basis(Vector3.UP, angle) * pose.basis
	skeleton.set_bone_global_pose(bone, pose)
