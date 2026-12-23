class_name FilmFightDriver
extends Node
## Fights one encounter for the camera (film_shot.gd): Cusi goes for the nearest warrior,
## locks on, strikes in light chains with a heavy blow now and then, and guards against
## some of the blows that come. He cannot die; the warriors can.
## Not part of the game: only tools/trailer/film_shot.gd adds it.

const FORWARD: StringName = &"move_forward"
const LIGHT: StringName = &"attack_light"
const HEAVY: StringName = &"attack_heavy"
const BLOCK: StringName = &"block"
const STRIKE_RANGE: float = 1.8
const STRIKE_INTERVAL: float = 0.5
## Every this many strikes, a heavy one.
const HEAVY_EVERY: int = 4
## How long before a blow turns active the guard goes up, and how long it stays.
const REACT_EARLY: float = 0.12
const GUARD_HOLD: float = 0.5

@export var arena: ArenaController
@export var level: SectorLevel
@export var zone: int = 1

var _strikes: int = 0
var _strike_left: float = 0.0
var _guard_left: float = 0.0
var _blow: AttackData
var _blow_time: float = 0.0
var _blows: int = 0


func _ready() -> void:
	assert(arena != null and level != null, "FilmFightDriver needs the arena and the level.")
	# Press before the player's components read input this frame.
	process_physics_priority = -100
	# After the arena's own reset: film_shot.gd places Cusi two frames later.
	arena.start_zone.call_deferred(zone)


func _physics_process(delta: float) -> void:
	var health := level.player.get_node(^"Health") as HealthComponent
	if health.current < health.get_maximum() * 0.5:
		health.reset()
	(level.player.get_node(^"Stamina") as StaminaComponent).reset()
	Input.action_release(LIGHT)
	Input.action_release(HEAVY)
	var enemy: EnemyController = _nearest()
	var lock := level.player.get_node(^"LockOn") as LockOnController
	if enemy == null:
		_release()
		if lock.is_locked():
			lock.toggle_lock()
		return
	var gap: float = enemy.distance_to(level.player.global_position)
	if not lock.is_locked():
		lock.toggle_lock()
		var to: Vector3 = enemy.global_position - level.player.global_position
		level.camera_rig.yaw = atan2(-to.x, -to.z)
	_watch(enemy, delta)
	if _guard_left > 0.0:
		_guard_left -= delta
		Input.action_release(FORWARD)
		Input.action_press(BLOCK)
		return
	Input.action_release(BLOCK)
	if gap > STRIKE_RANGE:
		Input.action_press(FORWARD)
	else:
		Input.action_release(FORWARD)
	_strike_left -= delta
	if _strike_left <= 0.0 and gap <= STRIKE_RANGE + 0.4:
		_strike_left = STRIKE_INTERVAL
		_strikes += 1
		Input.action_press(HEAVY if _strikes % HEAVY_EVERY == 0 else LIGHT)


func _exit_tree() -> void:
	_release()


## Raises the guard just before every other blow of `enemy` lands.
func _watch(enemy: EnemyController, delta: float) -> void:
	var attack: AttackData = enemy.combat.get_current()
	if attack != _blow:
		_blow = attack
		_blow_time = 0.0
		if attack != null:
			_blows += 1
		return
	if attack == null:
		return
	var before: float = _blow_time
	_blow_time += delta
	var react_at: float = AttackRules.real(attack.windup_end, attack) - REACT_EARLY
	if _blows % 2 == 1 and before < react_at and _blow_time >= react_at:
		_guard_left = GUARD_HOLD


func _nearest() -> EnemyController:
	var best: EnemyController = null
	for enemy: EnemyController in arena.alive_enemies():
		var d: float = enemy.distance_to(level.player.global_position)
		if best == null or d < best.distance_to(level.player.global_position):
			best = enemy
	return best


func _release() -> void:
	for action: StringName in [FORWARD, LIGHT, HEAVY, BLOCK]:
		Input.action_release(action)
