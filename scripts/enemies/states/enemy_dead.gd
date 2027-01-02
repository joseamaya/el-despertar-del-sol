class_name EnemyDead
extends State
## He gives with the blow that kills him, lets his weapon go, falls and stays on the ground.
## He no longer fights, blocks the way or can be targeted. The body goes only after
## `corpse_time`, and never while the camera sees it.

signal body_landed

## The head and the feet lie about this far from the middle of the body.
const HALF_LENGTH: float = 1.0
## How far ahead the point he keeps facing is, so that the push does not turn him.
const FACING_AHEAD: float = 50.0

@export var death_clip: StringName = &"Death01"
## Collision objects (hurtbox, lock-on target) disabled on death.
@export var disable_on_death: Array[CollisionObject3D] = []
## Holds the feet on the ground while he stands: not once he falls.
@export var foot_plant: SkeletonModifier3D
## Tilted to lie along the slope.
@export var visual: Node3D
@export var weapon_drop: WeaponDrop

var _time: float = 0.0
var _landed: bool = false
var _resting: bool = false


func enter(_previous: StringName) -> void:
	var enemy: EnemyController = _enemy()
	if enemy.combat != null:
		enemy.combat.cancel()
	if enemy.director != null:
		enemy.director.unregister(enemy)
	enemy.stop()
	enemy.show_alert(false)
	enemy.face(enemy.global_position - enemy.global_basis.z * FACING_AHEAD)
	for object: CollisionObject3D in disable_on_death:
		object.collision_layer = 0
		object.collision_mask = 0
	# Nobody trips over him, but the ground still holds him.
	enemy.collision_layer = 0
	enemy.collision_mask = EnemyController.WORLD_MASK
	if foot_plant != null:
		foot_plant.active = false
	if enemy.animator != null:
		enemy.animator.play_and_hold(death_clip, enemy.data.death_clip_speed)
	if enemy.hurtbox != null:
		# The blow is told right after the death it causes.
		enemy.hurtbox.hit_received.connect(_on_last_hit, CONNECT_ONE_SHOT)
	_time = 0.0
	_landed = false
	_resting = false


func physics_update(delta: float) -> StringName:
	var enemy: EnemyController = _enemy()
	_time += delta
	if _time >= enemy.data.death_push_time:
		enemy.stop()
	if weapon_drop != null and _time >= enemy.data.death_drop_time:
		weapon_drop.drop(enemy.global_basis.x * enemy.data.death_drop_aside)
	if not _resting:
		_lie_along_slope(enemy)
	if not _landed and _time >= enemy.data.death_land_time:
		_landed = true
		body_landed.emit()
	if not _resting and _is_down(enemy):
		_rest(enemy)
	if can_leave(_time, enemy.data.corpse_time, _is_seen(enemy)):
		enemy.queue_free()
	return &""


## Whether the body may go: its time is over and nobody would see it vanish. Pure.
static func can_leave(time: float, corpse_time: float, seen: bool) -> bool:
	return time >= corpse_time and not seen


## Direction a body is pushed by `info`: away from who struck it, flat. Pure.
static func push_direction(info: HitInfo, at: Vector3) -> Vector3:
	var away: Vector3 = info.direction
	if info.attacker != null and is_instance_valid(info.attacker):
		away = at - info.attacker.global_position
	away.y = 0.0
	return away.normalized()


func _on_last_hit(info: HitInfo) -> void:
	var enemy: EnemyController = _enemy()
	enemy.move_direction(push_direction(info, enemy.global_position), enemy.data.death_push_speed)


func _lie_along_slope(enemy: EnemyController) -> void:
	if visual == null or not enemy.is_on_floor():
		return
	var up: Vector3 = (enemy.global_basis.inverse() * enemy.get_floor_normal()).normalized()
	var share: float = smoothstep(0.0, 1.0, _time / maxf(enemy.data.death_land_time, 0.01))
	visual.quaternion = Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, up), share)


func _is_down(enemy: EnemyController) -> bool:
	var still: bool = enemy.is_on_floor() and enemy.get_horizontal_speed() < 0.01
	return _landed and still and (enemy.animator == null or enemy.animator.is_holding())


## Lying still, he costs no more than what it takes to draw him.
func _rest(enemy: EnemyController) -> void:
	_resting = true
	enemy.set_physics_process(false)
	if enemy.animator != null:
		enemy.animator.set_physics_process(false)
		enemy.animator.animation_tree.active = false


func _is_seen(enemy: EnemyController) -> bool:
	var camera: Camera3D = enemy.get_viewport().get_camera_3d()
	if camera == null:
		return false
	var along: Vector3 = enemy.global_basis.z * HALF_LENGTH
	for offset: Vector3 in [Vector3.ZERO, along, -along]:
		if camera.is_position_in_frustum(enemy.global_position + offset):
			return true
	return false


func _enemy() -> EnemyController:
	return machine.context as EnemyController
