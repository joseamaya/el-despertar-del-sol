class_name FootPlant
extends SkeletonModifier3D
## Keeps the foot a warrior stands on where it is on the ground until he lifts it (F15): the
## body moves over it, and in a lunge, or turning on the spot, the foot left behind steps to
## catch up instead of sliding. Bends hip and knee; the foot keeps its own lie. It also takes
## off most of the leap of a slow jog, where both feet hung in the air.

const LEGS: Array[Array] = [
	[&"LeftUpperLeg", &"LeftLowerLeg", &"LeftFoot", &"LeftToes"],
	[&"RightUpperLeg", &"RightLowerLeg", &"RightFoot", &"RightToes"],
]
const HIPS: StringName = &"Hips"
## Farther than this in a frame he was placed, not walking: the feet go with him.
const JUMP: float = 1.0

@export var tuning: StrideTuning


## One foot: where it holds the ground, and the step that brings it back under the body.
class Foot:
	var ids := PackedInt32Array()
	var held: Vector3
	var weight: float = 0.0
	var step: float = -1.0
	var from: Vector3
	## Heights of the ankle and the toes standing.
	var ankle_rest: float = 0.0
	var toes_rest: float = 0.0


var _feet: Array[Foot] = []


func _ready() -> void:
	assert(tuning != null, "FootPlant: tuning.")
	var skeleton: Skeleton3D = get_skeleton()
	for leg: Array in LEGS:
		var foot := Foot.new()
		for bone: StringName in leg:
			foot.ids.append(skeleton.find_bone(bone))
		foot.ankle_rest = skeleton.get_bone_global_rest(foot.ids[2]).origin.y
		foot.toes_rest = skeleton.get_bone_global_rest(foot.ids[3]).origin.y
		_feet.append(foot)


func _process_modification_with_delta(delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	_land(skeleton)
	var other_steps: bool = false
	for foot: Foot in _feet:
		other_steps = _hold(skeleton, foot, delta, other_steps) or other_steps


## Brings the body down when neither foot is on the ground.
func _land(skeleton: Skeleton3D) -> void:
	var gap: float = INF
	for foot: Foot in _feet:
		gap = minf(gap, _height(skeleton, foot))
	if gap <= tuning.leap:
		return
	var hips: int = skeleton.find_bone(HIPS)
	var pose: Transform3D = skeleton.get_bone_global_pose(hips)
	pose.origin.y -= (gap - tuning.leap) * tuning.leap_cut
	skeleton.set_bone_global_pose(hips, pose)


## How high a foot is over where it stands: its toes or its heel, the lower.
static func _height(skeleton: Skeleton3D, foot: Foot) -> float:
	var ankle: float = skeleton.get_bone_global_pose(foot.ids[2]).origin.y - foot.ankle_rest
	var toes: float = skeleton.get_bone_global_pose(foot.ids[3]).origin.y - foot.toes_rest
	return minf(ankle, toes)


## Moves one foot, held by its toes; returns whether it is stepping.
func _hold(skeleton: Skeleton3D, foot: Foot, delta: float, other_steps: bool) -> bool:
	var space: Transform3D = skeleton.global_transform
	var ankle: Vector3 = space * skeleton.get_bone_global_pose(foot.ids[2]).origin
	var wanted: Vector3 = space * skeleton.get_bone_global_pose(foot.ids[3]).origin
	var down: bool = _height(skeleton, foot) < tuning.contact_height
	if not down or foot.held.distance_to(wanted) > JUMP:
		# In the air: where the clip has it, and it will hold where it lands.
		foot.weight = move_toward(foot.weight, 0.0, delta * tuning.hold_sharpness)
		foot.step = -1.0
		if foot.weight <= 0.0:
			foot.held = wanted
			return false
	elif foot.weight <= 0.0:
		foot.held = wanted
		foot.weight = 1.0
	var lift: float = 0.0
	if foot.step >= 0.0:
		foot.step += delta / tuning.step_time
		var share: float = smoothstep(0.0, 1.0, minf(foot.step, 1.0))
		foot.held = foot.from.lerp(wanted, share)
		lift = sin(share * PI) * tuning.step_lift
		if foot.step >= 1.0:
			foot.step = -1.0
	elif down and _flat(foot.held - wanted) > tuning.reach and not other_steps:
		foot.step = 0.0
		foot.from = foot.held
	var pull: Vector3 = (foot.held - wanted) * foot.weight
	var goal: Vector3 = ankle + Vector3(pull.x, lift, pull.z)
	_reach(skeleton, foot.ids, space.affine_inverse() * goal)
	return foot.step >= 0.0


## Bends the leg `ids` (hip, knee, foot) so that the foot is at `goal` (skeleton space).
static func _reach(skeleton: Skeleton3D, ids: PackedInt32Array, goal: Vector3) -> void:
	var hip: Transform3D = skeleton.get_bone_global_pose(ids[0])
	var knee: Transform3D = skeleton.get_bone_global_pose(ids[1])
	var foot: Transform3D = skeleton.get_bone_global_pose(ids[2])
	if foot.origin.distance_squared_to(goal) < 0.000001:
		return
	var bent: Vector3 = knee_at(hip.origin, knee.origin, foot.origin, goal)
	var thigh := Quaternion(
		(knee.origin - hip.origin).normalized(), (bent - hip.origin).normalized()
	)
	hip.basis = Basis(thigh) * hip.basis
	skeleton.set_bone_global_pose(ids[0], hip)
	knee = skeleton.get_bone_global_pose(ids[1])
	var now: Vector3 = skeleton.get_bone_global_pose(ids[2]).origin
	var shin := Quaternion((now - knee.origin).normalized(), (goal - knee.origin).normalized())
	knee.basis = Basis(shin) * knee.basis
	skeleton.set_bone_global_pose(ids[1], knee)
	# The sole stays as the clip has it.
	foot.origin = skeleton.get_bone_global_pose(ids[2]).origin
	skeleton.set_bone_global_pose(ids[2], foot)


## Where the knee goes for the foot to reach `goal`, bent the way it already bends. A goal out
## of reach straightens the leg towards it. Pure.
static func knee_at(hip: Vector3, knee: Vector3, foot: Vector3, goal: Vector3) -> Vector3:
	var thigh: float = hip.distance_to(knee)
	var shin: float = knee.distance_to(foot)
	var line: Vector3 = goal - hip
	var far: float = clampf(line.length(), absf(thigh - shin) + 0.001, (thigh + shin) * 0.999)
	var along: Vector3 = line.normalized()
	var bend: Vector3 = (knee - hip) - along * (knee - hip).dot(along)
	if bend.length_squared() < 0.000001:
		bend = along.cross(Vector3.RIGHT)
	var reach_along: float = (thigh * thigh - shin * shin + far * far) / (2.0 * far)
	var out: float = sqrt(maxf(thigh * thigh - reach_along * reach_along, 0.0))
	return hip + along * reach_along + bend.normalized() * out


static func _flat(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()
