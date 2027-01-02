extends GdUnitTestSuite
## Integration: «Ante los curacas» (F10 task 9b). Vicaquirao points up the slope, where
## the curacas who already back Cusi watch from the ledge; scouts come down twice, and the
## men of those curacas fight at Cusi's side (more of the road village if its people stayed,
## fewer if some left); up on the ledge one curaca speaks for all: the road's if its men
## stayed, else the valley's, else the Quilescachis'. The level loads as the game shell
## would, with an Apoyo and chapter flags. The player is teleported and warriors are killed
## outright.

const SCENE: String = "res://scenes/levels/mision_combate.tscn"
const LANCER: String = "res://scenes/enemies/chanca_lancer.tscn"
const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"
const ARMED: String = "res://resources/characters/armed_comunero.tres"

var _runner: GdUnitSceneRunner
var _level: SectorLevel
var _arena: ArenaController
var _slice: SliceDirector
var _player: PlayerController
var _allies: SupportAllies
var _curacas: SectorCrowd
var _box: DialogueBox
var _support: SupportLedger
var _progress: ChapterProgress
var _notices: Array[StringName] = []


func before_test() -> void:
	var chapter := load(CHAPTER) as ChapterData
	_support = SupportLedger.new(chapter.support)
	_progress = ChapterProgress.new(chapter)
	_notices.clear()


func after_test() -> void:
	Engine.time_scale = 1.0


## Loads the slope with the missions done (each one makes its ayllu Simpatizante) and these
## chapter flags. None: without the game shell.
func _load(
	done: Array[StringName] = [], flags: Array[StringName] = [], chapter: bool = true
) -> void:
	var ayllu_of: Dictionary[StringName, StringName] = {
		&"provisiones": &"ayllu_valle",
		&"presos": &"quilescachis",
		&"disputa": &"pueblo_camino",
		&"carmenca": &"ayllu_carmenca",
	}
	# The prologue and Carmenca open the hub; Carmenca's ayllu backs Cusi only if listed
	# (the llamas freed).
	_progress.complete(&"prologo")
	_progress.complete(&"carmenca")
	for mission: StringName in done:
		if mission != &"carmenca":
			assert_bool(_progress.complete(mission)).is_true()
		_support.gain(ayllu_of[mission])
	for flag: StringName in flags:
		_progress.set_flag(flag)
	var level: Node = auto_free((load(SCENE) as PackedScene).instantiate())
	if chapter:
		(level.find_child("LevelEntry") as LevelEntry).prepare(
			{"support": _support, "progress": _progress}
		)
	_runner = scene_runner(level)
	_level = _runner.find_child("SectorLevel") as SectorLevel
	_arena = _runner.find_child("ArenaController") as ArenaController
	_slice = _runner.find_child("SliceDirector") as SliceDirector
	_player = _runner.find_child("Player") as PlayerController
	_allies = _runner.find_child("SupportAllies") as SupportAllies
	_curacas = _runner.find_child("Curacas") as SectorCrowd
	_box = _runner.find_child("DialogueBox") as DialogueBox
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	_slice.notice_shown.connect(func(key: StringName) -> void: _notices.append(key))
	await _frames(5)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _finish_step() -> void:
	var step: SliceStep = _slice.flow.current()
	match step.kind:
		SliceStep.Kind.REACH:
			_player.respawn(_level.marker_position(step.marker) + Vector3.UP * 0.1, 0.0)
			await _frames(3)
		SliceStep.Kind.ENCOUNTER:
			await _engage()
			# Again while this fight lasts: its reinforcements, if any came.
			for i: int in 60:
				if _slice.flow.current() != step:
					break
				for enemy: EnemyController in _arena.alive_enemies():
					enemy.health.apply_damage(enemy.health.get_maximum())
				await _frames(3)
		SliceStep.Kind.DIALOGUE:
			var talk := _runner.find_child("DialoguePlayer") as DialoguePlayer
			# Only this step's lines: the next dialogue may start in the same frame.
			while talk.is_playing() and _slice.flow.current() == step:
				talk.advance()
			await _frames(2)
		_:
			assert_bool(false).override_failure_message("unexpected step %s" % step.kind).is_true()


## Waits until the zone has seen Cusi (and the allies, if any, have come).
func _engage() -> void:
	for i: int in 120:
		var want: bool = not _allies.coming().is_empty()
		if _arena.is_zone_engaged() and _allies.has_arrived() == want:
			return
		await get_tree().physics_frame


func _play_until(kind: SliceStep.Kind, zone: int = 0) -> void:
	for i: int in 20:
		var step: SliceStep = _slice.flow.current()
		if step != null and step.kind == kind and (zone == 0 or step.zone == zone):
			return
		await _finish_step()


## Plays up to the curaca's words and returns the first line shown.
func _ending_line() -> String:
	await _play_until(SliceStep.Kind.REACH)
	await _finish_step()
	await _play_until(SliceStep.Kind.REACH)
	await _finish_step()
	return _box.shown_text()


func _watching() -> Array[int]:
	var out: Array[int] = []
	for i: int in _curacas.count():
		if _curacas.body(i) != null:
			out.append(i)
	return out


func _armed_allies() -> int:
	var n: int = 0
	for group: SupportAllyGroup in _allies.coming():
		if group.look != null and group.look.resource_path == ARMED:
			n += group.count
	return n


func test_every_marker_and_zone_of_the_sequence_exists() -> void:
	await _load()
	for step: SliceStep in _slice.sequence.steps:
		for marker: StringName in [step.marker, step.checkpoint, step.look_at]:
			if marker != &"":
				(
					assert_object(_level.marker_node(marker))
					. override_failure_message(marker)
					. is_not_null()
				)
		if step.kind == SliceStep.Kind.ENCOUNTER:
			assert_int(step.zone).is_between(1, _level.layout.encounters.size())


func test_the_curacas_who_back_cusi_watch_and_their_men_come() -> void:
	await _load([&"provisiones", &"presos"])
	# Curaca_1 (valley) and Curaca_2 (Quilescachis); the road's has not come.
	assert_array(_watching()).contains_exactly([0, 1])
	await _finish_step()
	assert_str(_box.shown_text()).is_equal(tr(&"DLG_SHOW_START_1"))
	await _play_until(SliceStep.Kind.ENCOUNTER)
	await _engage()
	var alive: Array[EnemyController] = _arena.alive_enemies()
	assert_int(alive.size()).is_equal(3)
	var lancers: int = 0
	for enemy: EnemyController in alive:
		lancers += 1 if enemy.scene_file_path == LANCER else 0
		assert_bool(enemy.perception.has_target()).is_true()
	assert_int(lancers).is_equal(2)
	assert_bool(_allies.has_arrived()).is_true()
	# The two curacas' men, and the loyal warrior who walks with Cusi (F15).
	assert_int(_allies.allies().size()).is_equal(3)
	assert_int(_armed_allies()).is_equal(2)
	assert_array(_notices).contains([&"NOTICE_ALLIES_CURACAS"])


func test_the_men_come_again_to_the_second_fight_without_a_second_notice() -> void:
	await _load([&"provisiones", &"presos"])
	await _play_until(SliceStep.Kind.ENCOUNTER, 2)
	assert_object(_arena.player_spawn).is_same(_level.marker_node(&"Checkpoint1"))
	await _engage()
	assert_int(_arena.alive_enemies().size()).is_equal(4)
	assert_bool(_allies.has_arrived()).is_true()
	# The two curacas' men, and the loyal warrior who walks with Cusi (F15).
	assert_int(_allies.allies().size()).is_equal(3)
	assert_int(_notices.count(&"NOTICE_ALLIES_CURACAS")).is_equal(1)


## DECISIONS/0032: the mission goes on although every scout of a fight, the last one
## included, falls to the blows of the curacas' men.
func test_the_mission_goes_on_when_the_allies_kill_every_scout() -> void:
	await _load([&"provisiones", &"presos"])
	for zone: int in [1, 2]:
		await _play_until(SliceStep.Kind.ENCOUNTER, zone)
		var step: SliceStep = _slice.flow.current()
		await _engage()
		var ally: EnemyController = _allies.allies()[0]
		var blow: AttackData = ally.data.attacks[0]
		# Again while the fight lasts: the reinforcements, if any.
		for i: int in 400:
			if _slice.flow.current() != step:
				break
			for enemy: EnemyController in _arena.alive_enemies():
				enemy.guard.blocking = false
				enemy.hurtbox.receive_hit(HitInfo.create(blow.damage, blow.posture_damage, ally))
			await _frames(1)
		assert_bool(_arena.is_zone_won(zone)).is_true()
		assert_object(_slice.flow.current()).is_not_same(step)


func test_the_valley_curaca_speaks_when_the_road_village_did_not_stay() -> void:
	await _load([&"provisiones", &"disputa"], [&"disputa_irse"])
	assert_array(_watching()).contains_exactly([0, 2])
	# With the loyal warrior (F15): nobody from Carmenca came.
	assert_int(_allies.coming().size()).is_equal(3)
	assert_int(_armed_allies()).is_equal(2)
	assert_str(await _ending_line()).is_equal(tr(&"DLG_SHOW_END_VALLEY_1"))


func test_the_road_curaca_speaks_when_his_men_stayed() -> void:
	await _load([&"presos", &"disputa", &"carmenca"], [&"disputa_quedarse"])
	# One of the Quilescachis, two of the road, and the two of the pass who walk with him.
	assert_int(_armed_allies()).is_equal(3)
	assert_int(_allies.coming().size()).is_equal(3)
	assert_str(await _ending_line()).is_equal(tr(&"DLG_SHOW_END_ROAD_1"))


func test_the_quilescachis_speak_when_the_valley_did_not_come() -> void:
	await _load([&"presos", &"disputa"], [&"disputa_irse"])
	assert_str(await _ending_line()).is_equal(tr(&"DLG_SHOW_END_QUILES_1"))


func test_the_end_gives_the_chapter_only_the_level_flags() -> void:
	await _load([&"provisiones", &"presos"])
	var entry := _runner.find_child("LevelEntry") as LevelEntry
	var given: Array[StringName] = []
	entry.level_finished.connect(func(flags: Array[StringName]) -> void: given = flags)
	await _ending_line()
	await _finish_step()
	assert_bool(_slice.is_finished()).is_true()
	assert_array(given).not_contains([&"done_provisiones", &"done_presos"])


func test_without_the_chapter_nobody_watches_nor_comes() -> void:
	await _load([], [], false)
	assert_array(_watching()).is_empty()
	await _play_until(SliceStep.Kind.ENCOUNTER)
	await _engage()
	assert_bool(_allies.has_arrived()).is_false()


func test_winning_makes_every_ayllu_won_an_ally() -> void:
	var chapter := load(CHAPTER) as ChapterData
	_support.gain(&"ayllu_valle")
	_support.gain(&"quilescachis")
	_support.apply_mission(chapter.mission(&"combate_visible"), [])
	assert_int(_support.level(&"ayllu_valle")).is_equal(SupportLedger.Level.ALLY)
	assert_int(_support.level(&"quilescachis")).is_equal(SupportLedger.Level.ALLY)
	assert_int(_support.level(&"pueblo_camino")).is_equal(SupportLedger.Level.NEUTRAL)
