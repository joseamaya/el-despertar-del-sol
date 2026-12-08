class_name TrunkShaper
extends SkeletonModifier3D
## Widens a mannequin's trunk after the animation, from a BodyShape: each spine bone is
## scaled across, and the scale is undone at the neck and the upper arms, so the head keeps
## its size and the arms their length. The clavicles keep the stretch: broad shoulders. The
## UAL animations key no scale on these bones.

const SPINE: Array[StringName] = [&"Spine", &"Chest", &"UpperChest"]
## Chains hanging from the trunk that take the scale back off, bone by bone: a
## scale cannot undo a skewed parent at once, so each link straightens what the last left.
const RELEASED: Array[Array] = [
	[&"Neck", &"Head"],
	[&"LeftUpperArm", &"LeftLowerArm", &"LeftHand"],
	[&"RightUpperArm", &"RightLowerArm", &"RightHand"],
]

@export var shape: BodyShape


## The scale that brings a child bone back to its own size: `parent` is its parent's
## global basis (scaled), `rotation` the child's local rotation. Each axis of the child is
## divided by how much the parent stretches it.
static func counter_scale(parent: Basis, rotation: Basis) -> Vector3:
	var out := Vector3.ZERO
	for axis: int in 3:
		out[axis] = 1.0 / (parent * rotation[axis]).length()
	return out


func _process_modification() -> void:
	var skeleton := get_skeleton()
	if shape == null or skeleton == null:
		return
	var step := Vector3(shape.width, 1.0, shape.depth)
	for bone_name: StringName in SPINE:
		var bone: int = skeleton.find_bone(bone_name)
		skeleton.set_bone_pose_scale(bone, skeleton.get_bone_pose_scale(bone) * step)
	for chain: Array in RELEASED:
		for bone_name: StringName in chain:
			var bone: int = skeleton.find_bone(bone_name)
			var parent: Basis = skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone)).basis
			var rotation := Basis(skeleton.get_bone_pose_rotation(bone))
			var own: Vector3 = skeleton.get_bone_pose_scale(bone)
			skeleton.set_bone_pose_scale(bone, own * counter_scale(parent, rotation))
