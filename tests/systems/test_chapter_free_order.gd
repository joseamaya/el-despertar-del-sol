extends GdUnitTestSuite
## Free order and saving (F10 task 10, `docs/fases/F10-backlog.md`): the three Apoyo missions
## are played from the hub in each of the 6 possible orders. One done leaves the show of
## force closed and two open it; each mission wins its ayllu; between missions the game goes
## back to the title and "Continue" brings back the same hub, progress, Apoyo and flags. In
## three orders the show of force is played before the third mission, which stays open.
## The chapter's levels are swapped for an empty one (`fixtures/stub_level.tscn`) so the six
## games take seconds; `test_chapter_route.gd` and the mission tests play the real ones.

const SCENE: String = "res://scenes/game.tscn"
const CATALOG: String = "res://tests/systems/fixtures/stub_catalog.tres"
const TEST_PATH: String = "user://test_free_order_partida.json"
const COMBAT: StringName = &"combate_visible"
const AYLLU: Dictionary[StringName, StringName] = {
	&"provisiones": &"ayllu_valle",
	&"presos": &"quilescachis",
	&"disputa": &"pueblo_camino",
}

var _save: SaveGame
var _saved_path: String
var _shell: GameShell
var _host: LevelHost


func before_test() -> void:
	_save = get_node(^"/root/Save") as SaveGame
	_saved_path = _save.path
	_save.path = TEST_PATH
	_save.erase()
	var runner := scene_runner(SCENE)
	_shell = runner.scene() as GameShell
	_host = runner.find_child("LevelHost") as LevelHost
	_host.catalog = load(CATALOG) as LevelCatalog


func after_test() -> void:
	get_tree().paused = false
	_save.erase()
	_save.path = _saved_path


func test_valle_presos_disputa() -> void:
	await _play([&"provisiones", &"presos", &"disputa"], 3, &"disputa_quedarse")


func test_valle_disputa_presos_with_the_fight_before_the_third() -> void:
	await _play([&"provisiones", &"disputa", &"presos"], 2, &"disputa_irse")


func test_presos_valle_disputa_with_the_fight_before_the_third() -> void:
	await _play([&"presos", &"provisiones", &"disputa"], 2, &"disputa_quedarse")


func test_presos_disputa_valle() -> void:
	await _play([&"presos", &"disputa", &"provisiones"], 3, &"disputa_irse")


func test_disputa_valle_presos() -> void:
	await _play([&"disputa", &"provisiones", &"presos"], 3, &"disputa_quedarse")


func test_disputa_presos_valle_with_the_fight_before_the_third() -> void:
	await _play([&"disputa", &"presos", &"provisiones"], 2, &"disputa_irse")


## Plays the chapter: prologue, Carmenca (llamas freed), then `order` from the hub, with
## the show of force after `fight_after` missions; `choice` is mission C's decision.
func _play(order: Array[StringName], fight_after: int, choice: StringName) -> void:
	_shell.new_game()
	await _wait_loaded()
	await _finish([])
	await _finish([&"llamas_freed"])
	assert_str(String(_host.current_id())).is_equal("centro")
	assert_array(_shell.progress.available()).contains_exactly(order_sorted(order))
	var won_before_fight: Array[StringName] = [&"ayllu_carmenca"]
	for i: int in order.size():
		if i == fight_after:
			await _play_mission(COMBAT, [])
			for ayllu: StringName in won_before_fight:
				_assert_level(ayllu, SupportLedger.Level.ALLY)
		var mission: StringName = order[i]
		var flags: Array[StringName] = []
		if mission == &"disputa":
			flags.append(choice)
		await _play_mission(mission, flags)
		var expected: SupportLedger.Level = SupportLedger.Level.SYMPATHIZER
		_assert_level(AYLLU[mission], expected)
		if i < fight_after:
			won_before_fight.append(AYLLU[mission])
		# The show of force needs 2 of the 3.
		var fight_open: bool = _shell.progress.available().has(COMBAT)
		var done_fight: bool = _shell.progress.is_done(COMBAT)
		(
			assert_bool(fight_open or done_fight)
			. override_failure_message("after %d" % (i + 1))
			. is_equal(i >= 1)
		)
		await _continue_from_the_title()
	if fight_after == order.size():
		await _play_mission(COMBAT, [])
		for ayllu: StringName in won_before_fight:
			_assert_level(ayllu, SupportLedger.Level.ALLY)
	for mission: StringName in order:
		assert_bool(_shell.progress.is_done(mission)).is_true()
	assert_bool(_shell.progress.is_done(COMBAT)).is_true()
	assert_bool(_shell.progress.has_flag(choice)).is_true()
	# A third mission played after the fight only reaches Sympathizer (as designed today).
	if fight_after < order.size():
		_assert_level(AYLLU[order[order.size() - 1]], SupportLedger.Level.SYMPATHIZER)
	await _continue_from_the_title()


static func order_sorted(order: Array[StringName]) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in [&"provisiones", &"presos", &"disputa"]:
		if order.has(id):
			out.append(id)
	return out


## Accepts `mission` in the hub, plays its level and comes back to the hub.
func _play_mission(mission: StringName, flags: Array[StringName]) -> void:
	assert_str(String(_host.current_id())).is_equal("centro")
	(
		assert_bool(_shell.progress.available().has(mission))
		. override_failure_message(mission)
		. is_true()
	)
	_host.current_entry().mission_chosen.emit(mission)
	await get_tree().process_frame
	await _wait_loaded()
	assert_str(String(_host.current_id())).is_equal(String(_shell.chapter.mission(mission).level))
	assert_str(String(_shell.progress.active())).is_equal(String(mission))
	await _finish(flags)
	assert_str(String(_host.current_id())).is_equal("centro")
	assert_bool(_shell.progress.is_done(mission)).override_failure_message(mission).is_true()


## Back to the title and "Continue": the same hub, progress and Apoyo as before leaving.
func _continue_from_the_title() -> void:
	var chapter: Dictionary = _shell.progress.to_dict()
	var support: Dictionary = _shell.support.to_dict()
	var flags: Array[StringName] = _shell.progress.level_flags()
	assert_str(str(_shell.saves.read().get("level", ""))).is_equal("centro")
	_shell.back_to_title()
	assert_object(_host.current_level()).is_null()
	assert_bool(_shell.continue_game()).is_true()
	await _wait_loaded()
	assert_str(String(_host.current_id())).is_equal("centro")
	assert_dict(_shell.progress.to_dict()).is_equal(chapter)
	assert_dict(_shell.support.to_dict()).is_equal(support)
	assert_array(_shell.progress.level_flags()).contains_exactly_in_any_order(flags)


func _assert_level(ayllu: StringName, level: SupportLedger.Level) -> void:
	assert_int(_shell.support.level(ayllu)).override_failure_message(ayllu).is_equal(level)


## The current level ends with `flags` and the player goes on.
func _finish(flags: Array[StringName]) -> void:
	var entry: LevelEntry = _host.current_entry()
	entry.level_finished.emit(flags)
	entry.continue_requested.emit()
	# The shell hears it deferred: let the load start first.
	await get_tree().process_frame
	await get_tree().process_frame
	await _wait_loaded()


func _wait_loaded() -> void:
	for i: int in 600:
		if not _host.is_loading():
			break
		await get_tree().process_frame
	for i: int in 3:
		await get_tree().process_frame
