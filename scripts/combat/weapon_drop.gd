class_name WeaponDrop
extends Node
## Lets a weapon go: it falls from the hand and lies on the ground, along its slope. The
## shaft is the weapon's +X axis and the hand its origin.

const WORLD_MASK: int = 1
## The ground is looked for from this much over the weapon to this much under it.
const SEARCH_UP: float = 1.0
const SEARCH_DOWN: float = 6.0
const GRAVITY: float = 9.8

@export var weapon: Node3D
## Optional: what keeps the weapon in the hand every frame (the spear's ThrustPose).
@export var holder: SkeletonModifier3D
## From the hand to each end, and how thick the weapon is there.
@export_range(0.0, 3.0, 0.01, "suffix:m") var butt: float = 0.14
@export_range(0.0, 3.0, 0.01, "suffix:m") var tip: float = 0.58
@export_range(0.0, 0.5, 0.005, "suffix:m") var butt_radius: float = 0.02
@export_range(0.0, 0.5, 0.005, "suffix:m") var tip_radius: float = 0.085

var _from: Transform3D
var _to: Transform3D
var _time: float = 0.0
var _length: float = 0.0
var _dropped: bool = false


func _ready() -> void:
	assert(weapon != null, "WeaponDrop: weapon.")
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	_time += delta
	weapon.global_transform = falling(_from, _to, _time / _length)
	if _time >= _length:
		set_physics_process(false)


func is_dropped() -> bool:
	return _dropped


## Opens the hand; the weapon ends up `aside` from under it. Only the first time counts.
func drop(aside: Vector3 = Vector3.ZERO) -> void:
	if _dropped:
		return
	_dropped = true
	if holder != null:
		holder.active = false
	_from = weapon.global_transform.orthonormalized()
	weapon.top_level = true
	weapon.global_transform = _from
	weapon.reset_physics_interpolation()
	_to = _rest(_from.origin + aside)
	_time = 0.0
	_length = maxf(sqrt(2.0 * maxf(_from.origin.y - _to.origin.y, 0.0) / GRAVITY), 0.1)
	set_physics_process(true)


## The weapon at `share` (0..1) of its fall: faster and faster down, turning flat. Pure.
static func falling(from: Transform3D, to: Transform3D, share: float) -> Transform3D:
	var t: float = clampf(share, 0.0, 1.0)
	var at: Vector3 = from.origin.lerp(to.origin, t)
	at.y = lerpf(from.origin.y, to.origin.y, t * t)
	return Transform3D(from.basis.slerp(to.basis, t), at)


## Lying with its ends at `a` (butt) and `b` (tip), the hand `butt_length` from `a`. Pure.
static func lying(a: Vector3, b: Vector3, butt_length: float) -> Transform3D:
	var shaft: Vector3 = (b - a).normalized()
	var side: Vector3 = shaft.cross(Vector3.UP).normalized()
	return Transform3D(Basis(shaft, side.cross(shaft), side), a + shaft * butt_length)


func _rest(hand: Vector3) -> Transform3D:
	var flat := Vector3(_from.basis.x.x, 0.0, _from.basis.x.z)
	if flat.length_squared() < 0.0001:
		flat = Vector3.RIGHT
	flat = flat.normalized()
	var a: Vector3 = _ground(hand - flat * butt) + Vector3.UP * butt_radius
	var b: Vector3 = _ground(hand + flat * tip) + Vector3.UP * tip_radius
	return lying(a, b, butt)


func _ground(at: Vector3) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(
		at + Vector3.UP * SEARCH_UP, at + Vector3.DOWN * SEARCH_DOWN, WORLD_MASK
	)
	var hit: Dictionary = weapon.get_world_3d().direct_space_state.intersect_ray(query)
	return hit["position"] if not hit.is_empty() else at
