extends GdUnitTestSuite
## Integration: mission C, «Irse o quedarse» (F10 task 7b, `F10-diseno-misiones.md` §5).
## At the square the old man says they must go and the woman that she stays; three scouts
## come down for Cusi; then Cusi decides. «Stay and fight» keeps everyone and the woman
## answers; «let whoever wishes go» sends the old man and two others up the road to
## Xaquixaguana while he says goodbye. Either way the chapter keeps the choice as a flag
## (tasks 8 and 9 read it). The player is teleported and warriors are killed outright.

const SCENE: String = "res://scenes/levels/mision_disputa.tscn"
const LANCER: String = "res://scenes/enemies/chanca_lancer.tscn"
const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"
const STAY: int = 0
const LEAVE: int = 1

var _runner: GdUnitSceneRunner
var _level: SectorLevel
var _arena: ArenaController
var _slice: SliceDirector
var _player: PlayerController
var _leavers: SectorCrowd
var _box: DialogueBox


func before_test() -> void:
	_runner = scene_runner(SCENE)
	_level = _runner.find_child("SectorLevel") as SectorLevel
	_arena = _runner.find_child("ArenaController") as ArenaController
	_slice = _runner.find_child("SliceDirector") as SliceDirector
	_player = _runner.find_child("Player") as PlayerController
	_leavers = _runner.find_child("Leavers") as SectorCrowd
	_box = _runner.find_child("DialogueBox") as DialogueBox
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await _frames(5)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _finish_step(option: int = STAY) -> void:
	var step: SliceStep = _slice.flow.current()
	match step.kind:
		SliceStep.Kind.REACH:
			_player.respawn(_level.marker_position(step.marker) + Vector3.UP * 0.1, 0.0)
			await _frames(3)
		SliceStep.Kind.ENCOUNTER:
			for enemy: EnemyController in _arena.alive_enemies():
				enemy.health.apply_damage(enemy.health.get_maximum())
			await _frames(3)
		SliceStep.Kind.DIALOGUE:
			var talk := _runner.find_child("DialoguePlayer") as DialoguePlayer
			# Only this step's lines: the next dialogue may start in the same frame.
			while talk.is_playing() and _slice.flow.current() == step:
				talk.advance()
			await _frames(2)
		SliceStep.Kind.CHOICE:
			var box := _runner.find_child("ChoiceBox") as ChoiceBox
			box.select(option)
			box.confirm()
			await _frames(2)
		SliceStep.Kind.WAIT:
			await get_tree().create_timer(step.seconds + 0.5, false).timeout
		_:
			assert_bool(false).override_failure_message("unexpected step %s" % step.kind).is_true()


func _play_until(kind: SliceStep.Kind) -> void:
	for i: int in 20:
		if _slice.flow.current() != null and _slice.flow.current().kind == kind:
			return
		await _finish_step()


func _play_to_the_end(option: int) -> void:
	for i: int in 20:
		if _slice.is_finished():
			return
		await _finish_step(option)


func test_every_marker_and_zone_of_the_sequence_exists() -> void:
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


func test_at_the_square_one_says_go_and_the_other_stay() -> void:
	await _finish_step()
	assert_str(_box.shown_text()).is_equal(tr(&"DLG_DISP_GO_1"))
	await _finish_step()
	assert_str(_box.shown_text()).is_equal(tr(&"DLG_DISP_STAY_1"))
	# The old man waits in view among his people until Cusi decides.
	assert_bool(_leavers.is_held()).is_true()
	assert_bool(_leavers.body(0).visible).is_true()


func test_three_scouts_come_down_for_cusi() -> void:
	await _play_until(SliceStep.Kind.ENCOUNTER)
	var alive: Array[EnemyController] = _arena.alive_enemies()
	assert_int(alive.size()).is_equal(3)
	var lancers: int = 0
	for enemy: EnemyController in alive:
		lancers += 1 if enemy.scene_file_path == LANCER else 0
		assert_bool(enemy.perception.has_target()).is_true()
	assert_int(lancers).is_equal(1)
	assert_object(_arena.player_spawn).is_same(_level.marker_node(&"Checkpoint1"))


func test_staying_keeps_everyone_and_the_woman_answers() -> void:
	await _play_until(SliceStep.Kind.CHOICE)
	await _finish_step(STAY)
	assert_bool(_slice.has_flag(&"disputa_quedarse")).is_true()
	assert_bool(_slice.has_flag(&"disputa_irse")).is_false()
	assert_str(_box.shown_text()).is_equal(tr(&"DLG_DISP_END_STAY_1"))
	await _play_to_the_end(STAY)
	assert_bool(_slice.is_finished()).is_true()
	assert_bool(_leavers.is_held()).is_true()


func test_letting_them_go_sends_the_old_man_up_the_road() -> void:
	await _play_until(SliceStep.Kind.CHOICE)
	var before: Vector3 = _leavers.body(0).global_position
	await _finish_step(LEAVE)
	assert_bool(_slice.has_flag(&"disputa_irse")).is_true()
	assert_bool(_slice.has_flag(&"disputa_quedarse")).is_false()
	assert_str(_box.shown_text()).is_equal(tr(&"DLG_DISP_END_LEAVE_1"))
	assert_bool(_leavers.is_held()).is_false()
	await _play_to_the_end(LEAVE)
	assert_bool(_slice.is_finished()).is_true()
	var body: Node3D = _leavers.body(0)
	if body != null:
		var road: Vector3 = _level.marker_position(&"Camino")
		assert_float(body.global_position.distance_to(road)).is_less(before.distance_to(road))


func test_the_chapter_keeps_the_choice() -> void:
	var chapter := load(CHAPTER) as ChapterData
	var progress := ChapterProgress.new(chapter)
	progress.complete(&"prologo")
	progress.complete(&"carmenca")
	assert_bool(progress.start(&"disputa")).is_true()
	var level: StringName = chapter.mission(&"disputa").level
	assert_str(String(progress.finish_level(level, [&"disputa_irse"]))).is_equal("disputa")
	var copy := ChapterProgress.new(chapter)
	copy.from_dict(progress.to_dict())
	assert_bool(copy.is_done(&"disputa")).is_true()
	assert_bool(copy.has_flag(&"disputa_irse")).is_true()
