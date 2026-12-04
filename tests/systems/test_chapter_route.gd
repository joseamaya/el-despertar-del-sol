extends GdUnitTestSuite
## The chapter end to end in rough (F8 tasks 7–8): new game → prologue → Carmenca → hub;
## since F10 task 3 each mission is played in its level and brings Cusi back to the hub,
## next to the curaca, with the Apoyo saved; two open the show of force; a mission can be
## left from the pause menu; the saved game continues in the hub.

const SCENE: String = "res://scenes/game.tscn"
const TEST_PATH: String = "user://test_route_partida.json"

var _save: SaveGame
var _saved_path: String


func before_test() -> void:
	_save = get_node(^"/root/Save") as SaveGame
	_saved_path = _save.path
	_save.path = TEST_PATH
	_save.erase()


func after_test() -> void:
	get_tree().paused = false
	_save.erase()
	_save.path = _saved_path


func _wait_loaded(host: LevelHost) -> void:
	for i: int in 600:
		if not host.is_loading():
			break
		await get_tree().process_frame
	for i: int in 5:
		await get_tree().process_frame


func _finish_level(host: LevelHost) -> void:
	var slice := host.current_level().get_node(^"SliceDirector") as SliceDirector
	slice.slice_finished.emit()
	slice.continue_requested.emit()
	# The shell hears it deferred: let the load start first.
	await get_tree().process_frame
	await get_tree().process_frame
	await _wait_loaded(host)


func _to_hub(shell: GameShell, host: LevelHost) -> void:
	shell.new_game()
	await _wait_loaded(host)
	await _finish_level(host)
	await _finish_level(host)


func test_prologue_carmenca_hub_and_missions() -> void:
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var host := runner.find_child("LevelHost") as LevelHost
	shell.new_game()
	await _wait_loaded(host)
	assert_str(String(host.current_id())).is_equal("prologo")
	await _finish_level(host)
	assert_bool(shell.progress.is_done(&"prologo")).is_true()
	assert_str(String(host.current_id())).is_equal("carmenca")
	await _finish_level(host)
	assert_str(String(host.current_id())).is_equal("centro")
	var talks := host.current_level().get_node(^"HubTalks") as HubTalks
	assert_array(talks.open_missions()).contains_exactly([&"provisiones", &"presos", &"disputa"])
	# F10 task 3: accepting plays the mission's level (the sketch until it is built).
	talks.accept(&"provisiones")
	await get_tree().process_frame
	await _wait_loaded(host)
	assert_str(String(host.current_id())).is_equal("mision_provisiones")
	assert_str(String(shell.progress.active())).is_equal("provisiones")
	await _finish_level(host)
	assert_str(String(host.current_id())).is_equal("centro")
	assert_bool(shell.progress.is_done(&"provisiones")).is_true()
	assert_int(shell.support.level(&"ayllu_valle")).is_equal(SupportLedger.Level.SYMPATHIZER)
	# Back next to the curaca who gave it, and the Apoyo saved.
	var level := host.current_level().get_node(^"SectorLevel") as SectorLevel
	var player := host.current_level().get_node(^"Player") as Node3D
	await get_tree().process_frame
	var back: Vector3 = level.marker_position(&"Vuelta_valle")
	(
		assert_float(
			Vector2(player.global_position.x - back.x, player.global_position.z - back.z).length()
		)
		. is_less(1.0)
	)
	var data: Dictionary = shell.saves.read()
	assert_int(int((data["support"] as Dictionary)["ayllu_valle"])).is_equal(1)
	# A second mission opens the show of force.
	talks = host.current_level().get_node(^"HubTalks") as HubTalks
	talks.accept(&"disputa")
	await get_tree().process_frame
	await _wait_loaded(host)
	await _finish_level(host)
	talks = host.current_level().get_node(^"HubTalks") as HubTalks
	assert_array(talks.open_missions()).contains(&"combate_visible")
	# The saved game continues in the hub.
	shell.back_to_title()
	assert_bool(shell.continue_game()).is_true()
	await _wait_loaded(host)
	assert_str(String(host.current_id())).is_equal("centro")
	assert_bool(shell.progress.is_done(&"disputa")).is_true()


## F10 task 3: leaving a mission from the pause menu brings Cusi back to the hub with the
## mission undone and open again.
func test_leaving_a_mission_from_the_pause_menu() -> void:
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var host := runner.find_child("LevelHost") as LevelHost
	await _to_hub(shell, host)
	var talks := host.current_level().get_node(^"HubTalks") as HubTalks
	talks.accept(&"presos")
	await get_tree().process_frame
	await _wait_loaded(host)
	var pause := host.current_level().get_node(^"PauseMenu") as PauseMenu
	var to_hub := pause.find_child("ToHub", true, false) as Button
	assert_bool(to_hub.visible).is_true()
	pause.open()
	to_hub.pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	await _wait_loaded(host)
	assert_str(String(host.current_id())).is_equal("centro")
	assert_bool(shell.progress.is_done(&"presos")).is_false()
	assert_str(String(shell.progress.active())).is_equal("")
	assert_int(shell.support.level(&"quilescachis")).is_equal(SupportLedger.Level.NEUTRAL)
	talks = host.current_level().get_node(^"HubTalks") as HubTalks
	assert_array(talks.open_missions()).contains(&"presos")


## F10 task 3: the hub and the prologue have no "back to the hub" in their pause menu.
func test_only_missions_offer_the_way_back() -> void:
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var host := runner.find_child("LevelHost") as LevelHost
	shell.new_game()
	await _wait_loaded(host)
	var to_hub := host.current_level().find_child("ToHub", true, false) as Button
	assert_bool(to_hub.visible).is_false()
	await _finish_level(host)
	await _finish_level(host)
	to_hub = host.current_level().find_child("ToHub", true, false) as Button
	assert_bool(to_hub.visible).is_false()


## F9 (decision 3 of the backlog): inside the chapter Carmenca starts past its opening
## shots; the slice on its own still has them (other tests). The chapter opens with the
## intro before the prologue instead (F11, tests/ui/test_intro_screen.gd).
func test_inside_the_chapter_carmenca_skips_its_opening() -> void:
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var host := runner.find_child("LevelHost") as LevelHost
	shell.new_game()
	await _wait_loaded(host)
	assert_bool((runner.find_child("IntroScreen") as IntroScreen).is_playing()).is_true()
	await _finish_level(host)
	assert_str(String(host.current_id())).is_equal("carmenca")
	var carmenca := host.current_level().get_node(^"SliceDirector") as SliceDirector
	assert_bool(carmenca.is_in_intro()).is_false()
	assert_bool(carmenca.flow.has_flag(SliceDirector.SKIP_INTRO)).is_true()
	# F11 task 3c, bridge P2: one caption in place of its opening shots.
	assert_str(String(carmenca.flow.current().caption)).is_equal("CTX_CARMENCA_NEXT_DAY")
	var caption := host.current_level().get_node(^"SliceCaption") as SliceCaption
	assert_str(caption.shown_text()).is_equal(tr(&"CTX_CARMENCA_NEXT_DAY"))
	# The caption is the act's title: the act banner does not show over it.
	var hud := host.current_level().find_child("Hud", true, false) as Hud
	assert_bool(hud.message_panel.visible).is_false()


## F10 task 10: one game through the real levels, with the show of force before the third
## mission: every level loads after the others, with the Apoyo it has by then, and the
## saved game continues in the hub between missions.
func test_the_real_levels_in_free_order() -> void:
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var host := runner.find_child("LevelHost") as LevelHost
	await _to_hub(shell, host)
	for mission: StringName in [&"provisiones", &"presos", &"combate_visible", &"disputa"]:
		var talks := host.current_level().get_node(^"HubTalks") as HubTalks
		assert_array(talks.open_missions()).contains(mission)
		talks.accept(mission)
		await get_tree().process_frame
		await _wait_loaded(host)
		assert_str(String(host.current_id())).is_equal(String(shell.chapter.mission(mission).level))
		assert_object(host.current_level().get_node(^"SliceDirector")).is_not_null()
		await _finish_level(host)
		assert_str(String(host.current_id())).is_equal("centro")
		assert_bool(shell.progress.is_done(mission)).override_failure_message(mission).is_true()
		shell.back_to_title()
		assert_bool(shell.continue_game()).is_true()
		await _wait_loaded(host)
		assert_str(String(host.current_id())).is_equal("centro")
		assert_bool(shell.progress.is_done(mission)).is_true()
	for ayllu: StringName in [&"ayllu_valle", &"quilescachis"]:
		assert_int(shell.support.level(ayllu)).is_equal(SupportLedger.Level.ALLY)
	assert_int(shell.support.level(&"pueblo_camino")).is_equal(SupportLedger.Level.SYMPATHIZER)


## F11 task 3c (P4, and the developer's review: «Las terrazas» in the prologue read as
## another place): inside the chapter a level shows its mission's title as it starts and
## none of Carmenca's act names; Carmenca keeps them.
func test_each_level_shows_its_title_not_carmencas_acts() -> void:
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var host := runner.find_child("LevelHost") as LevelHost
	shell.new_game()
	await _wait_loaded(host)
	(runner.find_child("IntroScreen") as IntroScreen).end()
	await get_tree().process_frame
	var hud := host.current_level().get_node(^"Hud") as Hud
	assert_str(hud.message_label.text).is_equal(tr(&"MISSION_PROLOGUE"))
	# And where it happens, under it (F11, docs/fases/F11-identidad-lugares.md §3).
	assert_str(hud.hint_label.text).is_equal(tr(&"PLACE_PROLOGUE"))
	var slice := host.current_level().get_node(^"SliceDirector") as SliceDirector
	assert_bool(slice.sequence.act_banners).is_false()
	await _finish_level(host)
	await _finish_level(host)
	var talks := host.current_level().get_node(^"HubTalks") as HubTalks
	talks.accept(&"provisiones")
	await get_tree().process_frame
	await _wait_loaded(host)
	hud = host.current_level().get_node(^"Hud") as Hud
	assert_str(hud.message_label.text).is_equal(tr(&"MISSION_PROVISIONS"))
	assert_str(hud.hint_label.text).is_equal(tr(&"PLACE_PROVISIONS"))
	# A later act shows nothing of Carmenca's.
	slice = host.current_level().get_node(^"SliceDirector") as SliceDirector
	hud.message_panel.visible = false
	slice.act_changed.emit(SliceStep.Act.COMBAT)
	assert_bool(hud.message_panel.visible).is_false()
	(
		assert_bool(
			(load("res://resources/slice/carmenca_slice.tres") as SliceSequence).act_banners
		)
		. is_true()
	)
