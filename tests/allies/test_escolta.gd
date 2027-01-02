extends GdUnitTestSuite
## Integration: the men who walk with Cusi in the curacas' missions (F15, DECISIONS/0033):
## two of Carmenca, or one loyal warrior. They start beside him, keep up when he runs, stand
## while he talks, draw chancas away in a fight and come back to him after it; whoever falls
## is back at the next checkpoint or zone, and after a defeat all start again beside him.
## The pass's comuneros follow him up to the summit too.

const MISSION: String = "res://scenes/levels/mision_provisiones.tscn"
const PRISONERS: String = "res://scenes/levels/mision_presos.tscn"
const CARMENCA: String = "res://scenes/levels/carmenca.tscn"
const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"

var _runner: GdUnitSceneRunner
var _level: SectorLevel
var _arena: ArenaController
var _slice: SliceDirector
var _allies: SupportAllies
var _player: PlayerController


func after_test() -> void:
	Engine.time_scale = 1.0


func _load(path: String, helped: bool) -> void:
	var chapter := load(CHAPTER) as ChapterData
	var support := SupportLedger.new(chapter.support)
	if helped:
		support.gain(&"ayllu_carmenca")
	var level: Node = auto_free((load(path) as PackedScene).instantiate())
	(level.find_child("LevelEntry") as LevelEntry).prepare(
		{"support": support, "progress": ChapterProgress.new(chapter)}
	)
	_runner = scene_runner(level)
	_level = _runner.find_child("SectorLevel") as SectorLevel
	_arena = _runner.find_child("ArenaController") as ArenaController
	_slice = _runner.find_child("SliceDirector") as SliceDirector
	_allies = _runner.find_child("SupportAllies") as SupportAllies
	_player = _runner.find_child("Player") as PlayerController
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await _frames(20)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _farthest() -> float:
	var out: float = 0.0
	for ally: EnemyController in _allies.allies():
		out = maxf(out, ally.distance_to(_player.global_position))
	return out


## Puts Cusi `metres` down from zone `zone` and waits until it has seen him.
func _engage(zone: int, metres: float = 6.0) -> void:
	_arena.start_zone(zone)
	var at: Vector3 = _level.layout.encounters[zone - 1]
	_player.respawn(_level.to_global_point(Vector2(at.x, at.y + metres)) + Vector3.UP * 0.1, 0.0)
	for i: int in 400:
		if _arena.is_zone_engaged():
			break
		await _frames(1)
	await _frames(3)


func _kill_zone() -> void:
	for enemy: EnemyController in _arena.alive_enemies():
		enemy.health.apply_damage(enemy.health.get_maximum())
	await _frames(3)


func test_two_of_carmenca_start_beside_him_and_nobody_announces_them() -> void:
	await _load(MISSION, true)
	assert_int(_allies.allies().size()).is_equal(2)
	assert_float(_farthest()).is_less(4.0)
	assert_bool(_allies.has_arrived()).is_false()
	for ally: EnemyController in _allies.allies():
		assert_float(absf(ally.global_position.y - _player.global_position.y)).is_less(1.0)
		assert_array(_player.get_collision_exceptions()).contains([ally])


func test_one_loyal_warrior_if_he_did_not_help_carmenca() -> void:
	await _load(MISSION, false)
	assert_int(_allies.allies().size()).is_equal(1)
	var outfit := _allies.allies()[0].get_node(^"Outfit") as CharacterOutfit
	assert_str(outfit.look.resource_path).ends_with("loyal_warrior.tres")


## Walks Cusi along the level's path at his running pace for `metres`; returns how far the
## farthest of his men ever was.
func _run_the_path(metres: float) -> float:
	var speed: float = _player.tuning.run_speed
	var worst: float = 0.0
	var path: PackedVector2Array = _level.layout.path
	var at: Vector2 = path[0]
	var next: int = 1
	_player.set_physics_process(false)
	for i: int in int(metres / speed * 60.0):
		if at.distance_to(path[next]) < 0.1:
			next += 1
		var to: Vector2 = at.move_toward(path[next], speed / 60.0)
		var from: Vector3 = _level.to_global_point(at)
		_player.global_position = _level.to_global_point(to) + Vector3.UP * 0.05
		_player.velocity = (_player.global_position - from) * 60.0
		at = to
		await _frames(1)
		worst = maxf(worst, _farthest())
	_player.velocity = Vector3.ZERO
	_player.set_physics_process(true)
	return worst


func test_they_keep_up_when_he_runs_and_stand_while_he_talks() -> void:
	await _load(MISSION, true)
	assert_float(await _run_the_path(20.0)).is_less(6.0)
	await _frames(180)
	assert_float(_farthest()).is_less(5.5)
	var frozen: Array[Node] = [_player.get_node(^"Combat"), _player.get_node(^"Defense")]
	PlayerHold.set_held(_player, frozen, true)
	_player.global_position = _level.ground_under(_player.global_position + Vector3(0, 0, 3))
	await _frames(20)
	var still: Array[Vector3] = []
	for ally: EnemyController in _allies.allies():
		still.append(ally.global_position)
	await _frames(40)
	for i: int in still.size():
		assert_float(_allies.allies()[i].distance_to(still[i])).is_less(0.3)


func test_in_a_fight_they_draw_chancas_away_and_come_back_after() -> void:
	await _load(MISSION, true)
	await _engage(3)
	assert_int(_arena.alive_enemies().size()).is_equal(3)
	var free: int = 0
	for chanca: EnemyController in _arena.alive_enemies():
		free += 1 if _allies.holder_of(chanca) == null else 0
	assert_int(free).is_equal(1)
	assert_int(_allies.allies().size()).is_equal(2)
	await _kill_zone()
	assert_bool(_arena.is_zone_won(3)).is_true()
	Engine.time_scale = 4.0
	await _frames(240)
	assert_float(_farthest()).is_less(5.5)
	for ally: EnemyController in _allies.allies():
		assert_object(ally.perception.target).is_null()


## The lone chanca keeps going for Cusi, and both men strike at it (DECISIONS/0034).
func test_both_help_him_with_a_lone_chanca() -> void:
	await _load(MISSION, true)
	await _engage(2)
	var chanca: EnemyController = _arena.alive_enemies()[0]
	assert_object(_allies.holder_of(chanca)).is_null()
	assert_object(chanca.perception.target).is_same(_player)
	assert_object(chanca.director).is_not_null()
	for ally: EnemyController in _allies.allies():
		assert_object(ally.perception.target).is_same(chanca)
	var hitters: Array[Node3D] = []
	chanca.hurtbox.hit_received.connect(func(info: HitInfo) -> void: hitters.append(info.attacker))
	var health := _player.get_node(^"Health") as HealthComponent
	Engine.time_scale = 2.0
	for i: int in 1800:
		if not hitters.is_empty():
			break
		health.reset()
		await _frames(1)
	assert_array(hitters).is_not_empty()
	assert_array(_allies.allies()).contains(hitters)
	await _kill_zone()
	for ally: EnemyController in _allies.allies():
		assert_object(ally.perception.target).is_null()


## Both far behind at once: each comes back to a spot of his own, on the ground.
func test_two_lost_men_do_not_come_back_to_the_same_spot() -> void:
	await _load(MISSION, true)
	var men: Array[EnemyController] = _allies.allies()
	for i: int in men.size():
		men[i].global_position = _player.global_position + Vector3(60.0 + 3.0 * i, 0.0, 0.0)
	await _frames(3)
	assert_float(men[0].distance_to(men[1].global_position)).is_greater(0.9)
	await _frames(60)
	for ally: EnemyController in men:
		assert_float(ally.distance_to(_player.global_position)).is_less(20.0)
		assert_float(absf(ally.global_position.y - _player.global_position.y)).is_less(4.0)


func test_no_more_than_the_tuning_says_help_at_once() -> void:
	await _load(MISSION, true)
	var tuning := _allies.tuning.duplicate() as SupportAlliesTuning
	tuning.max_helpers = 1
	_allies.tuning = tuning
	await _engage(2)
	var helping: int = 0
	for ally: EnemyController in _allies.allies():
		helping += 1 if ally.perception.target != null else 0
	assert_int(helping).is_equal(1)


func test_whoever_falls_is_back_with_the_next_zone() -> void:
	await _load(MISSION, true)
	await _engage(1)
	var fallen: EnemyController = _allies.allies()[0]
	fallen.health.apply_damage(fallen.health.get_maximum())
	await _frames(3)
	assert_int(_allies.allies().size()).is_equal(1)
	await _kill_zone()
	assert_int(_allies.allies().size()).is_equal(1)
	_slice.checkpoint_reached.emit(&"Checkpoint2")
	await _frames(3)
	assert_int(_allies.allies().size()).is_equal(2)


func test_after_a_defeat_they_start_again_beside_him_whole() -> void:
	await _load(MISSION, true)
	await _engage(3)
	var before: Array[EnemyController] = _allies.allies().duplicate()
	var fallen: EnemyController = before[0]
	fallen.health.apply_damage(fallen.health.get_maximum())
	var health := _player.get_node(^"Health") as HealthComponent
	health.apply_damage(health.get_maximum())
	await _frames(10)
	_arena.reset_encounter()
	await _frames(5)
	assert_int(_allies.allies().size()).is_equal(2)
	assert_bool(is_instance_valid(fallen)).is_false()
	assert_float(_farthest()).is_less(4.5)
	for ally: EnemyController in _allies.allies():
		assert_float(ally.health.current).is_equal(ally.health.get_maximum())


func test_with_the_prisoners_each_party_keeps_its_place() -> void:
	await _load(PRISONERS, true)
	var party := _runner.find_child("EscortParty") as EscortParty
	_arena.start_zone(2)
	await _kill_zone()
	for marker: StringName in party.markers:
		party.call(&"_on_interacted", marker)
	_player.respawn(_level.marker_position(&"Checkpoint2") + Vector3.UP * 0.1, 0.0)
	Engine.time_scale = 4.0
	await _frames(300)
	var people: Array[Node3D] = [_player]
	people.append_array(party.free_members())
	people.append_array(_allies.allies())
	assert_int(people.size()).is_equal(6)
	for i: int in people.size():
		for j: int in i:
			var gap: float = people[i].global_position.distance_to(people[j].global_position)
			assert_float(gap).override_failure_message("%d-%d: %.2f" % [i, j, gap]).is_greater(0.5)


func test_the_men_of_the_pass_follow_him_to_the_summit() -> void:
	await _load(CARMENCA, false)
	assert_array(_allies.allies()).is_empty()
	_slice.flow.set_flag(&"llamas_freed")
	await _engage(3)
	assert_int(_allies.allies().size()).is_equal(2)
	await _kill_zone()
	await get_tree().create_timer(_arena.wave_delay + 0.3, false).timeout
	await _kill_zone()
	assert_bool(_arena.is_zone_won(3)).is_true()
	_player.respawn(_level.marker_position(&"Ending") + Vector3.UP * 0.1, 0.0)
	Engine.time_scale = 4.0
	await _frames(480)
	assert_int(_allies.allies().size()).is_equal(2)
	assert_float(_farthest()).is_less(6.0)
